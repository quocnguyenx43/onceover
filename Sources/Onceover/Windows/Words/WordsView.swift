import OnceoverCore
import SwiftUI

enum WordsTab { case vocab, dictionary }

struct WordsView: View {
    let state: AppState
    @State private var tab: WordsTab
    private let editing: String?

    init(state: AppState, tab: WordsTab = .vocab, editing: String? = nil) {
        self.state = state
        self.editing = editing
        _tab = State(initialValue: tab)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Segments(label: "List", choices: [(.vocab, "Vocab"), (.dictionary, "Dictionary")], selection: $tab)
                Spacer()
                Text(tab == .vocab ? "Words you want to use more" : "Words that are never underlined").note()
            }
            .padding(.bottom, 14)
            switch tab {
            case .vocab: VocabList(state: state, editing: editing)
            case .dictionary: DictionaryList(state: state)
            }
        }
        .padding(EdgeInsets(top: 10, leading: 24, bottom: 16, trailing: 24))
    }
}

/// The field on top of both lists.
struct AddWord: View {
    let prompt: String
    /// Returns a message when the word cannot be added.
    let add: (String) -> String?
    @State private var text = ""
    @State private var message: String?
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                Field(prompt: prompt, text: $text, focus: $focused).onSubmit(submit)
                Button("Add", action: submit).buttonStyle(PillButton(height: 36)).disabled(clean.isEmpty)
            }
            if let message { Text(message).note() }
        }
        .onChange(of: text) { if !text.isEmpty { message = nil } }
    }

    private var clean: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    private func submit() {
        guard !clean.isEmpty else { return }
        message = add(clean)
        text = ""
        focused = true
    }
}

struct EmptyList: View {
    let title: String
    let detail: String

    var body: some View {
        VStack(spacing: 6) {
            Text(title).font(.system(size: 17, weight: .semibold))
            Text(detail).foregroundStyle(Tone.soft).multilineTextAlignment(.center).frame(maxWidth: 400)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.bottom, 30)
    }
}

/// "Removed" with a way back, below the list.
struct Removed {
    let word: String
    let restore: () -> Void
}

struct RemovedNote: View {
    @Binding var removed: Removed?

    var body: some View {
        if let removed {
            HStack(spacing: 2) {
                Text("Removed “\(removed.word)”.").note().lineLimit(1)
                Button("Undo") { removed.restore(); self.removed = nil }.buttonStyle(.quiet)
            }
            .transition(.opacity)
        }
    }
}
