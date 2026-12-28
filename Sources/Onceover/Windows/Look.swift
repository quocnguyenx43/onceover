import AppKit
import SwiftUI

/// Colors of the windows, from design/tokens.css and design/mock/app.css.
enum Tone {
    static let window = pair(0xfbfcfe, 0x16181f)
    static let side = pair(0xedf1f7, 0x1d2029)
    static let field = pair(0xffffff, 0x0f1117)
    static let ink = pair(0x10162a, 0xeef2fb)
    static let soft = pair(0x53607c, 0xa3aec6)
    static let line = pair(0xe3e8f1, 0x282d38)
    static let hover = pair(0xe4eaf5, 0x272c38)
    static let blue = pair(0x1b4fe0, 0x7fb0ff)
    static let fill = pair(0x1d4ed8, 0x2f62ea)
    static let green = pair(0x0b7a48, 0x1f9d62)
    static let greenText = pair(0x0b7a48, 0x5fe0a0)
    static let off = pair(0xaab3c5, 0x4a5162)
    static let pill = pair(0x10162a, 0xffffff)
    static let pillHover = pair(0x2b3452, 0xd8deea)
    static let onPill = pair(0xffffff, 0x0b0e15)
    static let night = Color(nsColor: hex(0x05070d))

    static let windowNS = pairNS(0xfbfcfe, 0x16181f)

    private static func pair(_ light: Int, _ dark: Int) -> Color { Color(nsColor: pairNS(light, dark)) }

    private static func pairNS(_ light: Int, _ dark: Int) -> NSColor {
        NSColor(name: nil) { $0.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? hex(dark) : hex(light) }
    }

    private static func hex(_ value: Int) -> NSColor {
        NSColor(srgbRed: CGFloat(value >> 16 & 255) / 255, green: CGFloat(value >> 8 & 255) / 255, blue: CGFloat(value & 255) / 255, alpha: 1)
    }
}

extension Animation {
    /// The easing of the design system, `--tc-ease`.
    static func calm(_ seconds: Double) -> Animation { .timingCurve(0.22, 1, 0.36, 1, duration: seconds) }
}

/// The main action: an ink pill on light, a white pill on dark. One in each view.
struct PillButton: ButtonStyle {
    var height: CGFloat = 34

    func makeBody(configuration: Configuration) -> some View { Pill(configuration: configuration, height: height) }

    private struct Pill: View {
        let configuration: Configuration
        let height: CGFloat
        @Environment(\.isEnabled) private var enabled
        @State private var hovering = false

        var body: some View {
            configuration.label
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Tone.onPill)
                .padding(.horizontal, height / 2)
                .frame(minHeight: height)
                .background(hovering ? Tone.pillHover : Tone.pill, in: .capsule)
                .contentShape(.capsule)
                .opacity(enabled ? 1 : 0.4)
                .scaleEffect(configuration.isPressed ? 0.97 : 1)
                .animation(.calm(0.25), value: configuration.isPressed)
                .animation(.easeOut(duration: 0.2), value: hovering)
                .onHover { hovering = $0 && enabled }
        }
    }
}

/// Every other action: only text, with a soft pill under the pointer.
struct QuietButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { Quiet(configuration: configuration) }

    private struct Quiet: View {
        let configuration: Configuration
        @Environment(\.isEnabled) private var enabled
        @State private var hovering = false

        var body: some View {
            configuration.label
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(hovering ? Tone.ink : Tone.soft)
                .padding(.horizontal, 12)
                .frame(minHeight: 30)
                .background(Tone.ink.opacity(configuration.isPressed ? 0.12 : hovering ? 0.07 : 0), in: .capsule)
                .contentShape(.capsule)
                .opacity(enabled ? 1 : 0.4)
                .animation(.easeOut(duration: 0.2), value: hovering)
                .onHover { hovering = $0 && enabled }
        }
    }
}

extension ButtonStyle where Self == PillButton {
    static var pill: PillButton { PillButton() }
}

extension ButtonStyle where Self == QuietButton {
    static var quiet: QuietButton { QuietButton() }
}

/// Two or three choices side by side, as in the mock.
struct Segments<Value: Hashable>: View {
    let label: String
    let choices: [(Value, String)]
    @Binding var selection: Value
    @Namespace private var space

    var body: some View {
        HStack(spacing: 0) {
            ForEach(choices, id: \.0) { value, title in
                Button { withAnimation(.calm(0.35)) { selection = value } } label: {
                    Text(title)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(selection == value ? Tone.ink : Tone.soft)
                        .padding(.horizontal, 14)
                        .frame(height: 28)
                        .background {
                            if selection == value {
                                RoundedRectangle(cornerRadius: 7).fill(Tone.field)
                                    .shadow(color: .black.opacity(0.14), radius: 1.5, y: 1)
                                    .matchedGeometryEffect(id: "chosen", in: space)
                            }
                        }
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == value ? .isSelected : [])
            }
        }
        .padding(2)
        .background(Tone.side, in: .rect(cornerRadius: 9))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(label)
    }
}

/// A plain text field with a thin border that turns blue while you type.
struct Field: View {
    let prompt: String
    @Binding var text: String
    var focus: FocusState<Bool>.Binding?
    @FocusState private var own: Bool

    var body: some View {
        TextField("", text: $text)
            .textFieldStyle(.plain)
            .accessibilityLabel(prompt)
            // The system draws a prompt too dark here, so this draws its own.
            .background(alignment: .leading) { if text.isEmpty { Text(prompt).foregroundStyle(Tone.soft.opacity(0.75)).allowsHitTesting(false).accessibilityHidden(true) } }
            .font(.system(size: 15))
            .focused(focus ?? $own)
            .padding(.horizontal, 11)
            .frame(height: 36)
            .background(Tone.field, in: .rect(cornerRadius: 9))
            .overlay { RoundedRectangle(cornerRadius: 9).strokeBorder(isFocused ? Tone.blue : Tone.line, lineWidth: isFocused ? 1.5 : 1) }
            .animation(.easeOut(duration: 0.15), value: isFocused)
    }

    private var isFocused: Bool { focus?.wrappedValue ?? own }
}

struct Hairline: View {
    var body: some View { Rectangle().fill(Tone.line).frame(height: 1) }
}

extension Text {
    func note() -> some View { font(.system(size: 13)).foregroundStyle(Tone.soft) }
}
