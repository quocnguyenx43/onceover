import Foundation

public enum StopMoment: String, Codable, CaseIterable, Sendable { case now, sentenceEnd, jump }
public enum HelpLevel: String, Codable, CaseIterable, Sendable { case copy, hint, test }
public enum AppRule: String, Codable, CaseIterable, Sendable { case on, practiceOff, off }
public enum MotionLevel: String, Codable, CaseIterable, Sendable { case system, full, less }
public enum Command: String, Codable, CaseIterable, Sendable { case jump, practice, write, vocab, mask }

/// Keys for one command. `code` is the virtual key code of macOS.
public struct Shortcut: Codable, Hashable, Sendable {
    public var code: UInt16
    public var control, option, shift, command: Bool
    public init(code: UInt16, control: Bool = false, option: Bool = false, shift: Bool = false, command: Bool = false) {
        self.code = code; self.control = control; self.option = option; self.shift = shift; self.command = command
    }
}

public struct Preferences: Codable, Equatable, Sendable {
    public var checking = true
    public var typos = true
    public var grammar = true
    public var practice = true
    public var stopMoment = StopMoment.sentenceEnd
    public var help = HelpLevel.copy
    /// nil means "No target": every grammar mistake stops you.
    public var target: Band? = .six
    /// Rules by bundle identifier. An app that is not here uses `defaultRule(for:)`.
    public var apps: [String: AppRule] = [:]
    public var motion = MotionLevel.system
    public var keepHistory = true
    public var saveSentences = false
    public var openAtLogin = true
    public var didOnboard = false
    public var shortcuts: [Command: Shortcut] = Preferences.defaultShortcuts

    public init() {}

    public static let defaultShortcuts: [Command: Shortcut] = [
        .jump: Shortcut(code: 38, control: true, option: true),      // J
        .practice: Shortcut(code: 35, control: true, option: true),  // P
        .write: Shortcut(code: 49, control: true, option: true),     // Space
        .vocab: Shortcut(code: 9, control: true, option: true),      // V
        .mask: Shortcut(code: 46, control: true, option: true),      // M
    ]

    /// Terminals and code editors are off until the person turns them on.
    public static let offByDefault: Set<String> = [
        "com.apple.Terminal", "com.googlecode.iterm2", "dev.warp.Warp-Stable", "com.mitchellh.ghostty", "net.kovidgoyal.kitty", "org.alacritty",
        "com.microsoft.VSCode", "com.todesktop.230313mzl4w4u92", "dev.zed.Zed", "com.sublimetext.4", "com.apple.dt.Xcode", "com.stablyai.orca",
    ]

    public func rule(for bundleID: String) -> AppRule {
        apps[bundleID] ?? (Self.offByDefault.contains(bundleID) || bundleID.hasPrefix("com.jetbrains.") ? .off : .on)
    }

    /// True if practice mode stops the person for this mistake.
    public func stops(for mistake: Mistake, in bundleID: String) -> Bool {
        guard practice, rule(for: bundleID) == .on, let band = mistake.group.band else { return false }
        return target.map { band <= $0 } ?? true
    }
}

extension Preferences {
    /// A file from an older version has no value for a new setting. It then gets the default, and the rest is kept.
    public init(from decoder: Decoder) throws {
        let box = try decoder.container(keyedBy: CodingKeys.self)
        func read<T: Decodable>(_ key: CodingKeys, _ value: inout T) { if let saved = try? box.decode(T.self, forKey: key) { value = saved } }
        self.init()
        read(.checking, &checking); read(.typos, &typos); read(.grammar, &grammar)
        read(.practice, &practice); read(.stopMoment, &stopMoment); read(.help, &help)
        // No target is saved as a missing value.
        target = try? box.decodeIfPresent(Band.self, forKey: .target)
        read(.apps, &apps); read(.motion, &motion); read(.keepHistory, &keepHistory); read(.saveSentences, &saveSentences)
        read(.openAtLogin, &openAtLogin); read(.didOnboard, &didOnboard)
        read(.shortcuts, &shortcuts)
        shortcuts.merge(Self.defaultShortcuts) { saved, _ in saved }
    }
}
