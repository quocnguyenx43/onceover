import OnceoverCore
import SwiftUI

/// Three questions: permission, IELTS target, practice on or off. The mark goes from the wave to the tick.
struct OnboardingView: View {
    enum Step: Int, CaseIterable { case permission, target, practice }

    @Bindable var state: AppState
    let close: () -> Void
    @State private var step: Step
    @State private var asked: Bool

    init(state: AppState, step: Step? = nil, asked: Bool = false, close: @escaping () -> Void) {
        self.state = state
        self.close = close
        _step = State(initialValue: step ?? (state.hasPermission ? .target : .permission))
        _asked = State(initialValue: asked)
    }

    var body: some View {
        VStack(spacing: 0) {
            MarkTile(state: mark).padding(.top, 14).padding(.bottom, 20)
            VStack(spacing: 0) {
                switch step {
                case .permission: permission
                case .target: target
                case .practice: practice
                }
            }
            .id(step)
            .transition(.asymmetric(insertion: .focus.animation(.calm(state.lessMotion ? 0.2 : 0.5).delay(0.12)), removal: .opacity.animation(.easeOut(duration: 0.12))))
        }
        .multilineTextAlignment(.center)
        .padding(EdgeInsets(top: 0, leading: 28, bottom: 24, trailing: 28))
        .frame(maxHeight: .infinity, alignment: .top)
        .onChange(of: state.hasPermission) { if state.hasPermission && step == .permission { go(.target) } }
    }

    private var mark: MarkState {
        switch step {
        case .permission: .found
        case .target: .rest
        case .practice: .right
        }
    }

    private func go(_ next: Step) { withAnimation { step = next } }

    @ViewBuilder private var permission: some View {
        title("Let Onceover read your text fields")
        Text("macOS will ask for Accessibility access. Onceover needs it to find mistakes and write the fix. Your text stays on this Mac.")
            .foregroundStyle(Tone.soft).lineSpacing(2).frame(maxWidth: 350)
        if asked {
            VStack(alignment: .leading, spacing: 9) {
                help(1, "Open System Settings > Privacy & Security > Accessibility.")
                help(2, "Turn on Onceover in the list.")
                help(3, "Come back here. This step goes on by itself.")
            }
            .multilineTextAlignment(.leading)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Tone.side, in: .rect(cornerRadius: 12))
            .padding(.top, 20)
            .transition(.focus)
        }
        Spacer()
        if asked {
            Button("Open System Settings") { Permission.openSettings() }.buttonStyle(PillButton(height: 38)).keyboardShortcut(.defaultAction)
        } else {
            Button("Allow access") {
                Permission.ask()
                withAnimation(.calm(0.5)) { asked = true }
            }
            .buttonStyle(PillButton(height: 38)).keyboardShortcut(.defaultAction)
        }
        Button("Skip for now") { go(.target) }.buttonStyle(.quiet).padding(.top, 6)
    }

    private func help(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text("\(number)").font(.system(size: 14, weight: .semibold)).monospacedDigit().foregroundStyle(Tone.soft)
            Text(text).font(.system(size: 14)).fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder private var target: some View {
        title("Which IELTS band do you want?")
        VStack(spacing: 8) {
            choice("5.5", "Tense, agreement, missing \"to\"", Band.five, $state.preferences.target)
            choice("6.5", "Adds articles, prepositions, plurals", Band.six, $state.preferences.target)
            choice("7.5", "Adds phrasal verbs and word choice", Band.seven, $state.preferences.target)
            choice("No target", "Stops you for every grammar mistake", nil, $state.preferences.target)
        }
        Spacer()
        Button("Continue") { go(.practice) }.buttonStyle(PillButton(height: 38)).keyboardShortcut(.defaultAction)
    }

    @ViewBuilder private var practice: some View {
        title("Do you want to retype your mistakes?")
        VStack(spacing: 8) {
            choice("Yes, practice mode", "You type the correct words yourself", true, $state.preferences.practice)
            choice("No, let Tab fix them", "Faster, but you learn less", false, $state.preferences.practice)
        }
        Spacer()
        Button("Start writing", action: finish).buttonStyle(PillButton(height: 38)).keyboardShortcut(.defaultAction)
    }

    private func finish() {
        state.preferences.didOnboard = true
        if state.preferences.openAtLogin { _ = LoginItem.set(true) }
        close()
    }

    private func title(_ text: String) -> some View {
        Text(text).font(.system(size: 26, weight: .semibold)).tracking(-0.6).frame(maxWidth: 360).fixedSize(horizontal: false, vertical: true).padding(.bottom, 16)
            .accessibilityAddTraits(.isHeader)
    }

    private func choice<Value: Equatable>(_ title: String, _ detail: String, _ value: Value, _ selection: Binding<Value>) -> some View {
        ChoiceRow(title: title, detail: detail, isChosen: selection.wrappedValue == value) { selection.wrappedValue = value }
    }
}

private struct ChoiceRow: View {
    let title: String
    let detail: String
    let isChosen: Bool
    let choose: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: choose) {
            VStack(alignment: .leading, spacing: 1) {
                Text(title).fontWeight(.medium)
                Text(detail).note()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 15)
            .frame(height: 54)
            .background(Tone.ink.opacity(hovering ? 0.1 : 0.06), in: .rect(cornerRadius: 12))
            .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(Tone.blue, lineWidth: 2).opacity(isChosen ? 1 : 0) }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .animation(.easeOut(duration: 0.2), value: hovering)
        .animation(.calm(0.25), value: isChosen)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }
}

/// Content comes into focus from a light blur, as in the notch.
private struct Focus: ViewModifier {
    let away: Bool
    func body(content: Content) -> some View { content.blur(radius: away ? 8 : 0).opacity(away ? 0 : 1).offset(y: away ? 5 : 0) }
}

extension AnyTransition {
    static var focus: AnyTransition { .modifier(active: Focus(away: true), identity: Focus(away: false)) }
}
