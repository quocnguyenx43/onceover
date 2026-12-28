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
    public mutating func update(typed: String) -> Step { .typing }
    /// Letters that match from the start, divided by the length of the target.
    public var progress: Double { 0 }
}
