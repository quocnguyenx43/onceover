import Foundation
import OnceoverCore

/// One line in a list: a single typo or phrase, or all grammar mistakes of one group.
struct StatsRow: Identifiable {
    let id: String
    let title: String
    let items: [CountedMistake]
    var count: Int { items.reduce(0) { $0 + $1.count } }

    static func single(_ mistakes: [CountedMistake]) -> [StatsRow] {
        top(mistakes.map { StatsRow(id: $0.id, title: "\($0.wrong) → \($0.fix)", items: [$0]) })
    }

    static func byGroup(_ mistakes: [CountedMistake]) -> [StatsRow] {
        top(Dictionary(grouping: mistakes, by: \.group).map { group, items in
            StatsRow(id: group.rawValue, title: group.rawValue, items: items.sorted { $0.count > $1.count })
        })
    }

    private static func top(_ rows: [StatsRow]) -> [StatsRow] {
        Array(rows.sorted { ($1.count, $0.title) < ($0.count, $1.title) }.prefix(4))
    }
}
