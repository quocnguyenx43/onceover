import Foundation
import SQLite3

public enum Period: String, CaseIterable, Sendable { case week, month, all }

public struct CountedMistake: Hashable, Identifiable, Sendable {
    public var id: String { "\(wrong)>\(fix)" }
    public let wrong, fix: String
    public let group: MistakeGroup
    public let count: Int
    public let last: Date
    public init(wrong: String, fix: String, group: MistakeGroup, count: Int, last: Date) { self.wrong = wrong; self.fix = fix; self.group = group; self.count = count; self.last = last }
}

public struct RatePoint: Hashable, Sendable {
    public let start: Date
    public let words, mistakes: Int
    public var per100: Double { words == 0 ? 0 : Double(mistakes) / Double(words) * 100 }
    public init(start: Date, words: Int, mistakes: Int) { self.start = start; self.words = words; self.mistakes = mistakes }
}

public struct Summary: Sendable {
    public var words = 0, mistakes = 0
    /// The period before this one, or nil if there is no data.
    public var previousPer100: Double?
    public var typos: [CountedMistake] = [], grammar: [CountedMistake] = [], phrases: [CountedMistake] = []
    public var retyped = 0, rightFirstTime = 0
    /// Weeks for `.week` (8 of them), months for the others. Oldest first.
    public var line: [RatePoint] = []
    public var per100: Double { words == 0 ? 0 : Double(mistakes) / Double(words) * 100 }
    public init() {}
}

/// Counts mistakes in a small SQLite file on this Mac. Full sentences are stored only if the person asks for it.
public final class History: @unchecked Sendable {
    public init(url: URL? = nil) {}
    public func add(_ mistake: Mistake, app: String, sentence: String?, at date: Date = .now) {}
    public func addWords(_ count: Int, at date: Date = .now) {}
    public func addRetype(group: MistakeGroup, rightFirstTime: Bool, at date: Date = .now) {}
    /// How many of the last five retypes of this group were right the first time.
    public func recentRetypes(of group: MistakeGroup) -> (right: Int, total: Int) { (0, 0) }
    public func summary(_ period: Period, now: Date = .now) -> Summary { Summary() }
    public func deleteAll() {}
}
