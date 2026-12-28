import SwiftUI

/// Colors on black, from design/tokens.css and design/mock/app.css.
enum NotchTone {
    static let coral = hex(0xff8f73), mint = hex(0x8ff0c4)
    static let text = Color.white
    static let ear = hex(0xb9c0cf)
    static let soft = hex(0x949cac)
    static let around = hex(0x7d8595)
    static let notTyped = hex(0x686f7e)
    static let wrong = hex(0xff9b82)
    static let button = hex(0xaab1c0)
    static let row = hex(0xe7eaf1)
    static let unsure = hex(0xffb8a5)
    static let off = hex(0x5d6472)
    static let line = Gradient(colors: [coral, .white, mint])
    static let greyLine = Gradient(colors: [hex(0x737373), hex(0xb2b2b2), hex(0x9c9c9c)])

    static func hex(_ value: Int) -> Color {
        Color(.sRGB, red: Double(value >> 16 & 255) / 255, green: Double(value >> 8 & 255) / 255, blue: Double(value & 255) / 255)
    }
}

extension Animation {
    static let notch = Animation.interpolatingSpring(stiffness: 240, damping: 26)
}

/// White pill for the main action, plain grey text for the others.
struct NotchButton: View {
    let title: String
    var key = ""
    var isMain = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(title)
                if !key.isEmpty { KeyHint(key: key) }
            }
        }
        .buttonStyle(Style(isMain: isMain))
        .accessibilityLabel(title)
    }

    private struct Style: ButtonStyle {
        let isMain: Bool
        func makeBody(configuration: Configuration) -> some View { Pill(configuration: configuration, isMain: isMain) }
    }

    private struct Pill: View {
        let configuration: ButtonStyleConfiguration
        let isMain: Bool
        @State private var hovering = false
        @Environment(\.isEnabled) private var enabled

        var body: some View {
            configuration.label
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(isMain ? .black : hovering ? .white : NotchTone.button)
                .padding(.horizontal, 13)
                .frame(height: 36)
                .background(isMain ? hovering ? NotchTone.hex(0xdfe5ef) : .white : .white.opacity(hovering ? 0.1 : 0), in: .capsule(style: .circular))
                .contentShape(.capsule)
                .opacity(enabled ? 1 : 0.35)
                .scaleEffect(configuration.isPressed ? 0.97 : 1)
                .animation(.calm(0.25), value: hovering)
                .animation(.calm(0.25), value: configuration.isPressed)
                .onHover { hovering = $0 && enabled }
                .fixedSize()
        }
    }
}

struct KeyHint: View {
    let key: String
    var body: some View { Text(key).font(.system(size: 12, weight: .medium)).tracking(0.4).opacity(0.55) }
}

extension Text {
    /// The grey line under a title.
    func notchNote() -> some View {
        font(.system(size: 14)).foregroundStyle(NotchTone.soft).lineSpacing(3).fixedSize(horizontal: false, vertical: true).padding(.vertical, 1.7)
    }
}

/// Content comes into focus from a light blur.
struct FocusIn: ViewModifier {
    let delay: Double
    @State private var shown = false
    @Environment(\.lessMotion) private var lessMotion

    func body(content: Content) -> some View {
        let clear = shown || lessMotion
        content
            .opacity(clear ? 1 : 0)
            .blur(radius: clear ? 0 : 8)
            .offset(y: clear ? 0 : 5)
            .animation(lessMotion ? nil : .calm(0.5).delay(delay), value: shown)
            .onAppear { shown = true }
    }
}

extension View {
    func focusIn(delay: Double = 0) -> some View { modifier(FocusIn(delay: delay)) }
}

/// Old content goes out of focus in 170 ms. New content brings its own way in.
struct FocusOut: ViewModifier {
    let amount: Double
    func body(content: Content) -> some View { content.opacity(1 - amount).blur(radius: 6 * amount).allowsHitTesting(amount == 0) }
}

extension AnyTransition {
    static let focusOut = AnyTransition.asymmetric(insertion: .identity, removal: .modifier(active: FocusOut(amount: 1), identity: FocusOut(amount: 0)).animation(.easeOut(duration: 0.17)))
}

/// Long content scrolls, short content keeps its own height.
struct CappedScroll<Content: View>: View {
    let limit: CGFloat
    @ViewBuilder let content: Content
    @State private var height: CGFloat = 0

    var body: some View {
        if height > limit {
            ScrollView { measured }.scrollIndicators(.automatic).frame(height: limit)
        } else {
            measured
        }
    }

    private var measured: some View {
        content.fixedSize(horizontal: false, vertical: true).onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
    }
}
