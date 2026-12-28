import AppKit
import OnceoverCore
import SwiftUI
import UniformTypeIdentifiers

struct AppEntry: Identifiable {
    let id: String
    let name: String
    let icon: NSImage

    init?(id: String) {
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) else { return nil }
        self.init(id: id, url: url)
    }

    init(id: String, url: URL) {
        self.id = id
        name = FileManager.default.displayName(atPath: url.path).replacingOccurrences(of: ".app", with: "")
        icon = NSWorkspace.shared.icon(forFile: url.path)
    }

    /// Apps that are open now, and apps that already have a rule.
    static func all(configured: some Sequence<String>) -> [AppEntry] {
        let open = NSWorkspace.shared.runningApplications.filter { $0.activationPolicy == .regular && $0 != .current }.compactMap(\.bundleIdentifier)
        return Set(open).union(configured).compactMap { AppEntry(id: $0) }.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}

struct AppsPage: View {
    @Bindable var state: AppState
    let fixed: [AppEntry]?
    @State private var apps: [AppEntry] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Open apps, and apps that you changed. Terminals and code editors start as off.").note().padding(.vertical, 10)
            ForEach(fixed ?? apps) { app in row(app) }
            HStack {
                Text("Password fields are always off.").note()
                Spacer()
                Button("Add app") { addApp() }.buttonStyle(.quiet).padding(.trailing, -12)
            }
            .padding(.top, 12)
        }
        .onAppear(perform: reload)
        .onReceive(NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.didLaunchApplicationNotification)) { _ in reload() }
    }

    private func row(_ app: AppEntry) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 11) {
                Image(nsImage: app.icon).resizable().frame(width: 28, height: 28).accessibilityHidden(true)
                Text(app.name).lineLimit(1)
                Spacer()
                Picker(app.name, selection: rule(app.id)) {
                    Text("On").tag(AppRule.on)
                    Text("Practice off").tag(AppRule.practiceOff)
                    Text("Off").tag(AppRule.off)
                }
                .labelsHidden()
                .fixedSize()
            }
            .frame(height: 46)
            Hairline()
        }
    }

    private func rule(_ id: String) -> Binding<AppRule> {
        Binding { state.preferences.rule(for: id) } set: { state.preferences.apps[id] = $0 }
    }

    private func reload() {
        if fixed == nil { apps = AppEntry.all(configured: state.preferences.apps.keys) }
    }

    private func addApp() {
        guard let window = NSApp.keyWindow else { return }
        let panel = NSOpenPanel()
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.allowedContentTypes = [.application]
        panel.prompt = "Add"
        panel.beginSheetModal(for: window) { answer in
            guard answer == .OK, let url = panel.url, let id = Bundle(url: url)?.bundleIdentifier else { return }
            state.preferences.apps[id] = state.preferences.rule(for: id)
            reload()
        }
    }
}
