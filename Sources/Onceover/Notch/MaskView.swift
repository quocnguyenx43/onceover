import OnceoverCore
import SwiftUI

/// What will be hidden. The tick of the logo is the checkbox.
struct MaskView: View {
    let items: [PrivateItem]
    let model: NotchModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            CardRow {
                Text(title).notchTitle().foregroundStyle(.white).contentTransition(.numericText())
                Text("Check it. Some data can be missed.").notchNote()
            } buttons: {
                NotchButton(title: "Cancel", key: "esc") { model.state.perform(.close) }
                NotchButton(title: "Hide", key: "↩", isMain: true) { model.state.perform(.hide(model.chosen)) }.disabled(model.chosen.isEmpty)
            }
            .focusIn()
            CappedScroll(limit: 280) {
                VStack(spacing: 2) {
                    ForEach(Array(items.enumerated()), id: \.element) { index, item in
                        MaskRow(item: item, isOn: model.chosen.contains(item)) { toggle(item) }.focusIn(delay: 0.1 + 0.05 * Double(min(index, 8)))
                    }
                }
            }
            .padding(EdgeInsets(top: 0, leading: -12, bottom: -4, trailing: -4))
        }
    }

    private var title: String {
        let count = model.chosen.count
        return count == 0 ? "Nothing will be hidden" : "Hide \(count) \(count == 1 ? "detail" : "details")?"
    }

    private func toggle(_ item: PrivateItem) {
        withAnimation(model.state.lessMotion ? nil : .calm(0.4)) { model.chosen.formSymmetricDifference([item]) }
    }
}

private struct MaskRow: View {
    let item: PrivateItem
    let isOn: Bool
    let toggle: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: toggle) {
            HStack(spacing: 12) {
                TickBox(isOn: isOn)
                Text(item.value).foregroundStyle(isOn ? NotchTone.hex(0xf1f3f8) : NotchTone.around).font(.system(size: 15)).lineLimit(2).multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Text(item.isSure ? item.kind.title : "\(item.kind.title), not sure").font(.system(size: 14)).foregroundStyle(item.isSure ? NotchTone.soft : NotchTone.unsure)
            }
            .padding(.horizontal, 12)
            .frame(minHeight: 40)
            .background(.white.opacity(hovering ? 0.07 : 0), in: .rect(cornerRadius: 12))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .animation(.easeOut(duration: 0.2), value: hovering)
        .onHover { hovering = $0 }
        .accessibilityRepresentation { Toggle("\(item.kind.title) \(item.value)", isOn: Binding(get: { isOn }, set: { _ in toggle() })) }
    }
}

/// The tick of the logo is on, a short grey line is off.
struct TickBox: View {
    let isOn: Bool
    private static let tick = MarkShape.path(MarkShape.tick)

    var body: some View {
        let style = StrokeStyle(lineWidth: 1.93, lineCap: .round, lineJoin: .round)
        ZStack {
            Rule().stroke(NotchTone.off, style: style).opacity(isOn ? 0 : 1)
            Tick().trim(from: 0, to: isOn ? 1 : 0).stroke(NotchTone.mint, style: style).opacity(isOn ? 1 : 0)
        }
        .frame(width: 22, height: 22)
    }

    private struct Tick: Shape {
        func path(in rect: CGRect) -> Path { TickBox.tick.applying(CGAffineTransform(scaleX: rect.width / 100, y: rect.height / 100)) }
    }

    private struct Rule: Shape {
        func path(in rect: CGRect) -> Path { Path { $0.move(to: CGPoint(x: rect.width / 4, y: rect.midY)); $0.addLine(to: CGPoint(x: rect.width * 0.75, y: rect.midY)) } }
    }
}
