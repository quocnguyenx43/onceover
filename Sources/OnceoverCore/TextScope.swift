import Foundation

public enum TextScope {
    /// The sentence that contains this UTF-16 position, without spaces at the ends.
    /// A position in the space after a sentence belongs to that sentence.
    public static func sentence(at position: Int, in text: String) -> NSRange {
        let all = sentences(in: text)
        return all.last { $0.location <= position } ?? all.first ?? NSRange(location: 0, length: 0)
    }

    /// True if the text is Vietnamese or has Vietnamese words in it.
    public static func isVietnamese(_ text: String) -> Bool { !Vietnamese.parts(of: text).isEmpty }

    public static func wordCount(_ text: String) -> Int { word.numberOfMatches(in: text, range: (text as NSString).all) }

    /// The smallest edits between a sentence and its corrected version, as mistakes. Used for the AI model.
    public static func mistakes(from original: String, to corrected: String, offset: Int = 0) -> [Mistake] {
        SentenceDiff(original, corrected).mistakes(offset: offset)
    }

    private static let word = NSRegularExpression(#"\p{L}[\p{L}\p{M}\p{N}]*(?:['’\-][\p{L}\p{N}][\p{L}\p{M}\p{N}]*)*"#)

    static func sentences(in text: String) -> [NSRange] {
        let string = text as NSString
        var result: [NSRange] = []
        var start = 0
        func close(at end: Int) {
            let part = string.substring(with: NSRange(location: start, length: end - start)) as NSString
            let first = part.rangeOfCharacter(from: .whitespacesAndNewlines.inverted)
            if first.location != NSNotFound {
                let last = part.rangeOfCharacter(from: .whitespacesAndNewlines.inverted, options: .backwards)
                result.append(NSRange(location: start + first.location, length: last.upperBound - first.location))
            }
            start = end
        }
        for end in sentenceEnd.ranges(in: text) where !isAbbreviation(string, end) { close(at: end.upperBound) }
        close(at: string.length)
        return result
    }

    /// A new line, or end marks with a space after them. "3.5" has no space, so it does not match.
    private static let sentenceEnd = NSRegularExpression(#"[\n\r\u2028\u2029]+|[.!?…]+["'”’)\]]*(?=\s|\z)"#)
    private static let neverEnds = NSRegularExpression(#"(?:^|[\s(])(?:e\.g|i\.e|eg|ie|vs|mr|mrs|ms|dr|prof|fig|approx|cf|[a-z])\z"#, ignoreCase: true)
    private static let sometimesEnds = NSRegularExpression(#"(?:^|[\s(\d])(?:etc|a\.m|p\.m|am|pm|inc|ltd|no|st|jr|sr|u\.s|ph\.d)\z"#, ignoreCase: true)
    private static let listNumber = NSRegularExpression(#"(?:^|\n|[.!?] )\s*\d{1,3}\z"#)

    private static func isAbbreviation(_ text: NSString, _ end: NSRange) -> Bool {
        guard text.substring(with: end) == ".", end.upperBound < text.length else { return false }
        let from = max(0, end.location - 12)
        let before = text.substring(with: NSRange(location: from, length: end.location - from))
        func matches(_ regex: NSRegularExpression) -> Bool { regex.firstMatch(in: before, range: (before as NSString).all) != nil }
        if matches(listNumber) { return true }
        if matches(neverEnds) { return !before.hasSuffix(" I") }
        let next = text.substring(from: end.upperBound).first { !$0.isWhitespace }
        return matches(sometimesEnds) && next?.isUppercase != true
    }
}
