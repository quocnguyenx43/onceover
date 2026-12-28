import Observation
import SwiftUI

@MainActor @Observable
final class IntroStage {
    var showText = false
    var showSkip = false
    var isLeaving = false
}

/// The words and the two buttons of the first launch.
struct IntroText: View {
    let stage: IntroStage
    let lessMotion: Bool
    let start: () -> Void
    let skip: () -> Void

    var body: some View {
        GeometryReader { space in
            let layout = IntroLayout(size: space.size), isIn = stage.showText && !stage.isLeaving
            VStack(spacing: 0) {
                Text("Write in any app. Get it right yourself.")
                    .font(.system(size: min(38, max(25, space.size.width * 0.03)) * layout.scale, weight: .medium)).tracking(-0.95 * layout.scale)
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)
                Text("Onceover finds the mistake. You type it again, and it sticks.")
                    .font(.system(size: 16 * layout.scale))
                    .foregroundStyle(Color(red: 0.773, green: 0.827, blue: 0.894))
                    .padding(.top, 9 * layout.scale).padding(.bottom, 22 * layout.scale)
                Button("Get started", action: start).buttonStyle(IntroButton(isMain: true)).keyboardShortcut(.defaultAction)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity)
            .opacity(isIn ? 1 : 0)
            .blur(radius: isIn || lessMotion ? 0 : 10)
            .offset(y: isIn || lessMotion || stage.isLeaving ? 0 : 8)
            .animation(stage.isLeaving ? .easeOut(duration: 0.35) : .easeOut(duration: lessMotion ? 0.4 : 1.1), value: isIn)
            .padding(.top, layout.textTop)

            Button("Skip intro", action: skip).buttonStyle(IntroButton(isMain: false)).keyboardShortcut(.cancelAction)
                .opacity(stage.showSkip && !stage.isLeaving ? 1 : 0)
                .animation(.easeOut(duration: stage.isLeaving ? 0.2 : 0.5), value: stage.showSkip && !stage.isLeaving)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .padding(28)
        }
        .disabled(stage.isLeaving)
    }
}

private struct IntroButton: ButtonStyle {
    let isMain: Bool

    func makeBody(configuration: Configuration) -> some View { Pill(configuration: configuration, isMain: isMain) }

    private struct Pill: View {
        let configuration: Configuration
        let isMain: Bool
        @State private var hovering = false

        var body: some View {
            configuration.label
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(isMain ? Color(red: 0.016, green: 0.063, blue: 0.118) : Color(red: 0.894, green: 0.922, blue: 0.961))
                .padding(.horizontal, 22)
                .frame(height: 44)
                .background(isMain ? Color.white.opacity(hovering ? 0.88 : 1) : Color.black.opacity(hovering ? 0.75 : 0.5), in: .capsule)
                .contentShape(.capsule)
                .scaleEffect(configuration.isPressed ? 0.97 : 1)
                .animation(.calm(0.25), value: configuration.isPressed)
                .animation(.easeOut(duration: 0.2), value: hovering)
                .onHover { hovering = $0 }
        }
    }
}
