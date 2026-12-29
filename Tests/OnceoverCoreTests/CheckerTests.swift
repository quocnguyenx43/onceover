import Foundation
import Testing
@testable import OnceoverCore

@Suite struct CheckerTests {
    @Test(arguments: correctSentences) func leavesCorrectTextAlone(_ sentence: String) {
        #expect(FastChecker.check(sentence).map { "\($0.wrong) > \($0.fix)" } == [])
    }

    @Test(arguments: wrongSentences) func fixes(_ wrong: String, _ right: String, _ groups: [MistakeGroup]) {
        let mistakes = FastChecker.check(wrong)
        #expect(fixed(wrong, mistakes) == right)
        #expect(mistakes.map(\.group) == groups)
        for mistake in mistakes { #expect((1...60).contains(mistake.reason.count), "\(mistake.reason)") }
    }

    @Test func marksOnlyTheWrongWords() throws {
        let mistake = try #require(FastChecker.check("I want discuss the plan.").first)
        #expect(mistake == Mistake(range: NSRange(location: 2, length: 12), wrong: "want discuss", fix: "want to discuss", group: .missingTo, reason: "\"want\" needs \"to\" before a verb"))
    }

    @Test func countsUTF16AfterEmoji() {
        for text in ["👩‍👩‍👧 😀 teh file", "Đẹp quá! 😀 I recieve it", "😀 I need a hour"] {
            for mistake in FastChecker.check(text) { #expect((text as NSString).substring(with: mistake.range) == mistake.wrong) }
            #expect(FastChecker.check(text).count == 1)
        }
    }

    @Test func dictionaryWordsAreNotMistakes() {
        #expect(FastChecker.check("Open the grafanna board").count == 1)
        #expect(FastChecker.check("Open the grafanna board", dictionary: ["Grafanna"]).isEmpty)
        #expect(FastChecker.check("teh", dictionary: ["teh"]).isEmpty)
    }

    @Test func checksTheEnglishPartNextToVietnamese() {
        #expect(FastChecker.check("mai họp nhé, please send me teh file").map(\.fix) == ["the"])
        #expect(FastChecker.check("mai hop nhe, please send me teh file").map(\.fix) == ["the"])
    }

    @Test func ordersAndNeverOverlaps() {
        let mistakes = FastChecker.check("She don't like teh informations, i want discuss about it with a engineer.")
        #expect(zip(mistakes, mistakes.dropFirst()).allSatisfy { $0.range.upperBound <= $1.range.location })
        #expect(mistakes.count >= 5)
    }

    @Test func survivesStrangeText() {
        for text in ["", " ", "\n\n", "😀", "\0teh\0", "e\u{301}\u{301}", "`", "@", "....", String(repeating: "a", count: 5000), "I recieve\u{FFFC} it"] {
            for mistake in FastChecker.check(text) { #expect((text as NSString).substring(with: mistake.range) == mistake.wrong) }
        }
    }

    @Test func manyThreadsGetTheSameResult() async {
        await withTaskGroup(of: Int.self) { group in
            for _ in 0..<20 { group.addTask { FastChecker.check("I recieve teh file, he go home").count } }
            for await count in group { #expect(count == 3) }
        }
    }
}

func fixed(_ text: String, _ mistakes: [Mistake]) -> String {
    let result = NSMutableString(string: text)
    for mistake in mistakes.reversed() { result.replaceCharacters(in: mistake.range, with: mistake.fix) }
    return result as String
}
