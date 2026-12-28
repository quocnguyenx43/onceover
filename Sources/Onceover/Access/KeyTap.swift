import AppKit
import OnceoverCore
import os

/// Listens to key presses, and takes only the keys that the app needs at this moment.
/// It has its own thread: a slow main thread must never delay typing.
final class KeyTap: @unchecked Sendable {
    enum Key: Sendable { case tab, escape, undo, command(Command) }
    enum Event: Sendable {
        case taken(Key)
        case typed(characters: String, isReturn: Bool)
        case moved          // a click or a scroll: positions on screen can be different now
    }

    struct Armed: Sendable {
        var tab = false, escape = false, undo = false, blockPaste = false
        var commands: [Shortcut: Command] = [:]
    }

    let armed = OSAllocatedUnfairLock(initialState: Armed())
    private let handler: @Sendable (Event) -> Void
    private var tap: CFMachPort?

    init(handler: @escaping @Sendable (Event) -> Void) { self.handler = handler }

    /// Returns false without the Accessibility permission.
    func start() -> Bool {
        guard tap == nil else { return true }
        let mask = [CGEventType.keyDown, .leftMouseUp, .scrollWheel].reduce(CGEventMask(0)) { $0 | 1 << $1.rawValue }
        let me = Unmanaged.passUnretained(self).toOpaque()
        tap = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap, eventsOfInterest: mask, callback: { _, type, event, info in
            let tap = Unmanaged<KeyTap>.fromOpaque(info!).takeUnretainedValue()
            return tap.receive(type, event) ? nil : Unmanaged.passUnretained(event)
        }, userInfo: me)
        guard let tap else { return false }
        let source = CFMachPortCreateRunLoopSource(nil, tap, 0)
        let thread = Thread { CFRunLoopAddSource(CFRunLoopGetCurrent(), source, .commonModes); CFRunLoopRun() }
        thread.name = "Onceover keys"; thread.qualityOfService = .userInteractive
        thread.start()
        return true
    }

    /// True if the key is ours and must not reach the app.
    private func receive(_ type: CGEventType, _ event: CGEvent) -> Bool {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput { tap.map { CGEvent.tapEnable(tap: $0, enable: true) }; return false }
        guard event.getIntegerValueField(.eventSourceUserData) != TextWriter.signature else { return false }
        guard type == .keyDown else { handler(.moved); return false }
        let code = UInt16(event.getIntegerValueField(.keyboardEventKeycode)), flags = event.flags.intersection([.maskControl, .maskAlternate, .maskShift, .maskCommand])
        let armed = armed.withLock { $0 }
        let shortcut = Shortcut(code: code, control: flags.contains(.maskControl), option: flags.contains(.maskAlternate), shift: flags.contains(.maskShift), command: flags.contains(.maskCommand))
        if let command = armed.commands[shortcut] { handler(.taken(.command(command))); return true }
        if flags.isEmpty {
            if code == 48, armed.tab { handler(.taken(.tab)); return true }
            if code == 53, armed.escape { handler(.taken(.escape)); return true }
            if code == 51, armed.undo { handler(.taken(.undo)); return true }
        }
        if armed.blockPaste, code == 9, flags.contains(.maskCommand) { return true }
        var length = 0, units = [UniChar](repeating: 0, count: 8)
        event.keyboardGetUnicodeString(maxStringLength: 8, actualStringLength: &length, unicodeString: &units)
        handler(.typed(characters: String(utf16CodeUnits: units, count: length), isReturn: (code == 36 || code == 76) && !flags.contains(.maskShift)))
        return false
    }
}
