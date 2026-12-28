import Foundation

public enum Band: Double, Codable, CaseIterable, Sendable, Comparable {
    case five = 5.5, six = 6.5, seven = 7.5
    public static func < (a: Band, b: Band) -> Bool { a.rawValue < b.rawValue }
}

/// The kind of mistake. The raw value is the name that people see.
public enum MistakeGroup: String, Codable, CaseIterable, Sendable {
    case typo = "Typo"
    case tense = "Verb tense"
    case agreement = "Verb agreement"
    case missingTo = "Missing \"to\""
    case capital = "Capital letters"
    case articles = "Articles"
    case prepositions = "Prepositions"
    case plurals = "Plurals"
    case phrasal = "Phrasal verbs"
    case collocation = "Collocations"
    case wordChoice = "Word choice"

    /// The lowest IELTS target that stops you for this group. A typo never stops you.
    public var band: Band? {
        switch self {
        case .typo: nil
        case .tense, .agreement, .missingTo, .capital: .five
        case .articles, .prepositions, .plurals: .six
        case .phrasal, .collocation, .wordChoice: .seven
        }
    }
}

public struct Mistake: Hashable, Sendable {
    /// UTF-16 range in the checked text.
    public var range: NSRange
    public let wrong: String
    public let fix: String
    public let group: MistakeGroup
    /// One short sentence, for example: "want" needs "to" before a verb
    public let reason: String

    public init(range: NSRange, wrong: String, fix: String, group: MistakeGroup, reason: String) {
        self.range = range; self.wrong = wrong; self.fix = fix; self.group = group; self.reason = reason
    }

    /// The same mistake has the same key, wherever it is in the text.
    public var key: String { "\(wrong)>\(fix)".lowercased() }
    public var isTypo: Bool { group == .typo }
}
