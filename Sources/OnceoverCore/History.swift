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
    /// All work with the database happens here, one step at a time. Writes do not make the caller wait.
    private let queue = DispatchQueue(label: "onceover.history", qos: .utility)
    private var database: OpaquePointer?

    public init(url: URL? = nil) {
        let path = (url ?? Storage.folder.appendingPathComponent("history.sqlite")).path
        if !FileManager.default.fileExists(atPath: path) { FileManager.default.createFile(atPath: path, contents: nil) }
        // SQLite gives its temporary files the same permissions.
        try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: path)
        guard sqlite3_open(path, &database) == SQLITE_OK else {
            sqlite3_close(database)
            database = nil
            return
        }
        sqlite3_busy_timeout(database, 1000)
        run("PRAGMA secure_delete = ON")
        run("CREATE TABLE IF NOT EXISTS mistakes (at REAL NOT NULL, wrong TEXT NOT NULL, fix TEXT NOT NULL, kind TEXT NOT NULL, app TEXT NOT NULL, sentence TEXT)")
        run("CREATE INDEX IF NOT EXISTS mistakes_at ON mistakes (at)")
        run("CREATE TABLE IF NOT EXISTS words (hour REAL PRIMARY KEY, count INTEGER NOT NULL)")
        run("CREATE TABLE IF NOT EXISTS retypes (at REAL NOT NULL, kind TEXT NOT NULL, clean INTEGER NOT NULL)")
    }

    deinit { sqlite3_close(database) }

    /// Waits until everything is written. Call it before the app quits.
    public func finish() { queue.sync {} }

    public func add(_ mistake: Mistake, app: String, sentence: String?, at date: Date = .now) {
        queue.async { [self] in
            run("INSERT INTO mistakes VALUES (?, ?, ?, ?, ?, ?)", [date.timeIntervalSince1970, mistake.wrong, mistake.fix, mistake.group.rawValue, app, sentence])
        }
    }

    public func addWords(_ count: Int, at date: Date = .now) {
        guard count > 0 else { return }
        // One row for each hour keeps the file small.
        let hour = (date.timeIntervalSince1970 / 3600).rounded(.down) * 3600
        queue.async { [self] in
            run("INSERT INTO words VALUES (?, ?) ON CONFLICT (hour) DO UPDATE SET count = count + excluded.count", [hour, count])
        }
    }

    public func addRetype(group: MistakeGroup, rightFirstTime: Bool, at date: Date = .now) {
        queue.async { [self] in
            run("INSERT INTO retypes VALUES (?, ?, ?)", [date.timeIntervalSince1970, group.rawValue, rightFirstTime ? 1 : 0])
        }
    }

    /// How many of the last five retypes of this group were right the first time.
    public func recentRetypes(of group: MistakeGroup) -> (right: Int, total: Int) {
        queue.sync {
            let last = rows("SELECT clean FROM retypes WHERE kind = ? ORDER BY at DESC, rowid DESC LIMIT 5", [group.rawValue]) { sqlite3_column_int($0, 0) }
            return (last.filter { $0 == 1 }.count, last.count)
        }
    }

    /// A week or a month is the one in the calendar that contains `now`.
    public func summary(_ period: Period, now: Date = .now) -> Summary {
        queue.sync {
            let unit = period == .week ? Calendar.Component.weekOfYear : .month
            let calendar = Calendar.current
            guard let current = calendar.dateInterval(of: unit, for: now) else { return Summary() }
            func start(_ periodsAgo: Int) -> Date { calendar.date(byAdding: unit, value: -periodsAgo, to: current.start) ?? current.start }

            var periodsAgo = 7
            if period == .all {
                let first = rows("SELECT min(first) FROM (SELECT min(at) AS first FROM mistakes UNION ALL SELECT min(hour) FROM words)") { sqlite3_column_double($0, 0) }.first ?? 0
                periodsAgo = first > 0 ? max(0, calendar.dateComponents([unit], from: Date(timeIntervalSince1970: first), to: current.end).value(for: unit) ?? 0) : 0
            }
            var result = Summary()
            result.line = (0...periodsAgo).reversed().map { point(from: start($0), to: $0 == 0 ? current.end : start($0 - 1)) }

            let range = period == .all ? [0, Double.greatestFiniteMagnitude] : [current.start.timeIntervalSince1970, current.end.timeIntervalSince1970]
            result.words = sum("SELECT sum(count) FROM words WHERE hour >= ? AND hour < ?", range)
            result.mistakes = sum("SELECT count(*) FROM mistakes WHERE at >= ? AND at < ?", range)
            result.retyped = sum("SELECT count(*) FROM retypes WHERE at >= ? AND at < ?", range)
            result.rightFirstTime = sum("SELECT sum(clean) FROM retypes WHERE at >= ? AND at < ?", range)
            if period != .all, let previous = result.line.dropLast().last, previous.words > 0 { result.previousPer100 = previous.per100 }

            for counted in counted(range) {
                switch counted.group {
                case .typo: result.typos.append(counted)
                case .phrasal, .collocation: result.phrases.append(counted)
                default: result.grammar.append(counted)
                }
            }
            return result
        }
    }

    /// The goals over all time, always in the same order.
    public func missions(now: Date = .now) -> [Mission] {
        queue.sync {
            let hours = rows("SELECT hour FROM words") { sqlite3_column_double($0, 0) }
            let days = Set(hours.map { Calendar.current.startOfDay(for: Date(timeIntervalSince1970: $0)) }).count
            let leftBehind = sum("""
                SELECT count(*) FROM (SELECT max(at) AS last FROM mistakes GROUP BY lower(wrong), lower(fix) HAVING count(*) >= 3)
                WHERE last < ? AND (SELECT sum(count) FROM words WHERE hour > last) >= 500
                """, [now.timeIntervalSince1970 - 14 * 86_400])
            return [
                Mission(kind: .words, count: sum("SELECT sum(count) FROM words", [])),
                Mission(kind: .rightFirstTime, count: sum("SELECT sum(clean) FROM retypes", [])),
                Mission(kind: .days, count: days),
                Mission(kind: .leftBehind, count: leftBehind),
            ]
        }
    }

    /// Deletes everything. `secure_delete` writes zeros over the old rows, and VACUUM makes the file small again.
    public func deleteAll() {
        queue.sync {
            for table in ["mistakes", "words", "retypes"] { run("DELETE FROM \(table)") }
            run("VACUUM")
        }
    }

    // MARK: SQLite

    private func point(from start: Date, to end: Date) -> RatePoint {
        let range = [start.timeIntervalSince1970, end.timeIntervalSince1970]
        return RatePoint(start: start, words: sum("SELECT sum(count) FROM words WHERE hour >= ? AND hour < ?", range),
                         mistakes: sum("SELECT count(*) FROM mistakes WHERE at >= ? AND at < ?", range))
    }

    /// The most frequent first. "Teh" and "teh" are the same mistake, and max() picks the one in small letters.
    private func counted(_ range: [Double]) -> [CountedMistake] {
        rows("""
            SELECT max(wrong), max(fix), kind, count(*), max(at) FROM mistakes WHERE at >= ? AND at < ?
            GROUP BY lower(wrong), lower(fix), kind ORDER BY count(*) DESC, max(at) DESC
            """, range) { row in
            MistakeGroup(rawValue: text(row, 2)).map {
                CountedMistake(wrong: text(row, 0), fix: text(row, 1), group: $0, count: Int(sqlite3_column_int64(row, 3)), last: Date(timeIntervalSince1970: sqlite3_column_double(row, 4)))
            }
        }.compactMap { $0 }
    }

    private func sum(_ sql: String, _ values: [Any?]) -> Int { rows(sql, values) { Int(sqlite3_column_int64($0, 0)) }.first ?? 0 }

    private func text(_ row: OpaquePointer?, _ column: Int32) -> String { sqlite3_column_text(row, column).map { String(cString: $0) } ?? "" }

    private func run(_ sql: String, _ values: [Any?] = []) { _ = rows(sql, values) { _ in } }

    private func rows<T>(_ sql: String, _ values: [Any?] = [], read: (OpaquePointer?) -> T) -> [T] {
        var statement: OpaquePointer?
        guard database != nil, sqlite3_prepare_v2(database, sql, -1, &statement, nil) == SQLITE_OK else { return [] }
        defer { sqlite3_finalize(statement) }
        let copy = unsafeBitCast(-1, to: sqlite3_destructor_type.self) // SQLITE_TRANSIENT, which Swift cannot import
        for (index, value) in values.enumerated() {
            let position = Int32(index + 1)
            switch value {
            case let value as Double: sqlite3_bind_double(statement, position, value)
            case let value as Int: sqlite3_bind_int64(statement, position, Int64(value))
            case let value as String: sqlite3_bind_text(statement, position, value, -1, copy)
            default: sqlite3_bind_null(statement, position)
            }
        }
        var result: [T] = []
        while sqlite3_step(statement) == SQLITE_ROW { result.append(read(statement)) }
        return result
    }
}
