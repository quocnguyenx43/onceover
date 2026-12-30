import SwiftUI

/// Describe an idea, then read the text before it goes into the app.
struct WriteView: View {
    let card: WriteCard
    let model: NotchModel
    @State private var idea = ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            switch card {
            case .ask: field.focusIn()
            case .working(let text): field.focusIn().onAppear { if idea.isEmpty { idea = text } }
            case .result(let text):
                CappedScroll(limit: 230) { FocusText(text, size: 18) }
                    .opacity(model.isWorking ? 0.45 : 1)
                    .animation(.easeOut(duration: 0.3), value: model.isWorking)
                buttons(again: "R", main: "Insert", key: "tab") { model.state.perform(.insertDraft) }
            case .failed(let text):
                FocusText(text, size: 18)
                buttons(main: "Try again", key: "R") { model.state.perform(.tryAgain) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var field: some View {
        CardRow {
            input.frame(height: 48) // on the middle of the mark
        } buttons: {
            NotchButton(title: "Close", key: "esc") { model.state.perform(.close) }
            NotchButton(title: "Write", key: "↩", isMain: true, action: submit).disabled(model.isWorking || trimmed.isEmpty)
        }
    }

    private var trimmed: String { idea.trimmingCharacters(in: .whitespacesAndNewlines) }

    private func submit() { if !trimmed.isEmpty { model.state.perform(.describe(trimmed)) } }

    private var input: some View {
        TextField("", text: $idea, prompt: Text("What do you want to say?").foregroundStyle(NotchTone.around))
            .textFieldStyle(.plain)
            .font(.system(size: 19)).tracking(-0.19)
            .foregroundStyle(.white.opacity(model.isWorking ? 0.6 : 1))
            .tint(NotchTone.mint)
            .focused($focused)
            .disabled(model.isWorking)
            .accessibilityLabel("Describe what to write")
            .onSubmit(submit)
            .onAppear { Task { focused = true } }
    }

    private func buttons(again: String? = nil, main: String, key: String, action: @escaping () -> Void) -> some View {
        HStack(spacing: 8) {
            NotchButton(title: "Close", key: "esc") { model.state.perform(.close) }
            if let again { NotchButton(title: "Try again", key: again) { model.state.perform(.tryAgain) }.disabled(model.isWorking) }
            NotchButton(title: main, key: key, isMain: true, action: action).disabled(model.isWorking)
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
        .focusIn(delay: 0.05)
    }
}
