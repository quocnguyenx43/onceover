import Foundation

/// A goal with steps. It counts good writing, never mistakes, so nobody wins by typing badly.
public struct Mission: Hashable, Sendable {
    public enum Kind: String, CaseIterable, Sendable { case words, rightFirstTime, days, leftBehind }

    public let kind: Kind
    public let count: Int
    public init(kind: Kind, count: Int) { self.kind = kind; self.count = count }

    /// The last step that is done, or 0.
    public var reached: Int { steps.last { $0 <= count } ?? 0 }
    /// Nil when every step is done.
    public var next: Int? { steps.first { $0 > count } }
    /// 0 to 1, on the way to the next step.
    public var progress: Double { next.map { Double(count) / Double($0) } ?? 1 }

    private var steps: [Int] {
        switch kind {
        case .words: [500, 1_000, 5_000, 10_000, 25_000, 50_000, 100_000, 250_000]
        case .rightFirstTime: [1, 10, 25, 50, 100, 250, 500]
        case .days: [3, 7, 14, 30, 60, 100, 200, 365]
        case .leftBehind: [1, 5, 10, 25, 50]
        }
    }

    /// The missions with a new step since `known`, which has the last step of each kind.
    public static func news(in missions: [Mission], known: [String: Int]) -> [Mission] {
        missions.filter { $0.reached > known[$0.kind.rawValue] ?? 0 }
    }
}
