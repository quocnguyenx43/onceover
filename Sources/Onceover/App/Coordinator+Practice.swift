import AppKit
import OnceoverCore

/// One retype. With a field, the person types over the wrong words in their own app. Without one, they type in the notch.
struct RetypeRun {
    var retype: Retype
    let mistake: Mistake
    var before = "", after = ""
    var field: FocusedField?
    /// The text around the wrong words. If it changes, the person did something else, and the retype ends.
    var head = "", tail = ""
    /// The cursor, counted from the end of the text, so that it is right after the length changes.
    var caretFromEnd = 0
}

/// A mistake in a message that is already sent. The message does not change.
struct SentMistake { let mistake: Mistake; let before, after: String }

extension Coordinator {
    func startRetype(_ m: Mistake) {
        guard let field, let snapshot else { return }
        let ns = snapshot.text as NSString
        var run = RetypeRun(retype: Retype(target: m.fix, help: state.preferences.help), mistake: m)
        run.head = ns.substring(to: m.range.location); run.tail = ns.substring(from: NSMaxRange(m.range))
        run.caretFromEnd = snapshot.caret >= NSMaxRange(m.range) ? ns.length - snapshot.caret : (run.tail as NSString).length
        let number = bump()
        Task {
            let selected = await Self.away { field.read()?.text == snapshot.text && field.select(m.range, in: snapshot) }
            guard isCurrent(number) else { return }
            clear()
            if selected { run.field = field } else { run.before = line(before: m.range, in: ns); run.after = line(after: m.range, in: ns) }
            retype = run
            showRetype(wrong: false)
        }
    }

    func practise(wrong: String, fix: String, reason: String) {
        _ = bump()
        let m = Mistake(range: NSRange(), wrong: wrong, fix: fix, group: .wordChoice, reason: reason)
        retype = RetypeRun(retype: Retype(target: fix, help: .copy), mistake: m)
        showRetype(wrong: false)
    }

    private func showRetype(wrong: Bool) {
        guard let run = retype else { return }
        set(.retype(RetypeCard(before: run.before, target: run.retype.target, typed: run.retype.typed, after: run.after, reason: run.mistake.reason, help: run.retype.help, wrong: wrong, progress: run.retype.progress, inNotch: run.field == nil)))
    }

    /// The person typed in their own app: see what is between the head and the tail now.
    func followRetype() {
        guard let field = retype?.field else { return }
        let number = bump()
        Task {
            try? await Task.sleep(for: .milliseconds(25))
            let text = await Self.away { field.read()?.text }
            guard isCurrent(number), let run = retype, let text else { return }
            guard text.hasPrefix(run.head), text.hasSuffix(run.tail), text.utf16.count >= run.head.utf16.count + run.tail.utf16.count else { return cancelRetype() }
            let typed = (text as NSString).substring(with: NSRange(location: run.head.utf16.count, length: text.utf16.count - run.head.utf16.count - run.tail.utf16.count))
            advance(to: typed, number)
        }
    }

    func typedInNotch(_ text: String) { advance(to: text, bump()) }

    private func advance(to typed: String, _ number: Int) {
        guard let step = retype?.retype.update(typed: typed) else { return }
        if step == .correct { return finishRetype() }
        showRetype(wrong: step == .wrongLetter)
        // Hint and Test: another correct answer also passes, after a short pause.
        guard step == .typing, let run = retype, run.retype.help != .copy, TextScope.wordCount(typed) + 1 >= TextScope.wordCount(run.mistake.wrong), typed != run.mistake.wrong else { return }
        Task {
            try? await Task.sleep(for: .milliseconds(1100))
            guard isCurrent(number), let run = retype else { return }
            let head = run.field == nil ? run.before : run.head, tail = run.field == nil ? run.after : run.tail
            let text = head + typed + tail, start = head.utf16.count
            let sentence = TextScope.sentence(at: start, in: text), words = (text as NSString).substring(with: sentence)
            var found = FastChecker.check(words, dictionary: state.words.dictionary)
            if found.isEmpty { found = await model.check(words) }
            guard isCurrent(number) else { return }
            let mine = NSRange(location: start - sentence.location, length: typed.utf16.count)
            if found.contains(where: { NSIntersectionRange($0.range, mine).length > 0 }) { showRetype(wrong: true) } else if typed.count * 10 >= run.retype.target.count * 6 { finishRetype() }
        }
    }

    private func finishRetype() {
        guard let run = retype else { return }
        retype = nil
        let group = run.mistake.group, isDrill = run.mistake.range.length == 0
        if !isDrill, state.preferences.keepHistory { state.history.addRetype(group: group, rightFirstTime: run.retype.isClean); checkMissions() }
        if let field = run.field {
            forget(run.mistake)
            Task {
                await Self.away { if let now = field.read() { field.putCaret(at: now.text.utf16.count - run.caretFromEnd, in: now) } }
                checkAgain()
            }
        }
        let recent = state.history.recentRetypes(of: group)
        var next: HelpLevel?
        if recent.total >= 5, recent.right >= 5, run.retype.isClean { next = state.preferences.help == .copy ? .hint : state.preferences.help == .hint ? .test : nil }
        let detail = isDrill || recent.total == 0 ? "Typed right" : "\(group.rawValue): \(recent.right) of \(recent.total) right the first time"
        set(.correct(CorrectCard(text: run.retype.typed.trimmingCharacters(in: .whitespaces), detail: detail, nextLevel: next)), close: next == nil ? 2.1 : 9)
    }

    /// Esc brings the old words back. Any other way out leaves the text as it is.
    func cancelRetype(restore: Bool = false) {
        guard let run = retype else { return }
        retype = nil
        _ = bump()
        guard restore, let field = run.field else { return quiet() }
        Task {
            await Self.away {
                guard let now = field.read() else { return }
                let typed = NSRange(location: run.head.utf16.count, length: now.text.utf16.count - run.head.utf16.count - run.tail.utf16.count)
                guard typed.length >= 0, now.text.hasPrefix(run.head), now.text.hasSuffix(run.tail) else { return }
                if field.select(typed, in: now), field.hasKeyboard { TextWriter.type(run.mistake.wrong); usleep(60_000) }
                if let after = field.read() { field.putCaret(at: after.text.utf16.count - run.caretFromEnd, in: after) }
            }
            offerNoMore(run.mistake)
            quiet()
            checkAgain()
        }
    }

    // MARK: After sending

    /// Return was not delayed. The message is gone, and the notch offers the sentence.
    func messageSent(_ text: String, in app: String) async {
        let number = bump()
        let ns = text as NSString
        var found = FastChecker.check(text, dictionary: state.words.dictionary).filter { !$0.isTypo }
        var position = 0
        while position < ns.length {
            let range = TextScope.sentence(at: position, in: text)
            if range.length > 0 {
                let sentence = ns.substring(with: range)
                countWords(in: sentence)
                for var m in await model.check(sentence) where !m.isTypo {
                    m.range.location += range.location
                    if !found.contains(where: { NSIntersectionRange($0.range, m.range).length > 0 }) { found.append(m) }
                }
            }
            position = max(position, NSMaxRange(range)) + 1
        }
        guard isCurrent(number), state.preferences.grammar, let m = found.filter({ stops($0, app) }).max(by: { $0.range.location < $1.range.location }) else { return quiet() }
        let sent = SentMistake(mistake: m, before: line(before: m.range, in: ns), after: line(after: m.range, in: ns))
        sentMistake = sent
        set(.practice(PracticeCard(before: sent.before, fix: m.fix, after: sent.after, reason: m.reason, help: state.preferences.help, sent: true)), close: 9)
    }

    func retypeSent() {
        guard let sent = sentMistake else { return }
        sentMistake = nil
        _ = bump()
        retype = RetypeRun(retype: Retype(target: sent.mistake.fix, help: state.preferences.help), mistake: sent.mistake, before: sent.before, after: sent.after)
        showRetype(wrong: false)
    }

    /// The rest of the same sentence, for the grey text around the words.
    private func line(before range: NSRange, in text: NSString) -> String {
        let s = TextScope.sentence(at: range.location, in: text as String)
        return range.location > s.location ? text.substring(with: NSRange(location: s.location, length: range.location - s.location)) : ""
    }
    private func line(after range: NSRange, in text: NSString) -> String {
        let s = TextScope.sentence(at: range.location, in: text as String)
        return NSMaxRange(s) > NSMaxRange(range) ? text.substring(with: NSRange(location: NSMaxRange(range), length: NSMaxRange(s) - NSMaxRange(range))) : ""
    }
}
