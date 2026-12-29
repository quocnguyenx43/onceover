import Foundation

/// The fast check: Harper for typos and common grammar, plus our own rules for learner mistakes.
public enum FastChecker {
    /// All mistakes, left to right, without overlaps. Vietnamese parts are left alone.
    public static func check(_ text: String, dictionary: Set<String> = []) -> [Mistake] {
        guard text.contains(where: \.isLetter) else { return [] }
        let dictionary = Set(dictionary.map { $0.lowercased() })
        let skipped = Vietnamese.parts(of: text) + protected.ranges(in: text)
        var result: [Mistake] = []
        // Our own rules come first, because they win when both find something.
        for mistake in LearnerRules.mistakes(in: text) + HarperRules.mistakes(in: text, dictionary: dictionary) {
            let mistake = mistake.withSameCapital
            if mistake.fix == mistake.wrong || dictionary.contains(mistake.wrong.lowercased()) { continue }
            if skipped.contains(where: mistake.range.overlaps) || result.contains(where: { $0.range.overlaps(mistake.range) }) { continue }
            result.append(mistake)
        }
        return result.sorted { $0.range.location < $1.range.location }
    }

    /// Text that is not normal words: code in backticks, links, paths, emails, @names, #tags, `userName`, `MAX_SIZE`, `v2` and API.
    private static let protected = NSRegularExpression(
        #"```[\s\S]*?(?:```|\z)|`[^`\n]*`|\S{0,99}(?:://|www\.|\w@\w)\S*|(?<![\w])[@#][\w.\-]+|[~.]?[\w\-]*[/\\][\w.\-/\\~]+|\w+(?:\.\p{L}\w*)+"#
            + #"|(?<!\S)--?\w[\w\-]*|\w*(?:\p{L}\d|\d\p{L}|_)\w*|\w*\p{Ll}\p{Lu}\w*|\b\p{Lu}{2,}(?:s|'s)?\b"#)
}

extension Mistake {
    /// "Teh" becomes "The", not "the".
    var withSameCapital: Mistake {
        guard wrong.startsWithCapital, !fix.startsWithCapital else { return self }
        return Mistake(range: range, wrong: wrong, fix: fix.capitalizedFirst, group: group, reason: reason)
    }
}
