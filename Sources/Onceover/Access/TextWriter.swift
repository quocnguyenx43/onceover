import AppKit
import OnceoverCore

/// Writes text as key presses, so that the app under it keeps its own undo and formatting.
enum TextWriter {
    /// Our own key events carry this number, so that the key tap ignores them.
    static let signature: Int64 = 0x4F4E_4345

    static func type(_ text: String) {
        // Line breaks and long text go through the clipboard: in a chat, a typed line break sends the message.
        if text.contains(where: \.isNewline) || text.utf16.count > 200 { return paste(text) }
        if text.isEmpty { return press(51) }
        let units = Array(text.utf16)
        for start in stride(from: 0, to: units.count, by: 16) {
            let part = Array(units[start..<min(start + 16, units.count)])
            for down in [true, false] {
                guard let event = CGEvent(keyboardEventSource: source, virtualKey: 0, keyDown: down) else { continue }
                event.flags = []
                event.keyboardSetUnicodeString(stringLength: part.count, unicodeString: part)
                send(event)
            }
        }
    }

    static func press(_ code: CGKeyCode, flags: CGEventFlags = [], times: Int = 1) {
        for _ in 0..<times {
            for down in [true, false] {
                guard let event = CGEvent(keyboardEventSource: source, virtualKey: code, keyDown: down) else { continue }
                event.flags = flags
                send(event)
            }
        }
    }

    /// Pastes, then puts the old clipboard back. Clipboard managers are asked not to keep it.
    static func paste(_ text: String) {
        let board = NSPasteboard.general
        let old = board.pasteboardItems?.map { item in item.types.compactMap { type in item.data(forType: type).map { (type, $0) } } } ?? []
        copy(text)
        press(9, flags: .maskCommand)
        let count = board.changeCount
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            guard board.changeCount == count else { return }
            board.prepareForNewContents(with: .currentHostOnly)
            board.writeObjects(old.map { types in let item = NSPasteboardItem(); types.forEach { item.setData($0.1, forType: $0.0) }; return item })
        }
    }

    static func copy(_ text: String) {
        let board = NSPasteboard.general
        board.prepareForNewContents(with: .currentHostOnly)   // not to the person's other devices
        board.setString(text, forType: .string)
        for name in ["org.nspasteboard.ConcealedType", "org.nspasteboard.TransientType"] { board.setString("", forType: .init(name)) }
    }

    private static let source = CGEventSource(stateID: .privateState)
    private static func send(_ event: CGEvent) {
        event.setIntegerValueField(.eventSourceUserData, value: signature)
        event.post(tap: .cgSessionEventTap)
    }
}

extension FocusedField {
    /// Replaces a range, and puts the cursor back. Returns false if the app refused, is not in front, or the text changed.
    func replace(_ range: NSRange, expecting old: String, with new: String, in expected: Snapshot) -> Bool {
        guard hasKeyboard, let now = read(), now.string(in: range) == old, now.text == expected.text else { return false }
        let caret = now.caret, shift = (new as NSString).length - range.length
        let tail = NSRange(location: NSMaxRange(range), length: caret - NSMaxRange(range))
        if select(range, in: now) {
            // The person can switch to another app at any moment.
            guard hasKeyboard else { return false }
            TextWriter.type(new)
        } else if tail.length >= 0, tail.length <= 80, now.selection.length == 0, let rest = now.string(in: tail), !rest.contains(where: \.isNewline), hasKeyboard {
            // The app does not let us select: delete back to the mistake and type the rest again.
            TextWriter.press(51, times: old.count + rest.count)
            TextWriter.type(new + rest)
            return waitUntil(now.text.replacing(range, with: new))
        } else {
            return false
        }
        guard waitUntil(now.text.replacing(range, with: new)) else { return false }
        if caret >= NSMaxRange(range), let after = read() { putCaret(at: caret + shift, in: after) }
        return true
    }

    /// Key presses take a moment to arrive in the other app.
    private func waitUntil(_ text: String) -> Bool {
        for _ in 0..<60 {
            if let now = read(), now.text.trimmedEnd == text.trimmedEnd { return true }
            usleep(10_000)
        }
        return false
    }
}

extension String {
    func replacing(_ range: NSRange, with text: String) -> String { (self as NSString).replacingCharacters(in: range, with: text) }
    var trimmedEnd: Substring { self[..<(lastIndex { !$0.isWhitespace }.map(index(after:)) ?? startIndex)] }
}
