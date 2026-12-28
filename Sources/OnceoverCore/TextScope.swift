import Foundation

public enum TextScope {
    /// The sentence that contains this UTF-16 position, without spaces at the ends.
    public static func sentence(at position: Int, in text: String) -> NSRange { NSRange(location: 0, length: 0) }
    /// True if the text is Vietnamese or has Vietnamese words in it.
    public static func isVietnamese(_ text: String) -> Bool { false }
    public static func wordCount(_ text: String) -> Int { 0 }
    /// The smallest edits between a sentence and its corrected version, as mistakes. Used for the AI model.
    public static func mistakes(from original: String, to corrected: String, offset: Int = 0) -> [Mistake] { [] }
}
