import SwiftUI

struct MistakeCard: Equatable {
    /// The fix, or "Mistake" when the help level hides the answer.
    var title: String
    var reason: String
    var isTypo: Bool
    /// true: the main button is Retype it. false: Fix.
    var mustRetype: Bool
}

enum MistakeChoice { case fix, retype, addToDictionary, notAMistake }

/// The small panel for one underline. The caller hides it: `frame` tells if the pointer is still on it.
@MainActor
final class MistakePopover {
    private let card: FloatingCard

    init(state: AppState) { card = FloatingCard(state: state) }

    var frame: CGRect? { card.frame }

    func show(_ mistake: MistakeCard, at rect: CGRect, onChoice: @escaping (MistakeChoice) -> Void) {
        card.show(MistakeView(card: mistake, choose: { [weak self] in self?.hide(); onChoice($0) }), beside: rect, below: 8, above: 6)
    }

    func hide() { card.hide() }
}

struct MistakeView: View {
    let card: MistakeCard
    let choose: (MistakeChoice) -> Void

    var body: some View {
        Hug(limit: 360) { VStack(alignment: .leading, spacing: 0) {
            Text(card.title).font(.system(size: 15, weight: .semibold)).foregroundStyle(Tone.ink)
            Text(card.reason).font(.system(size: 14)).foregroundStyle(Tone.soft).padding(.top, 2)
            HStack(spacing: 2) {
                Button(card.mustRetype ? "Retype it" : "Fix") { choose(card.mustRetype ? .retype : .fix) }.buttonStyle(.pill).padding(.trailing, 2)
                if card.isTypo { Button("Add to dictionary") { choose(.addToDictionary) }.buttonStyle(.quiet) }
                Button("Not a mistake") { choose(.notAMistake) }.buttonStyle(.quiet)
            }
            .fixedSize()
            .padding(.top, 11)
        } }
        .padding(EdgeInsets(top: 12, leading: 14, bottom: 12, trailing: 14))
        .background(Tone.window, in: .rect(cornerRadius: 12))
    }
}

/// As wide as its content, up to a limit. Longer text breaks into lines.
private struct Hug: Layout {
    let limit: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal = subviews[0].sizeThatFits(.unspecified)
        return ideal.width <= limit ? ideal : subviews[0].sizeThatFits(ProposedViewSize(width: limit, height: nil))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews[0].place(at: bounds.origin, proposal: ProposedViewSize(bounds.size))
    }
}
