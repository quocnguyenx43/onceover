import AppKit
import Carbon.HIToolbox
import Observation
import OnceoverCore

/// Waits for new keys for one command, and refuses keys that cannot work.
@MainActor @Observable
final class ShortcutRecorder {
    /// True while a window waits for keys. The global shortcuts must stay silent then, or they take the keys away.
    private(set) static var isRecording = false { didSet { if isRecording != oldValue { recordingChanged() } } }
    static var recordingChanged: () -> Void = {}

    private(set) var command: Command?
    private(set) var message: String?
    @ObservationIgnored private var monitor: Any?
    @ObservationIgnored private var observer: NSObjectProtocol?

    func start(_ command: Command, state: AppState) {
        stop()
        self.command = command
        Self.isRecording = true
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            MainActor.assumeIsolated { self?.take(event, state: state) }
            return nil
        }
        observer = NotificationCenter.default.addObserver(forName: NSWindow.didResignKeyNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.stop() }
        }
    }

    func stop() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        if let observer { NotificationCenter.default.removeObserver(observer) }
        monitor = nil
        observer = nil
        command = nil
        message = nil
        Self.isRecording = false
    }

    private func take(_ event: NSEvent, state: AppState) {
        guard let command else { return }
        let flags = event.modifierFlags
        let shortcut = Shortcut(code: event.keyCode, control: flags.contains(.control), option: flags.contains(.option), shift: flags.contains(.shift), command: flags.contains(.command))
        if Int(shortcut.code) == kVK_Escape && !shortcut.control && !shortcut.option && !shortcut.command { return stop() }
        if let problem = Self.problem(with: shortcut, for: command, in: state.preferences.shortcuts) {
            message = problem
        } else {
            state.preferences.shortcuts[command] = shortcut
            stop()
        }
    }

    /// One sentence that says why these keys cannot be used, or nil.
    static func problem(with shortcut: Shortcut, for command: Command, in all: [Command: Shortcut]) -> String? {
        if !shortcut.control && !shortcut.option && !shortcut.command { return "Add Control, Option or Command." }
        if let other = all.first(where: { $0.key != command && $0.value == shortcut })?.key { return "\(shortcut.symbols) is already used for \"\(other.title)\"." }
        if isUsedByMacOS(shortcut) { return "macOS already uses \(shortcut.symbols)." }
        return nil
    }

    private static func isUsedByMacOS(_ shortcut: Shortcut) -> Bool {
        var list: Unmanaged<CFArray>?
        guard CopySymbolicHotKeys(&list) == noErr, let keys = list?.takeRetainedValue() as? [[String: Any]] else { return false }
        let modifiers = (shortcut.control ? controlKey : 0) | (shortcut.option ? optionKey : 0) | (shortcut.shift ? shiftKey : 0) | (shortcut.command ? cmdKey : 0)
        return keys.contains { key in
            guard key[kHISymbolicHotKeyEnabled] as? Bool == true, key[kHISymbolicHotKeyCode] as? Int == Int(shortcut.code), let used = key[kHISymbolicHotKeyModifiers] as? Int else { return false }
            // For arrows and F keys macOS adds a bit for the fn key.
            return used & (controlKey | optionKey | shiftKey | cmdKey) == modifiers
        }
    }
}
