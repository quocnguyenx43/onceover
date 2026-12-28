import OnceoverCore
import SwiftUI

struct VocabList: View {
    let state: AppState
    @State var editing: String?
    @State private var removed: Removed?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            AddWord(prompt: "Word or phrase", add: add)
            if state.words.vocab.isEmpty {
                EmptyList(title: "No saved words", detail: "Select a phrase in any app and press \(state.preferences.shortcuts[.vocab]?.symbols ?? "the shortcut"), or add it here.")
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(state.words.vocab) { word in
                            VocabRow(word: word, isEditing: editing == word.id, edit: { edit(word) }, save: { save(word, meaning: $0, example: $1) }, remove: { remove(word) })
                            if word.id != state.words.vocab.last?.id { Hairline() }
                        }
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            RemovedNote(removed: $removed)
        }
    }

    private func add(_ text: String) -> String? {
        let word = VocabWord(word: text)
        guard !state.words.vocab.contains(where: { $0.id == word.id }) else { return "“\(text)” is already in your list." }
        withAnimation(.calm(0.4)) {
            state.words.vocab.insert(word, at: 0)
            editing = word.id
            removed = nil
        }
        return nil
    }

    private func edit(_ word: VocabWord) { withAnimation(.calm(0.35)) { editing = word.id } }

    private func save(_ word: VocabWord, meaning: String, example: String) {
        withAnimation(.calm(0.35)) {
            editing = nil
            guard let index = state.words.vocab.firstIndex(where: { $0.id == word.id }) else { return }
            state.words.vocab[index].meaning = meaning
            state.words.vocab[index].example = example
        }
    }

    private func remove(_ word: VocabWord) {
        guard let index = state.words.vocab.firstIndex(where: { $0.id == word.id }) else { return }
        withAnimation(.calm(0.35)) {
            state.words.vocab.remove(at: index)
            removed = Removed(word: word.word) {
                if !state.words.vocab.contains(where: { $0.id == word.id }) { state.words.vocab.insert(word, at: min(index, state.words.vocab.count)) }
            }
        }
    }
}

private struct VocabRow: View {
    let word: VocabWord
    let isEditing: Bool
    let edit: () -> Void
    let save: (String, String) -> Void
    let remove: () -> Void

    var body: some View {
        if isEditing {
            VocabEditor(word: word, save: save)
        } else {
            HStack(spacing: 4) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(word.word).fontWeight(.semibold)
                    Text(detail).font(.system(size: 14)).foregroundStyle(Tone.soft)
                }
                Spacer(minLength: 12)
                Text(word.isLearned ? "Learned" : "Used \(word.uses) of 3").font(.system(size: 13)).foregroundStyle(word.isLearned ? Tone.greenText : Tone.soft).padding(.trailing, 6)
                Button("Edit", action: edit).buttonStyle(.quiet).accessibilityLabel("Edit \(word.word)")
                Button("Remove", action: remove).buttonStyle(.quiet).accessibilityLabel("Remove \(word.word)").padding(.trailing, -12)
            }
            .padding(.vertical, 11)
        }
    }

    private var detail: String {
        let parts = [word.meaning, word.example].map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        return parts.isEmpty ? "No meaning yet." : parts.map { ".!?".contains($0.last!) ? $0 : $0 + "." }.joined(separator: " ")
    }
}

private struct VocabEditor: View {
    let word: VocabWord
    let save: (String, String) -> Void
    @State private var meaning: String
    @State private var example: String
    @FocusState private var focused: Bool

    init(word: VocabWord, save: @escaping (String, String) -> Void) {
        self.word = word
        self.save = save
        _meaning = State(initialValue: word.meaning)
        _example = State(initialValue: word.example)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(word.word).fontWeight(.semibold)
            Field(prompt: "Short meaning", text: $meaning, focus: $focused)
            HStack(spacing: 10) {
                Field(prompt: "One example sentence", text: $example)
                Button("Save") { save(meaning, example) }.buttonStyle(PillButton(height: 36))
            }
        }
        .onSubmit { save(meaning, example) }
        .padding(.vertical, 12)
        .onAppear { focused = true }
        .onExitCommand { save(word.meaning, word.example) }
    }
}
