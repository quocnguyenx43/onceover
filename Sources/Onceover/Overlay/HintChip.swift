import SwiftUI

/// The small black pill under a mistake: the fix, and the key that accepts it.
@MainActor
final class HintChip {
    private let card: FloatingCard
    private var shown: (fix: String, rect: CGRect)?

    init(state: AppState) { card = FloatingCard(state: state) }

    var frame: CGRect? { card.frame }

    func show(fix: String, at rect: CGRect, onClick: @escaping () -> Void) {
        if frame != nil, let shown, shown == (fix, rect) { return }
        shown = (fix, rect)
        card.show(ChipView(fix: fix, action: onClick), beside: rect, below: 8, above: 4)
    }

    func hide() { shown = nil; card.hide() }
}

struct ChipView: View {
    let fix: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Text(fix).font(.system(size: 15, weight: .medium)).lineLimit(1).frame(maxWidth: 420)
                KeyHint(key: "tab")
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 13)
            .frame(height: 34)
            .background(.black, in: .capsule(style: .circular))
            .overlay { Capsule(style: .circular).strokeBorder(.white.opacity(0.19), lineWidth: 0.5) }
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Fix: \(fix)")
    }
}
