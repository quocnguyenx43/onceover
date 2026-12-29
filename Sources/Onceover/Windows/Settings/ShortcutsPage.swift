import OnceoverCore
import SwiftUI

extension Command {
    var title: String {
        switch self {
        case .jump: "Jump to the mistake"
        case .practice: "Practice on or off"
        case .write: "Describe and write"
        case .vocab: "Save to vocab"
        case .mask: "Mask or unmask"
        }
    }
}

struct ShortcutsPage: View {
    @Bindable var state: AppState
    @State private var recorder = ShortcutRecorder()

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Command.allCases, id: \.self) { command in
                SettingRow(title: command.title, help: recorder.command == command ? recorder.message ?? "Press the new keys. Esc cancels." : nil) {
                    ShortcutButton(shortcut: state.preferences.shortcuts[command], isWaiting: recorder.command == command) {
                        if recorder.command == command { recorder.stop() } else { recorder.start(command, state: state) }
                    }
                    .accessibilityLabel(command.title)
                    .accessibilityValue(state.preferences.shortcuts[command]?.spoken ?? "None")
                }
            }
            SettingRow(title: "Accept a fix, or start the retype") { fixed("Tab") }
            SettingRow(title: "Ignore", isLast: true) { fixed("Esc") }
            HStack {
                Spacer()
                Button("Reset to default") { recorder.stop(); state.preferences.shortcuts = Preferences.defaultShortcuts }
                    .buttonStyle(.quiet).padding(.trailing, -12)
                    .disabled(state.preferences.shortcuts == Preferences.defaultShortcuts)
            }
            .padding(.top, 8)
        }
        .onDisappear { recorder.stop() }
    }

    private func fixed(_ key: String) -> some View {
        Text(key).font(.system(size: 14)).foregroundStyle(Tone.soft).padding(.horizontal, 14)
    }
}

private struct ShortcutButton: View {
    let shortcut: Shortcut?
    let isWaiting: Bool
    let press: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: press) {
            Text(isWaiting ? "Waiting" : shortcut?.symbols ?? "None")
                .font(.system(size: 14, weight: .medium))
                .tracking(isWaiting ? 0 : 0.6)
                .foregroundStyle(isWaiting ? Tone.blue : Tone.ink)
                .padding(.horizontal, 14)
                .frame(minWidth: 84, minHeight: 30)
                .background(Tone.ink.opacity(hovering ? 0.11 : 0.06), in: .capsule)
                .overlay { if isWaiting { Capsule().strokeBorder(Tone.blue, lineWidth: 1.5) } }
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .animation(.easeOut(duration: 0.2), value: hovering)
    }
}
