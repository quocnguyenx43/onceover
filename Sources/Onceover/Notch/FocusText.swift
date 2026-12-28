import SwiftUI

/// Words come into focus one after another, 55 ms apart.
struct FocusText: View {
    struct Part { let text: String; var color = NotchTone.text }

    let parts: [Part]
    var size: CGFloat = 22
    @State private var elapsed = 0.0
    @Environment(\.lessMotion) private var lessMotion

    init(_ text: String, size: CGFloat = 22) { self.init([Part(text: text)], size: size) }
    init(_ parts: [Part], size: CGFloat = 22) { self.parts = parts; self.size = size }

    var body: some View {
        let words = Self.words(in: parts), total = FocusRenderer.end(of: words.count)
        words.enumerated().reduce(Text("")) { text, word in
            Text("\(text)\(Text(word.element.text).foregroundStyle(word.element.color).customAttribute(WordIndex(value: word.offset)))")
        }
        .notchTitle(size: size)
        .textRenderer(FocusRenderer(elapsed: lessMotion ? total : elapsed))
        .onAppear { withAnimation(lessMotion ? nil : .linear(duration: total)) { elapsed = total } }
    }

    /// Each word keeps the space after it, so that the text breaks into lines as usual.
    private static func words(in parts: [Part]) -> [Part] {
        parts.flatMap { part in
            var words: [Part] = [], word = ""
            for character in part.text {
                if !character.isWhitespace, word.last?.isWhitespace == true { words.append(Part(text: word, color: part.color)); word = "" }
                word.append(character)
            }
            return word.isEmpty ? words : words + [Part(text: word, color: part.color)]
        }
    }
}

extension View {
    func notchTitle(size: CGFloat = 22) -> some View {
        font(.system(size: size, weight: .medium)).tracking(size * (size < 20 ? -0.01 : -0.018)).lineSpacing(size * (size < 20 ? 0.21 : 0.12))
            .fixedSize(horizontal: false, vertical: true).padding(.vertical, size * 0.06)
    }
}

private struct WordIndex: TextAttribute { let value: Int }

private struct FocusRenderer: TextRenderer {
    var elapsed: Double
    var animatableData: Double { get { elapsed } set { elapsed = newValue } }
    var displayPadding: EdgeInsets { EdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12) }

    /// The words wait until the mark has moved past them.
    private static let wait = 0.16
    private static let curve = UnitCurve.bezier(startControlPoint: UnitPoint(x: 0.22, y: 1), endControlPoint: UnitPoint(x: 0.36, y: 1))
    static func end(of words: Int) -> Double { wait + 0.55 + 0.055 * Double(words) }

    func draw(layout: Text.Layout, in context: inout GraphicsContext) {
        for line in layout {
            for run in line {
                let index = run[WordIndex.self]?.value ?? 0
                let shown = Self.curve.value(at: min(1, max(0, (elapsed - Self.wait - 0.055 * Double(index)) / 0.55)))
                guard shown < 0.999 else { context.draw(run); continue }
                var word = context
                word.opacity = shown
                word.translateBy(x: 0, y: 5 * (1 - shown))
                word.addFilter(.blur(radius: 8 * (1 - shown)))
                word.draw(run)
            }
        }
    }
}
