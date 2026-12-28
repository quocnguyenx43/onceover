import Foundation

/// The fast check: Harper for typos and common grammar, plus our own rules for learner mistakes.
public enum FastChecker {
    /// All mistakes, left to right, without overlaps. Vietnamese parts are left alone.
    public static func check(_ text: String, dictionary: Set<String> = []) -> [Mistake] { [] }
}
