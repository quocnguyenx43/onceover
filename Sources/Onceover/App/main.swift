import AppKit
import OnceoverCore

let arguments = CommandLine.arguments
let app = NSApplication.shared

/// `Onceover --preview <folder>` draws every screen to PNG files and quits.
if let flag = arguments.firstIndex(of: "--preview"), arguments.count > flag + 1 {
    let folder = URL(fileURLWithPath: arguments[flag + 1])
    try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    MainActor.assumeIsolated {
        NotchPreview.render(to: folder)
        WindowsPreview.render(to: folder)
    }
    exit(0)
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var coordinator: Coordinator?
    func applicationDidFinishLaunching(_ notification: Notification) {
        coordinator = Coordinator(state: AppState(history: History()))
        coordinator?.start()
    }
    func applicationWillTerminate(_ notification: Notification) { coordinator?.state.history.finish() }
    /// Opening the app again shows Settings: it has no Dock icon.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        coordinator?.windows.open(.settings)
        return false
    }
}

let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
