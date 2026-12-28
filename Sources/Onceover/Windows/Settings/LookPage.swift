import OnceoverCore
import ServiceManagement
import SwiftUI

struct LookPage: View {
    @Bindable var state: AppState
    @State private var loginProblem: String?

    var body: some View {
        PickRow(title: "Motion", help: "Less motion keeps the mark still and uses less battery.",
                choices: [(.system, "Same as macOS"), (.full, "Full motion"), (.less, "Less motion")], selection: $state.preferences.motion)
        SettingRow(title: "Open at login", help: loginProblem, isLast: true) {
            HStack(spacing: 8) {
                if loginProblem == LoginItem.needsApproval {
                    Button("Open System Settings") { SMAppService.openSystemSettingsLoginItems() }.buttonStyle(.quiet)
                }
                Toggle("Open at login", isOn: $state.preferences.openAtLogin).toggleStyle(GreenSwitch())
            }
        }
        .onChange(of: state.preferences.openAtLogin) { loginProblem = LoginItem.set(state.preferences.openAtLogin) }
    }
}

enum LoginItem {
    static let needsApproval = "Allow Onceover in System Settings > General > Login Items."

    /// Returns one sentence if macOS did not accept the change.
    static func set(_ on: Bool) -> String? {
        let service = SMAppService.mainApp
        do {
            if on { try service.register() } else if service.status != .notRegistered { try service.unregister() }
        } catch {
            return service.status == .requiresApproval ? needsApproval : "macOS did not accept this change. \(error.localizedDescription)"
        }
        return on && service.status == .requiresApproval ? needsApproval : nil
    }
}
