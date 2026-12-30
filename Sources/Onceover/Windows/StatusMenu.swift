import AppKit
import Observation
import OnceoverCore

/// The mark in the menu bar: it shows that the app is running, and opens everything.
@MainActor
final class StatusMenu: NSObject, NSMenuDelegate {
    private let state: AppState
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private var watcher: Task<Void, Never>?

    init(state: AppState) {
        self.state = state
        super.init()
        let menu = NSMenu()
        menu.delegate = self
        menu.autoenablesItems = false
        item.menu = menu
        item.button?.image = Self.icon
        watcher = Task { [weak self] in
            for await reason in Observations({ state.offReason }) {
                self?.item.button?.appearsDisabled = reason != nil
                self?.item.button?.toolTip = "Onceover: \(reason ?? "Ready")"
            }
        }
    }

    /// Only the outline counts: macOS gives it the color of the menu bar.
    private static let icon: NSImage = {
        let size = 18.0
        let image = NSImage(size: NSSize(width: size, height: size), flipped: true) { _ in
            guard let context = NSGraphicsContext.current?.cgContext else { return false }
            context.scaleBy(x: size / 100, y: size / 100)
            context.addPath(MarkShape.path(MarkShape.rest).cgPath)
            context.setLineWidth(8.5)
            context.setLineCap(.round)
            context.setLineJoin(.round)
            context.strokePath()
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "Onceover"
        return image
    }()

    func menuWillOpen(_ menu: NSMenu) { if state.notch.closesOnOutsideClick { state.perform(.close) } }

    func menuNeedsUpdate(_ menu: NSMenu) { menu.items = Self.items(state) }

    static func items(_ state: AppState) -> [NSMenuItem] {
        func row(_ title: String, _ symbol: String, _ action: Action, _ command: Command? = nil) -> NSMenuItem {
            let row = ActionItem(title: title) { state.perform(action) }
            row.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
            if let shortcut = command.flatMap({ state.preferences.shortcuts[$0] }) { row.show(shortcut) }
            return row
        }
        let status = NSMenuItem(title: state.offReason ?? "Ready", action: nil, keyEquivalent: "")
        status.isEnabled = false
        let version = NSMenuItem(title: AppVersion.text, action: nil, keyEquivalent: "")
        version.isEnabled = false
        let practice = row("Practice mode", MenuIcon.practice, .togglePractice, .practice)
        practice.state = state.preferences.practice ? .on : .off
        return [status]
            + (state.hasPermission ? [] : [row("Allow access", MenuIcon.access, .open(.onboarding))])
            + [
                .separator(),
                row("Jump to the mistake", MenuIcon.jump, .jump, .jump), practice,
                row("Describe and write", MenuIcon.write, .openWrite, .write),
                row("Mask or unmask", MenuIcon.mask, .mask, .mask),
                .separator(),
                row("Stats", "chart.line.downtrend.xyaxis", .open(.stats)),
                row("Words", "character.book.closed", .open(.words)),
                row("Settings", "gearshape", .open(.settings)),
                .separator(),
                row(state.isPaused ? "Resume" : "Pause for 1 hour", state.isPaused ? MenuIcon.resume : MenuIcon.pause, .pause),
                row("Quit Onceover", "power", .quit),
                .separator(), version,
            ]
    }
}

enum AppVersion {
    /// "Onceover 0.1.4". `swift run` has no Info.plist, so it has no number.
    static let text = "Onceover \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "(development)")"
}

/// The same pictures in the menu bar and in the notch.
enum MenuIcon {
    static let access = "lock.open", jump = "arrow.turn.down.right", practice = "repeat", write = "pencil.line", mask = "eye.slash", pause = "pause", resume = "play"
}

private final class ActionItem: NSMenuItem {
    private let run: () -> Void

    init(title: String, run: @escaping () -> Void) {
        self.run = run
        super.init(title: title, action: #selector(act), keyEquivalent: "")
        target = self
    }
    @available(*, unavailable) required init(coder: NSCoder) { fatalError() }

    @objc private func act() { run() }

    /// Shows the keys on the right. Keys without one character, such as F5, are not shown.
    func show(_ shortcut: Shortcut) {
        let name = Shortcut.name(of: shortcut.code)
        guard name == "Space" || name.count == 1 else { return }
        keyEquivalent = name == "Space" ? " " : name.lowercased()
        keyEquivalentModifierMask = [(shortcut.control, NSEvent.ModifierFlags.control), (shortcut.option, .option), (shortcut.shift, .shift), (shortcut.command, .command)]
            .reduce(into: []) { if $1.0 { $0.insert($1.1) } }
    }
}
