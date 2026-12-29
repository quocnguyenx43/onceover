import Foundation

/// One retype of the correct words. It only compares text: the app decides where the letters come from.
public struct Retype: Equatable, Sendable {
    public enum Step: Equatable, Sendable { case typing, wrongLetter, correct }
    public let target: String
    public let help: HelpLevel
    public private(set) var typed = ""
    /// False after one wrong letter. Backspace does not make it true again.
    public private(set) var isClean = true

    public init(target: String, help: HelpLevel) { self.target = target; self.help = help }

    /// In `.hint` and `.test` a different answer is not wrong yet: it returns `.typing`, and the app checks the sentence after a pause.
    public mutating func update(typed: String) -> Step {
        self.typed = typed
        let typed = Self.plain(typed), target = Self.plain(target)
        if typed == target { return .correct }
        if help != .copy || target.starts(with: typed) { return .typing }
        isClean = false
        return .wrongLetter
    }

    /// Letters that match from the start, divided by the length of the target.
    public var progress: Double {
        guard !target.isEmpty else { return 0 }
        let same = zip(Self.plain(typed), Self.plain(target)).prefix { $0 == $1 }.count
        return Double(same) / Double(target.count)
    }

    /// Apps can change a quote or a space while you type. That is not a wrong letter.
    private static func plain(_ text: String) -> [Character] {
        Array(text.withPlainQuotes.replacingOccurrences(of: "\u{A0}", with: " "))
    }
}
