import Foundation
import Testing
@testable import OnceoverCore

@Suite struct HistoryTests {
    private let file = FileManager.default.temporaryDirectory.appendingPathComponent("onceover-\(UUID().uuidString).sqlite")
    private let now = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 16, hour: 10))!
    private func days(_ count: Int) -> Date { Calendar.current.date(byAdding: .day, value: count, to: now)! }
    private func mistake(_ wrong: String, _ fix: String, _ group: MistakeGroup) -> Mistake {
        Mistake(range: NSRange(location: 0, length: wrong.utf16.count), wrong: wrong, fix: fix, group: group, reason: "")
    }

    @Test func countsThisWeekAndTheWeekBefore() {
        let history = History(url: file)
        history.addWords(150, at: now); history.addWords(50, at: now); history.addWords(100, at: days(-7)); history.addWords(400, at: days(-70))
        history.add(mistake("teh", "the", .typo), app: "a", sentence: nil, at: now)
        history.add(mistake("Teh", "The", .typo), app: "a", sentence: nil, at: days(-1))
        history.add(mistake("want discuss", "want to discuss", .missingTo), app: "a", sentence: nil, at: now)
        history.add(mistake("discuss about", "discuss", .phrasal), app: "a", sentence: nil, at: now)
        for _ in 0..<5 { history.add(mistake("wich", "which", .typo), app: "a", sentence: nil, at: days(-7)) }
        history.addRetype(group: .missingTo, rightFirstTime: true, at: now); history.addRetype(group: .missingTo, rightFirstTime: false, at: now)

        let week = history.summary(.week, now: now)
        #expect(week.words == 200 && week.mistakes == 4 && week.per100 == 2)
        #expect(week.previousPer100 == 5)
        #expect(week.typos.map(\.id) == ["teh>the"] && week.typos.first?.count == 2 && week.typos.first?.last == now)
        #expect(week.grammar.map(\.group) == [.missingTo] && week.phrases.map(\.group) == [.phrasal])
        #expect(week.retyped == 2 && week.rightFirstTime == 1)
        #expect(week.line.count == 8 && week.line.map(\.words).suffix(2) == [100, 200] && week.line.first?.words == 0)
        #expect(week.line.map(\.start) == week.line.map(\.start).sorted())

        let all = history.summary(.all, now: now)
        #expect(all.words == 700 && all.mistakes == 9 && all.previousPer100 == nil)
        #expect(all.line.map(\.words) == [400, 0, 300]) // October, November, December
        #expect(all.typos.map(\.wrong) == ["wich", "teh"])
    }

    @Test func monthStartsOnTheFirstDay() {
        let history = History(url: file)
        let start = Calendar.current.dateInterval(of: .month, for: now)!.start
        history.addWords(10, at: start); history.addWords(20, at: start.addingTimeInterval(-1))
        #expect(history.summary(.month, now: now).words == 10)
        #expect(history.summary(.month, now: now).previousPer100 == 0)
        #expect(history.summary(.month, now: now).line.last?.start == start)
    }

    @Test func emptyHistoryHasNoNumbers() {
        let summary = History(url: file).summary(.all, now: now)
        #expect(summary.words == 0 && summary.per100 == 0 && summary.previousPer100 == nil && summary.line.count == 1)
    }

    @Test func looksAtTheLastFiveRetypes() {
        let history = History(url: file)
        for right in [false, false, true, true, true, true] { history.addRetype(group: .tense, rightFirstTime: right, at: now) }
        #expect(history.recentRetypes(of: .tense) == (4, 5))
        #expect(history.recentRetypes(of: .articles) == (0, 0))
    }

    @Test func missionsCountGoodWriting() {
        let history = History(url: file)
        func count(_ kind: Mission.Kind) -> Int { history.missions(now: now).first { $0.kind == kind }!.count }
        #expect(history.missions(now: now).allSatisfy { $0.count == 0 && $0.reached == 0 && $0.progress == 0 })
        for _ in 0..<3 { history.add(mistake("teh", "the", .typo), app: "a", sentence: nil, at: days(-20)); history.add(mistake("wich", "which", .typo), app: "a", sentence: nil, at: days(-20)) }
        for _ in 0..<2 { history.add(mistake("a hour", "an hour", .articles), app: "a", sentence: nil, at: days(-20)) }
        history.addWords(300, at: days(-19)); history.addWords(100, at: days(-19).addingTimeInterval(3600))
        #expect(count(.leftBehind) == 0) // not enough writing to know
        history.addWords(200, at: days(-1))
        #expect(count(.words) == 600 && count(.days) == 2 && count(.leftBehind) == 2)
        history.add(mistake("Teh", "The", .typo), app: "a", sentence: nil, at: now)
        #expect(count(.leftBehind) == 1)
        history.addRetype(group: .tense, rightFirstTime: true, at: now); history.addRetype(group: .tense, rightFirstTime: false, at: now)
        #expect(count(.rightFirstTime) == 1)
    }

    @Test func missionStepsAreNewsOnce() {
        let words = Mission(kind: .words, count: 1_200), days = Mission(kind: .days, count: 2)
        #expect(words.reached == 1_000 && words.next == 5_000 && words.progress == 0.24)
        #expect(Mission.news(in: [words, days], known: ["words": 500]) == [words])
        #expect(Mission.news(in: [words, days], known: ["words": 1_000]).isEmpty)
        let last = Mission(kind: .days, count: 400)
        #expect(last.next == nil && last.reached == 365 && last.progress == 1)
    }

    @Test func keepsDataAfterReopen() {
        let history = History(url: file)
        history.addWords(12, at: now)
        history.finish()
        #expect(History(url: file).summary(.week, now: now).words == 12)
    }

    @Test func onlyThisUserCanReadTheFile() throws {
        let history = History(url: file); history.addWords(1, at: now); _ = history.summary(.week)
        #expect(try FileManager.default.attributesOfItem(atPath: file.path)[.posixPermissions] as? Int == 0o600)
    }

    @Test func deleteAllRemovesTheTextFromTheFile() throws {
        let history = History(url: file)
        for i in 0..<300 { history.add(mistake("wrong\(i)", "right", .typo), app: "a", sentence: "a very private sentence", at: now) }
        #expect(history.summary(.week, now: now).mistakes == 300)
        let secret = Data("very private".utf8)
        #expect(try Data(contentsOf: file).range(of: secret) != nil)
        history.deleteAll()
        #expect(history.summary(.all, now: now).mistakes == 0)
        #expect(try Data(contentsOf: file).range(of: secret) == nil)
        #expect(!FileManager.default.fileExists(atPath: file.path + "-journal"))
    }
}
