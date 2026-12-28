import OnceoverCore
import SwiftUI

/// The words fill letter by letter. The person types in the app below, or in the field here.
struct RetypeView: View {
    let card: RetypeCard
    let model: NotchModel
    @State private var text = ""
    @FocusState private var focused: Bool
    @Environment(\.lessMotion) private var lessMotion

    var body: some View {
        CardRow {
            letters
            if card.inNotch { field }
            track
            Text(note).notchNote()
        } buttons: {
            NotchButton(title: card.inNotch ? "Skip" : "Undo", key: "esc") { model.state.perform(.undo) }
        }
    }

    private var note: String {
        if model.pasteBlocked { return "Paste is off while you practise" }
        if card.wrong, card.help != .copy { return "Not yet. Change it and pause." }
        return switch card.help {
        case .copy: card.reason
        case .hint: "Starts with \"\(card.target.prefix(1))\". \(card.reason)"
        case .test: "There is a mistake here."
        }
    }

    private var letters: some View {
        let around = NotchTone.around, start = Text(card.before).foregroundStyle(around), end = Text(card.after).foregroundStyle(around)
        let (done, last, left) = parts, still = lessMotion, isWrong = card.wrong
        return Text("\(start)\(Text(done))\(Text(last).customAttribute(LastLetter()))\(Text(left))\(end)")
            .notchTitle()
            .keyframeAnimator(initialValue: 1.0, trigger: card.typed) { content, time in
                content.textRenderer(LetterRenderer(time: still ? 1 : time, isWrong: isWrong))
            } keyframes: { _ in
                MoveKeyframe(0)
                LinearKeyframe(1, duration: 0.5)
            }
            .accessibilityLabel(card.before + (card.help == .copy ? card.target : card.typed) + card.after)
    }

    /// The letters before the last one, the last one, and the letters that are not typed yet.
    private var parts: (AttributedString, AttributedString, AttributedString) {
        let typed = Array(card.typed), target = Array(card.target)
        guard card.help == .copy else {
            return typed.isEmpty ? ("", "", colored("Type it again", NotchTone.notTyped)) : (colored(card.typed, .white), "", "")
        }
        let right = zip(typed, target).prefix { $0 == $1 }.count
        func letter(_ i: Int) -> AttributedString { colored(String(typed[i]), i < right ? .white : NotchTone.wrong) }
        let done = typed.indices.dropLast().reduce(into: AttributedString()) { $0 += letter($1) }
        return (done, typed.isEmpty ? "" : letter(typed.count - 1), colored(String(target.dropFirst(typed.count)), NotchTone.notTyped))
    }

    private func colored(_ text: String, _ color: Color) -> AttributedString {
        var string = AttributedString(text)
        string.foregroundColor = color
        return string
    }

    private var field: some View {
        TextField("", text: $text, prompt: Text("Type the correct words").foregroundStyle(NotchTone.around))
            .textFieldStyle(.plain)
            .font(.system(size: 16))
            .foregroundStyle(.white)
            .tint(NotchTone.mint)
            .autocorrectionDisabled()
            .focused($focused)
            .frame(height: 32)
            .accessibilityLabel("Type the correct words")
            .onChange(of: text) { model.pasteBlocked = false; model.state.perform(.typedInNotch(text)) }
            .onAppear { Task { focused = true } }
    }

    private var track: some View {
        GeometryReader { space in
            Capsule().fill(.white.opacity(0.12))
            Capsule()
                .fill(.linearGradient(card.wrong ? NotchTone.greyLine : NotchTone.line, startPoint: .leading, endPoint: .trailing))
                .frame(width: space.size.width * min(1, max(0, card.progress)))
        }
        .frame(maxWidth: 270)
        .frame(height: 2)
        .padding(.top, 9).padding(.bottom, 8)
        .animation(lessMotion ? nil : .calm(0.45), value: card.progress)
        .animation(lessMotion ? nil : .easeOut(duration: 0.3), value: card.wrong)
        .accessibilityHidden(true)
    }
}

private struct LastLetter: TextAttribute {}

/// A right letter lights up and calms down. A wrong letter moves a little to each side.
private struct LetterRenderer: TextRenderer {
    let time: Double
    let isWrong: Bool
    var displayPadding: EdgeInsets { EdgeInsets(top: 14, leading: 14, bottom: 14, trailing: 14) }

    func draw(layout: Text.Layout, in context: inout GraphicsContext) {
        for line in layout {
            for run in line {
                guard time < 1, run[LastLetter.self] != nil else { context.draw(run); continue }
                var letter = context
                if isWrong {
                    letter.translateBy(x: time < 0.64 ? -3 * sin(time / 0.64 * 2 * .pi) * (1 - time) : 0, y: 0)
                } else {
                    let light = pow(1 - time, 3)
                    letter.addFilter(.colorMultiply(NotchTone.mint.mix(with: .white, by: 1 - light)))
                    letter.addFilter(.shadow(color: NotchTone.mint.opacity(light), radius: 7))
                }
                letter.draw(run)
            }
        }
    }
}
