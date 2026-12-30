import OnceoverCore
import SwiftUI

enum SettingsPage: String, CaseIterable, Identifiable {
    case checking = "Checking", practice = "Practice", apps = "Apps", shortcuts = "Shortcuts", look = "Look", privacy = "Privacy"
    var id: Self { self }

    var symbol: String {
        switch self {
        case .checking: "text.badge.checkmark"
        case .practice: "arrow.trianglehead.2.clockwise.rotate.90"
        case .apps: "square.grid.2x2"
        case .shortcuts: "command"
        case .look: "circle.lefthalf.filled"
        case .privacy: "hand.raised"
        }
    }
}

struct SettingsView: View {
    let state: AppState
    @State private var page: SettingsPage
    /// The preview gives its own apps. Nil means the apps of this Mac.
    private let apps: [AppEntry]?

    init(state: AppState, page: SettingsPage = .checking, apps: [AppEntry]? = nil) {
        self.state = state
        self.apps = apps
        _page = State(initialValue: page)
    }

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            ScrollView {
                VStack(alignment: .leading, spacing: 0) { content }
                    .padding(EdgeInsets(top: 6, leading: 26, bottom: 24, trailing: 26))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            // Away from the title bar, so that macOS adds no blur below it.
            .padding(.top, 1)
            .id(page)
        }
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(SettingsPage.allCases) { item in SidebarRow(page: item, isChosen: item == page) { page = item } }
            Spacer()
            Text(AppVersion.text).note().textSelection(.enabled).padding(.horizontal, 10).padding(.bottom, 4)
        }
        .padding(10)
        .frame(width: 184)
        .background(Tone.side, ignoresSafeAreaEdges: .all)
        .focusable()
        .focusEffectDisabled()
        .onMoveCommand { direction in
            let all = SettingsPage.allCases, index = all.firstIndex(of: page)!
            if direction == .down { page = all[min(index + 1, all.count - 1)] }
            if direction == .up { page = all[max(index - 1, 0)] }
        }
    }

    @ViewBuilder private var content: some View {
        switch page {
        case .checking: CheckingPage(state: state)
        case .practice: PracticePage(state: state)
        case .apps: AppsPage(state: state, fixed: apps)
        case .shortcuts: ShortcutsPage(state: state)
        case .look: LookPage(state: state)
        case .privacy: PrivacyPage(state: state)
        }
    }
}

private struct SidebarRow: View {
    let page: SettingsPage
    let isChosen: Bool
    let choose: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: choose) {
            HStack(spacing: 9) {
                Image(systemName: page.symbol).font(.system(size: 13, weight: .medium)).frame(width: 18)
                Text(page.rawValue).font(.system(size: 14, weight: .medium))
                Spacer(minLength: 0)
            }
            .foregroundStyle(isChosen ? .white : Tone.ink)
            .padding(.horizontal, 10)
            .frame(height: 34)
            .background(isChosen ? Tone.fill : hovering ? Tone.ink.opacity(0.06) : .clear, in: .rect(cornerRadius: 9))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }
}

/// A name with an optional line of help on the left, and one control on the right.
struct SettingRow<Control: View>: View {
    let title: String
    var help: String?
    var isLast = false
    @ViewBuilder let control: Control

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                    if let help { Text(help).note().fixedSize(horizontal: false, vertical: true).contentTransition(.opacity) }
                }
                Spacer(minLength: 0)
                control
            }
            .padding(.vertical, 10)
            .frame(minHeight: 54)
            if !isLast { Hairline() }
        }
    }
}

struct SwitchRow: View {
    let title: String
    var help: String?
    var isLast = false
    @Binding var isOn: Bool

    var body: some View {
        SettingRow(title: title, help: help, isLast: isLast) {
            Toggle(title, isOn: $isOn).toggleStyle(GreenSwitch())
        }
    }
}

struct PickRow<Value: Hashable>: View {
    let title: String
    var help: String?
    var isLast = false
    let choices: [(Value, String)]
    @Binding var selection: Value

    var body: some View {
        SettingRow(title: title, help: help, isLast: isLast) {
            Picker(title, selection: $selection) {
                ForEach(choices, id: \.0) { Text($0.1).tag($0.0) }
            }
            .labelsHidden()
            .fixedSize()
        }
    }
}

/// The switch of the mock. The one of macOS turns grey when the window is not in front, and then on looks like off.
struct GreenSwitch: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button { configuration.isOn.toggle() } label: {
            Capsule().fill(configuration.isOn ? Tone.green : Tone.off)
                .frame(width: 42, height: 25)
                .overlay(alignment: configuration.isOn ? .trailing : .leading) {
                    Circle().fill(.white).shadow(color: .black.opacity(0.18), radius: 1.5, y: 1).padding(2.5)
                }
                .animation(.calm(0.3), value: configuration.isOn)
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation { Toggle(isOn: configuration.$isOn) { configuration.label } }
    }
}
