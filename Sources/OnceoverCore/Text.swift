import Foundation

/// Small helpers for text that is counted in UTF-16 units, as macOS does.
extension NSString {
    var all: NSRange { NSRange(location: 0, length: length) }

    /// The word directly before or after a range, if only spaces are between them.
    func word(before range: NSRange) -> NSRange? {
        firstMatch(Self.wordBefore, in: NSRange(location: 0, length: range.location))
    }
    func word(after range: NSRange) -> NSRange? {
        firstMatch(Self.wordAfter, in: NSRange(location: range.upperBound, length: length - range.upperBound))
    }

    private func firstMatch(_ regex: NSRegularExpression, in range: NSRange) -> NSRange? {
        regex.firstMatch(in: self as String, options: .withTransparentBounds, range: range)?.range(at: 1)
    }
    private static let wordBefore = NSRegularExpression(#"(?<![\w'’])([\w'’]{1,40}) {1,3}\z"#)
    private static let wordAfter = NSRegularExpression(#"\G {1,3}([\w'’]+)"#)
}

extension NSRange {
    func overlaps(_ other: NSRange) -> Bool { location < other.upperBound && other.location < upperBound }
    func union(_ other: NSRange) -> NSRange { NSUnionRange(self, other) }
}

extension NSRegularExpression {
    /// For fixed patterns in the code: a wrong pattern is a bug, so it stops the app at once.
    convenience init(_ pattern: String, ignoreCase: Bool = false) {
        try! self.init(pattern: pattern, options: ignoreCase ? .caseInsensitive : [])
    }
    func ranges(in text: String) -> [NSRange] {
        matches(in: text, range: (text as NSString).all).map(\.range)
    }
}

extension String {
    var capitalizedFirst: String { prefix(1).uppercased() + dropFirst() }
    var startsWithCapital: Bool { first?.isUppercase == true }
    /// Curly and straight quotes are the same for us.
    var withPlainQuotes: String {
        replacingOccurrences(of: "[‘’]", with: "'", options: .regularExpression)
            .replacingOccurrences(of: "[“”]", with: "\"", options: .regularExpression)
    }
    /// The number of letters to add, remove, change or swap to get the other word.
    func distance(to other: String) -> Int {
        let a = Array(self), b = Array(other)
        var rows = [Array(0...b.count)]
        for i in 0..<a.count {
            var row = [i + 1]
            for j in 0..<b.count {
                var best = Swift.min(rows[i][j] + (a[i] == b[j] ? 0 : 1), rows[i][j + 1] + 1, row[j] + 1)
                if i > 0, j > 0, a[i] == b[j - 1], a[i - 1] == b[j] { best = Swift.min(best, rows[i - 1][j - 1] + 1) }
                row.append(best)
            }
            rows.append(row)
        }
        return rows[a.count][b.count]
    }
}
