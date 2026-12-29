import Testing
@testable import OnceoverCore

@Suite struct RetypeTests {
    @Test func copyFollowsEachLetter() {
        var retype = Retype(target: "want to", help: .copy)
        #expect(retype.update(typed: "wan") == .typing)
        #expect(retype.update(typed: "wanr") == .wrongLetter)
        #expect(retype.progress == 3.0 / 7)
        #expect(retype.update(typed: "want") == .typing)
        #expect(retype.update(typed: "want to") == .correct)
        #expect(retype.progress == 1)
        #expect(!retype.isClean)
    }

    @Test func otherAnswersAreNotWrongInHintAndTest() {
        for help in [HelpLevel.hint, .test] {
            var retype = Retype(target: "want to discuss", help: help)
            #expect(retype.update(typed: "would like") == .typing)
            #expect(retype.update(typed: "want to discuss") == .correct)
            #expect(retype.isClean)
        }
    }

    @Test func curlyQuotesAreFine() {
        var retype = Retype(target: "don't go", help: .copy)
        #expect(retype.update(typed: "don’t\u{A0}go") == .correct)
        #expect(retype.isClean)
    }
}
