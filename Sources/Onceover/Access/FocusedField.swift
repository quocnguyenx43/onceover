import AppKit
import ApplicationServices
import Carbon.HIToolbox

/// The text field that has the keyboard in another app.
struct FocusedField: @unchecked Sendable {
    let element: AXUIElement
    let pid: pid_t
    let bundleID: String

    enum Problem: Error { case noPermission, noTextField, password, blocked }

    /// Text around the cursor. Long documents are read in part.
    struct Snapshot: Equatable, Sendable {
        var text: String
        /// Where `text` starts in the field, in UTF-16 units.
        var start: Int
        /// The selection, relative to `text`.
        var selection: NSRange
        /// True for a long document: `text` is only the part around the cursor.
        var isPartial = false
        var caret: Int { selection.location + selection.length }
        func string(in range: NSRange) -> String? {
            let ns = text as NSString
            return range.location >= 0 && NSMaxRange(range) <= ns.length ? ns.substring(with: range) : nil
        }
    }

    static let window = 3000

    /// `allowed` gets the bundle identifier of the app in front, before anything is read from it.
    static func focused(allowed: (String) -> Bool) throws -> FocusedField {
        guard AXIsProcessTrusted() else { throw Problem.noPermission }
        guard !IsSecureEventInputEnabled() else { throw Problem.password }
        guard let app = NSWorkspace.shared.frontmostApplication, let id = app.bundleIdentifier else { throw Problem.noTextField }
        guard allowed(id) else { throw Problem.blocked }
        return try focused(in: app.processIdentifier, bundleID: id)
    }

    static func focused(in pid: pid_t, bundleID: String) throws -> FocusedField {
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 0.4)
        guard let element: AXUIElement = app.value(kAXFocusedUIElementAttribute) else { throw Problem.noTextField }
        AXUIElementSetMessagingTimeout(element, 0.4)
        // Look at the kind of field before its value: a password is never read.
        guard let role: String = element.value(kAXRoleAttribute), !role.isEmpty else { throw Problem.noTextField }
        guard element.isSurelyNotPassword else { throw Problem.password }
        let isText = [kAXTextFieldRole, kAXTextAreaRole, kAXComboBoxRole].contains(role) || element.isSettable(kAXSelectedTextRangeAttribute)
        guard isText, element.range(kAXSelectedTextRangeAttribute) != nil else { throw Problem.noTextField }
        return FocusedField(element: element, pid: pid, bundleID: bundleID)
    }

    /// The selected text of a page that is not a text field, such as an answer in an AI chat. The same rules apply.
    static func selectionOutsideField(allowed: (String) -> Bool) -> String? {
        guard AXIsProcessTrusted(), !IsSecureEventInputEnabled(), let app = NSWorkspace.shared.frontmostApplication, let id = app.bundleIdentifier, allowed(id) else { return nil }
        let target = AXUIElementCreateApplication(app.processIdentifier)
        AXUIElementSetMessagingTimeout(target, 0.4)
        guard let element: AXUIElement = target.value(kAXFocusedUIElementAttribute), element.isSurelyNotPassword else { return nil }
        return element.value(kAXSelectedTextAttribute)
    }

    func read() -> Snapshot? {
        guard !IsSecureEventInputEnabled(), element.isSurelyNotPassword else { return nil }
        guard let selection = element.range(kAXSelectedTextRangeAttribute) else { return nil }
        let count: Int = element.value(kAXNumberOfCharactersAttribute) ?? 0
        if count > Self.window {
            let start = max(0, selection.location - Self.window / 2), range = NSRange(location: start, length: min(count, start + Self.window) - start)
            if let text: String = element.value(kAXStringForRangeParameterizedAttribute, for: range), NSMaxRange(selection) <= NSMaxRange(range) {
                return Snapshot(text: text, start: start, selection: NSRange(location: selection.location - start, length: selection.length), isPartial: true)
            }
        }
        guard let text: String = element.value(kAXValueAttribute) else { return nil }
        guard let from = positionInText(selection.location, text), let to = positionInText(NSMaxRange(selection), text), from <= to else { return nil }
        return Snapshot(text: text, start: 0, selection: NSRange(location: from, length: to - from))
    }

    // MARK: Web editors
    // Chrome shows a line break between two paragraphs in the text, but does not count it in ranges.
    // So a position in the text and a position in the field can differ by the number of breaks before it.

    /// From the position that the app reports to the position in our text.
    private func positionInText(_ position: Int, _ text: String) -> Int? {
        let ns = text as NSString
        guard text.contains("\n") else { return position <= ns.length ? position : nil }
        for shift in 0...breaks(in: ns, before: ns.length) where position + shift <= ns.length {
            let place = position + shift
            if shift <= breaks(in: ns, before: place), agrees(ns, place, field: position) { return place }
        }
        return nil
    }

    /// From a range in our text to the range that the app understands.
    private func rangeInField(_ range: NSRange, in snapshot: Snapshot) -> NSRange? {
        let ns = snapshot.text as NSString
        guard snapshot.start == 0, snapshot.text.contains("\n") else { return NSRange(location: snapshot.start + range.location, length: range.length) }
        for shift in 0...breaks(in: ns, before: range.location) {
            let candidate = NSRange(location: range.location - shift, length: range.length)
            if agrees(ns, range.location, field: candidate.location), string(in: candidate) == ns.substring(with: range) { return candidate }
        }
        return nil
    }

    private func breaks(in text: NSString, before end: Int) -> Int {
        var count = 0, from = 0
        while from < end { let r = text.range(of: "\n", range: NSRange(location: from, length: end - from)); if r.length == 0 { break }; count += 1; from = NSMaxRange(r) }
        return count
    }

    /// True if the text around both positions is the same, on the same line.
    private func agrees(_ text: NSString, _ place: Int, field position: Int) -> Bool {
        let line = text.lineRange(for: NSRange(location: place, length: 0))
        let before = min(16, place - line.location), end = NSMaxRange(line) > place && text.character(at: NSMaxRange(line) - 1) == 10 ? NSMaxRange(line) - 1 : NSMaxRange(line), after = min(16, max(0, end - place))
        guard position >= before else { return false }
        return (before == 0 || string(in: NSRange(location: position - before, length: before)) == text.substring(with: NSRange(location: place - before, length: before)))
            && (after == 0 || string(in: NSRange(location: position, length: after)) == text.substring(with: NSRange(location: place, length: after)))
    }

    private func string(in range: NSRange) -> String? { element.value(kAXStringForRangeParameterizedAttribute, for: range) }

    /// The pieces of text inside a web editor, with their place in our text. Only they know where they are on screen.
    private func pieces(of text: String) -> [(element: AXUIElement, range: NSRange)] {
        var found: [(AXUIElement, NSRange)] = [], from = 0, budget = 600
        let ns = text as NSString
        func visit(_ node: AXUIElement, depth: Int) {
            budget -= 1
            guard budget > 0, depth < 14 else { return }
            if (node.value(kAXRoleAttribute) as String?) == kAXStaticTextRole {
                guard let value: String = node.value(kAXValueAttribute), !value.isEmpty else { return }
                let range = ns.range(of: value, range: NSRange(location: from, length: ns.length - from))
                if range.length > 0 { found.append((node, range)); from = NSMaxRange(range) }
            } else {
                (node.value(kAXChildrenAttribute) as [AXUIElement]? ?? []).forEach { visit($0, depth: depth + 1) }
            }
        }
        visit(element, depth: 0)
        return found
    }

    // MARK: Positions on screen

    /// Rectangles in AppKit screen coordinates for each range, one for each line of text.
    func rects(for ranges: [NSRange], in snapshot: Snapshot) -> [[CGRect]] {
        var cached: [(element: AXUIElement, range: NSRange)]?
        let frame = frame
        return ranges.map { range in
            guard let whole = snapshot.string(in: range), !whole.isEmpty else { return [] }
            var lines: [CGRect] = []
            (whole as NSString).enumerateSubstrings(in: NSRange(location: 0, length: range.length), options: .byWords) { _, word, _, _ in
                let word = NSRange(location: range.location + word.location, length: word.length)
                var rect = rangeInField(word, in: snapshot).flatMap { visible(element.rect(kAXBoundsForRangeParameterizedAttribute, for: $0), in: frame) }
                if rect == nil {
                    if cached == nil { cached = pieces(of: snapshot.text) }
                    if let piece = cached?.first(where: { $0.range.location <= word.location && NSMaxRange(word) <= NSMaxRange($0.range) }) {
                        rect = visible(piece.element.rect(kAXBoundsForRangeParameterizedAttribute, for: NSRange(location: word.location - piece.range.location, length: word.length)), in: frame)
                    }
                }
                guard let rect else { return }
                if let last = lines.last, abs(last.midY - rect.midY) < max(4, rect.height / 2) { lines[lines.count - 1] = last.union(rect) } else { lines.append(rect) }
            }
            return lines
        }
    }

    /// nil if the app gave nonsense, or if the word is scrolled out of the field.
    private func visible(_ rect: CGRect?, in frame: CGRect?) -> CGRect? {
        guard let rect, rect.width > 1, rect.height > 4, rect.height < 200 else { return nil }
        if let frame, !frame.insetBy(dx: -4, dy: -4).contains(CGPoint(x: rect.midX, y: rect.midY)) { return nil }
        return Screen.flip(rect)
    }

    /// The field on screen, with the origin at the top left, as the Accessibility API gives it.
    var frame: CGRect? {
        guard let origin: CGPoint = element.point(kAXPositionAttribute), let size: CGSize = element.size(kAXSizeAttribute), size.width > 0 else { return nil }
        return CGRect(origin: origin, size: size)
    }

    /// Selects text, and checks that the app selected exactly those words.
    func select(_ range: NSRange, in snapshot: Snapshot) -> Bool {
        guard let target = rangeInField(range, in: snapshot), element.setRange(kAXSelectedTextRangeAttribute, target) else { return false }
        for _ in 0..<15 {
            if element.range(kAXSelectedTextRangeAttribute) == target, range.length == 0 || selectedText == snapshot.string(in: range) { return true }
            usleep(8000)
        }
        return false
    }

    func putCaret(at position: Int, in snapshot: Snapshot) { _ = select(NSRange(location: position, length: 0), in: snapshot) }

    /// True if this field still has the keyboard, and its app is in front.
    var hasKeyboard: Bool {
        guard NSWorkspace.shared.frontmostApplication?.processIdentifier == pid, let now: AXUIElement = AXUIElementCreateApplication(pid).value(kAXFocusedUIElementAttribute) else { return false }
        return CFEqual(now, element)
    }

    var selectedText: String? { (element.value(kAXSelectedTextAttribute) as String?).flatMap { $0.isEmpty ? nil : $0 } }

    /// Chrome and Electron build their accessibility tree only after someone asks for it, each in its own way.
    static func wakeUp(_ app: NSRunningApplication) {
        guard let id = app.bundleIdentifier, let bundle = app.bundleURL else { return }
        let target = AXUIElementCreateApplication(app.processIdentifier)
        if browsers.contains(where: id.hasPrefix) {
            AXUIElementSetAttributeValue(target, "AXEnhancedUserInterface" as CFString, kCFBooleanTrue)
        } else if FileManager.default.fileExists(atPath: bundle.appendingPathComponent("Contents/Frameworks/Electron Framework.framework").path) {
            AXUIElementSetAttributeValue(target, "AXManualAccessibility" as CFString, kCFBooleanTrue)
        }
    }

    private static let browsers = ["com.google.Chrome", "org.chromium.", "com.microsoft.edgemac", "com.brave.Browser", "company.thebrowser.", "com.vivaldi.", "com.operasoftware."]
}

enum Screen {
    /// Accessibility counts from the top left of the first screen, AppKit from its bottom left.
    static func flip(_ rect: CGRect) -> CGRect {
        let height = NSScreen.screens.first?.frame.height ?? 0
        return CGRect(x: rect.minX, y: height - rect.maxY, width: rect.width, height: rect.height)
    }
}

extension AXUIElement {
    func value<T>(_ name: String) -> T? {
        var value: CFTypeRef?
        return AXUIElementCopyAttributeValue(self, name as CFString, &value) == .success ? value as? T : nil
    }

    func value<T>(_ name: String, for range: NSRange) -> T? { parameterized(name, range) as? T }

    /// If the app does not answer, the field counts as a password.
    var isSurelyNotPassword: Bool {
        var value: CFTypeRef?
        switch AXUIElementCopyAttributeValue(self, kAXSubroleAttribute as CFString, &value) {
        case .success: return value as? String != kAXSecureTextFieldSubrole
        case .noValue, .attributeUnsupported: return true
        default: return false
        }
    }

    func isSettable(_ name: String) -> Bool {
        var settable: DarwinBoolean = false
        return AXUIElementIsAttributeSettable(self, name as CFString, &settable) == .success && settable.boolValue
    }

    func range(_ name: String) -> NSRange? {
        var range = CFRange()
        return axValue(name).map { AXValueGetValue($0, .cfRange, &range) } == true && range.location >= 0 && range.length >= 0 ? NSRange(location: range.location, length: range.length) : nil
    }

    func point(_ name: String) -> CGPoint? { var p = CGPoint.zero; return axValue(name).map { AXValueGetValue($0, .cgPoint, &p) } == true ? p : nil }
    func size(_ name: String) -> CGSize? { var s = CGSize.zero; return axValue(name).map { AXValueGetValue($0, .cgSize, &s) } == true ? s : nil }

    func rect(_ name: String, for range: NSRange) -> CGRect? {
        guard let value = parameterized(name, range), CFGetTypeID(value) == AXValueGetTypeID() else { return nil }
        var rect = CGRect.zero
        return AXValueGetValue(value as! AXValue, .cgRect, &rect) ? rect : nil
    }

    func setRange(_ name: String, _ range: NSRange) -> Bool {
        var range = CFRange(location: range.location, length: range.length)
        guard let value = AXValueCreate(.cfRange, &range) else { return false }
        return AXUIElementSetAttributeValue(self, name as CFString, value) == .success
    }

    private func axValue(_ name: String) -> AXValue? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(self, name as CFString, &value) == .success, let value, CFGetTypeID(value) == AXValueGetTypeID() else { return nil }
        return (value as! AXValue)
    }

    private func parameterized(_ name: String, _ range: NSRange) -> CFTypeRef? {
        var range = CFRange(location: range.location, length: range.length), result: CFTypeRef?
        guard let parameter = AXValueCreate(.cfRange, &range) else { return nil }
        return AXUIElementCopyParameterizedAttributeValue(self, name as CFString, parameter, &result) == .success ? result : nil
    }
}
