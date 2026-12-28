import AppKit
import OnceoverCore
import SwiftUI
import UniformTypeIdentifiers

struct DictionaryList: View {
    let state: AppState
    @State private var removed: Removed?
    @State private var message: String?

    var body: some View {
        let words = state.words.dictionary.sorted { $0.localizedStandardCompare($1) == .orderedAscending }
        VStack(alignment: .leading, spacing: 8) {
            AddWord(prompt: "Word", add: add)
            if words.isEmpty {
                EmptyList(title: "No words here", detail: "Add a name or a technical word. Onceover stops underlining it in every app.")
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(words, id: \.self) { word in
                            HStack {
                                Text(word).fontWeight(.semibold)
                                Spacer()
                                Button("Remove") { remove(word) }.buttonStyle(.quiet).accessibilityLabel("Remove \(word)").padding(.trailing, -12)
                            }
                            .padding(.vertical, 7)
                            if word != words.last { Hairline() }
                        }
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            Hairline()
            HStack(spacing: 2) {
                if removed != nil { RemovedNote(removed: $removed) } else { Text(message ?? "A plain text file, one word per line.").note() }
                Spacer()
                Button("Import") { importWords() }.buttonStyle(.quiet)
                Button("Export") { exportWords(words) }.buttonStyle(.quiet).disabled(words.isEmpty).padding(.trailing, -12)
            }
            .frame(height: 32)
        }
    }

    private func add(_ text: String) -> String? {
        guard !state.words.dictionary.contains(text.lowercased()) else { return "“\(text)” is already in your dictionary." }
        withAnimation(.calm(0.4)) { state.words.addToDictionary(text); removed = nil; message = nil }
        return nil
    }

    private func remove(_ word: String) {
        withAnimation(.calm(0.35)) {
            state.words.dictionary.remove(word)
            removed = Removed(word: word) { state.words.dictionary.insert(word) }
        }
    }

    private func importWords() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.plainText]
        panel.message = "Choose a text file with one word per line."
        show(panel) { url in
            guard let text = try? String(contentsOf: url, encoding: .utf8) else { message = "Could not read this file. Save it as plain text (UTF-8) and try again."; return }
            let before = state.words.dictionary.count
            state.words.addToDictionary(text)
            let added = state.words.dictionary.count - before
            message = added == 0 ? "No new words in this file." : "Added \(added.formatted()) \(added == 1 ? "word" : "words")."
        }
    }

    private func exportWords(_ words: [String]) {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.plainText]
        panel.nameFieldStringValue = "Onceover dictionary.txt"
        show(panel) { url in
            do {
                try (words.joined(separator: "\n") + "\n").write(to: url, atomically: true, encoding: .utf8)
                message = "Saved \(words.count.formatted()) \(words.count == 1 ? "word" : "words")."
            } catch { message = "Could not save the file. \(error.localizedDescription)" }
        }
    }

    private func show(_ panel: NSSavePanel, then use: @escaping (URL) -> Void) {
        guard let window = NSApp.keyWindow else { return }
        removed = nil
        panel.beginSheetModal(for: window) { if $0 == .OK, let url = panel.url { use(url) } }
    }
}
