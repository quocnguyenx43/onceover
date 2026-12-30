import AppKit
import OnceoverCore

/// A text to write, and where it goes.
struct DraftRequest { let field: FocusedField; let context: String; let selected: String?; var idea = ""; var text = "" }

/// The real values behind the tags. In memory only, for one hour.
struct HiddenValues {
    private(set) var items: Set<PrivateItem> = []
    private var added = Date.distantPast
    /// The last number of each kind. It is saved, without the values: an old text can still have [NAME_1] in it.
    private(set) var numbers: [String: Int] = Storage.load("tag-numbers") ?? [:]

    mutating func add(_ new: Set<PrivateItem>) {
        if expired { items = [] }
        items.formUnion(new)
        added = .now
        for item in new { numbers[item.kind.rawValue] = max(numbers[item.kind.rawValue] ?? 0, Int(item.tag.filter(\.isNumber)) ?? 0) }
        Storage.save(numbers, as: "tag-numbers")
    }

    func find(in text: String) -> [PrivateItem] {
        PrivateData.find(in: text, known: current, after: Dictionary(uniqueKeysWithValues: numbers.compactMap { name, number in PrivateKind(rawValue: name).map { ($0, number) } }))
    }
    var expired: Bool { added.addingTimeInterval(3600) < .now }
    var current: Set<PrivateItem> { expired ? [] : items }
}

extension Coordinator {
    func perform(_ action: Action) {
        switch action {
        case .jump: jump()
        case .later, .close: sentMistake = nil; draft = nil; quiet()
        case .undo: cancelRetype(restore: true)
        case .togglePractice:
            state.preferences.practice.toggle()
            set(.note(state.preferences.practice ? "Practice on" : "Practice off", good: true), close: 1.8)
        case .pause: pause()
        case .openWrite: openWrite()
        case .describe(let idea): draft?.idea = idea; write()
        case .tryAgain: write()
        case .insertDraft: insertDraft()
        case .mask: mask()
        case .hide(let items): hide(items)
        case .typedInNotch(let text): typedInNotch(text)
        case .setHelp(let level): state.preferences.help = level; quiet()
        case .saveSelectionToVocab: saveSelection()
        case .open(let window): quiet(); windows.open(window)
        case .practise(let wrong, let fix): practise(wrong: wrong, fix: fix, reason: "You often write \"\(wrong)\"")
        case .quit: NSApp.terminate(nil)
        }
    }

    private func focusedNow() async -> (FocusedField, FocusedField.Snapshot, String?)? {
        let allowed = isAllowed
        return await Self.away {
            guard let field = try? FocusedField.focused(allowed: allowed), let snapshot = field.read() else { return nil }
            return (field, snapshot, field.selectedText)
        }
    }

    // MARK: Describe and write

    private func openWrite() {
        cancelRetype()
        Task {
            guard let (field, snapshot, selected) = await focusedNow() else { return set(.note("Click in a text field", good: false), close: 2.5) }
            clear()
            draft = DraftRequest(field: field, context: (snapshot.text as NSString).substring(to: snapshot.selection.location), selected: selected)
            set(model.isAvailable ? .write(.ask) : .write(.failed("Apple Intelligence is off. Turn it on in System Settings to use this.")))
        }
    }

    private func write() {
        guard let request = draft, !request.idea.isEmpty else { return }
        set(.write(.working(request.idea)))
        Task {
            do {
                let text = if let selected = request.selected { try await model.rewrite(selected, as: request.idea) } else { try await model.write(request.idea, context: request.context, avoiding: request.text.isEmpty ? nil : request.text) }
                guard draft != nil else { return }
                draft?.text = text
                set(.write(.result(text)))
            } catch {
                guard draft != nil else { return }
                set(.write(.failed("The model could not write this. Try other words.")))
            }
        }
    }

    private func insertDraft() {
        guard let request = draft, !request.text.isEmpty else { return }
        draft = nil
        put(request.text, into: request.field, note: "Inserted") { snapshot in
            let before = (snapshot.text as NSString).substring(to: snapshot.selection.location)
            return request.selected == nil && before.last.map { !$0.isWhitespace } ?? false ? " " + request.text : request.text
        }
    }

    /// Types text at the cursor of the app under us, after the notch gave the keyboard back.
    private func put(_ text: String, into field: FocusedField, note: String, spaced: @escaping @Sendable (FocusedField.Snapshot) -> String = { _ in "" }) {
        notch.releaseKeyboard()
        _ = bump()
        Task {
            try? await Task.sleep(for: .milliseconds(120))
            guard let now = await Self.away({ field.hasKeyboard ? field.read() : nil }) else {
                TextWriter.copy(text)
                return set(.note("Copied. Paste it", good: true), close: 3)
            }
            let final = spaced(now)
            TextWriter.type(final.isEmpty ? text : final)
            set(.note(note, good: true), close: 1.5)
        }
    }

    // MARK: Masking

    private func mask() {
        cancelRetype()
        Task {
            let now = await focusedNow(), allowed = isAllowed
            // An answer in a web page is not a text field, but it can have a selection.
            let selection = if let now { now.2 } else { await Self.away { FocusedField.selectionOutsideField(allowed: allowed) } }
            if let now, now.1.isPartial, selection == nil {
                // We see only a part of a long document. Never hide half of it and look finished.
                return set(.note("Select the text first", good: false), close: 3)
            }
            let text = selection.flatMap { $0.isEmpty ? nil : $0 } ?? now?.1.text ?? ""
            if hidden.current.contains(where: { text.contains($0.tag) }) { return restore(text, in: now, whole: selection?.isEmpty ?? true) }
            let items = hidden.find(in: text)
            guard let now else { return set(.note("Click in a text field", good: false), close: 2.5) }
            guard !items.isEmpty else { return set(.note("Nothing to hide", good: false), close: 2.5) }
            clear()
            maskTarget = (now.0, now.1, now.2)
            set(.mask(items))
        }
    }

    private func hide(_ items: Set<PrivateItem>) {
        guard let (field, snapshot, selected) = maskTarget, !items.isEmpty else { return }
        maskTarget = nil
        hidden.add(items)
        replaceAll(in: field, snapshot, selected, with: PrivateData.hide(items, in: selected ?? snapshot.text), note: "\(items.count) hidden")
    }

    private func restore(_ text: String, in now: (FocusedField, FocusedField.Snapshot, String?)?, whole: Bool) {
        let real = PrivateData.restore(text, from: hidden.current)
        guard let now else {
            TextWriter.copy(real)
            return set(.note("Copied, real values", good: true), close: 3)
        }
        replaceAll(in: now.0, now.1, whole ? nil : text, with: real, note: "Real values back")
    }

    private func replaceAll(in field: FocusedField, _ snapshot: FocusedField.Snapshot, _ selected: String?, with text: String, note: String) {
        notch.releaseKeyboard()
        _ = bump()
        Task {
            try? await Task.sleep(for: .milliseconds(120))
            let range = selected == nil ? NSRange(location: 0, length: (snapshot.text as NSString).length) : snapshot.selection
            let isReady = await Self.away { field.read()?.text == snapshot.text && field.select(range, in: snapshot) && field.hasKeyboard }
            guard isReady else {
                TextWriter.copy(text)
                return set(.note("Copied. Paste it", good: true), close: 3)
            }
            TextWriter.type(text)
            set(.note(note, good: true), close: 1.8)
        }
    }

    // MARK: Vocab

    private func saveSelection() {
        Task {
            guard let text = await focusedNow()?.2?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty, text.count <= 60 else { return set(.note("Select a word first", good: false), close: 2.5) }
            guard !state.words.vocab.contains(where: { $0.id == text.lowercased() }) else { return set(.note("Already saved", good: true), close: 1.8) }
            state.words.vocab.insert(VocabWord(word: text), at: 0)
            set(.note("Saved to vocab", good: true), close: 1.8)
            if let answer = await model.explain(text), let i = state.words.vocab.firstIndex(where: { $0.id == text.lowercased() }), state.words.vocab[i].meaning.isEmpty {
                state.words.vocab[i].meaning = answer.meaning; state.words.vocab[i].example = answer.example
            }
        }
    }

    /// Counts the use of saved words, and offers one when the person writes something close. At most once a day for each word.
    func offerWord(in app: String) {
        if case .milestone = state.notch { return }
        guard let snapshot else { return }
        let sentence = (snapshot.text as NSString).substring(with: TextScope.sentence(at: max(0, snapshot.caret - 1), in: snapshot.text)).lowercased()
        guard lastWordSentence != sentence else { return }
        lastWordSentence = sentence
        for i in state.words.vocab.indices {
            if sentence.contains(state.words.vocab[i].id) { state.words.vocab[i].uses += 1 }
            else if !state.words.vocab[i].isLearned, state.words.vocab[i].replaces.contains(where: { !$0.isEmpty && sentence.contains($0.lowercased()) }), !(state.words.vocab[i].lastOffered.map(Calendar.current.isDateInToday) ?? false) {
                state.words.vocab[i].lastOffered = .now
                return set(.tip(word: state.words.vocab[i].word, example: state.words.vocab[i].example), close: 6)
            }
        }
    }
}
