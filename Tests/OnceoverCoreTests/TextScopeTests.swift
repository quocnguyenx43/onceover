import Foundation
import Testing
@testable import OnceoverCore

@Suite struct TextScopeTests {
    private func sentences(_ text: String) -> [String] { TextScope.sentences(in: text).map { (text as NSString).substring(with: $0) } }

    @Test func splitsSentences() {
        #expect(sentences("One. Two! Three?") == ["One.", "Two!", "Three?"])
        #expect(sentences("Use a queue, e.g. Kafka. It is fast.") == ["Use a queue, e.g. Kafka.", "It is fast."])
        #expect(sentences("Version 3.5 is out. Update it.") == ["Version 3.5 is out.", "Update it."])
        #expect(sentences("Hi Anna,\nthe file is ready\n\nThanks") == ["Hi Anna,", "the file is ready", "Thanks"])
        #expect(sentences("We met Dr. Lan at 9 a.m. on Monday. She said \"Yes.\" Good.") == ["We met Dr. Lan at 9 a.m. on Monday.", "She said \"Yes.\"", "Good."])
        #expect(sentences("1. Open the app. 2. Click it.") == ["1. Open the app.", "2. Click it."])
        #expect(sentences("So do I. We agree... maybe") == ["So do I.", "We agree...", "maybe"])
    }

    @Test func findsTheSentenceAtThePosition() {
        let text = "😀 One. Two is here.  "
        #expect(TextScope.sentence(at: 0, in: text) == NSRange(location: 0, length: 7))
        #expect(TextScope.sentence(at: 7, in: text) == NSRange(location: 0, length: 7))
        #expect(TextScope.sentence(at: 8, in: text) == NSRange(location: 8, length: 12))
        #expect(TextScope.sentence(at: 22, in: text) == NSRange(location: 8, length: 12))
        #expect(TextScope.sentence(at: 3, in: "") == NSRange(location: 0, length: 0))
        #expect(TextScope.sentence(at: 0, in: "  Hi") == NSRange(location: 2, length: 2))
    }

    @Test(arguments: ["mai họp nhé", "mai hop nhe, send me the file", "ok anh, em lam xong roi", "Send it to me nhé", "Đẹp quá", "e\u{302}m gu\u{31B}\u{309}i r\u{1ED3}i"])
    func seesVietnamese(_ text: String) { #expect(TextScope.isVietnamese(text)) }

    @Test(arguments: ["Send me the file", "I met Nguyễn Văn An at the café yesterday", "Can you do it on Monday?", "The résumé is ready", "to do", "Anh will join the call", ""])
    func seesEnglish(_ text: String) { #expect(!TextScope.isVietnamese(text)) }

    @Test func countsWords() {
        #expect(TextScope.wordCount("I don't know, it's 3.5 😀 well-known.") == 5)
        #expect(TextScope.wordCount("mai họp nhé") == 3)
        #expect(TextScope.wordCount(" ... ") == 0)
    }
}

@Suite struct SentenceDiffTests {
    static let cases: [(String, String, [(String, String, MistakeGroup)])] = [
        ("I want discuss the plan.", "I want to discuss the plan.", [("want discuss", "want to discuss", .missingTo)]),
        ("I have car", "I have a car", [("have car", "have a car", .articles)]),
        ("I bought new laptop last week", "I bought a new laptop last week", [("bought new", "bought a new", .articles)]),
        ("He go to school every day", "He goes to school every day", [("go", "goes", .agreement)]),
        ("The results was good today", "The results were good today", [("was", "were", .agreement)]),
        ("Yesterday I go to the office", "Yesterday I went to the office", [("go", "went", .tense)]),
        ("I am working here since 2020", "I have been working here since 2020", [("am", "have been", .tense)]),
        ("I look forward to meet you", "I look forward to meeting you", [("meet", "meeting", .phrasal)]),
        ("We listen music every night", "We listen to music every night", [("listen music", "listen to music", .prepositions)]),
        ("She is good in math", "She is good at math", [("in", "at", .prepositions)]),
        ("We must discuss about the plan", "We must discuss the plan", [("discuss about", "discuss", .phrasal)]),
        ("I read many book this year", "I read many books this year", [("book", "books", .plurals)]),
        ("I did a mistake in the report", "I made a mistake in the report", [("did", "made", .collocation)]),
        ("Please chekc the report", "Please check the report", [("chekc", "check", .typo)]),
        ("We meet on monday morning", "We meet on Monday morning", [("monday", "Monday", .capital)]),
        ("I dont like the big noise", "I don't like the loud noise", [("dont", "don't", .typo), ("big", "loud", .wordChoice)]),
        ("I recieve informations about the job", "I receive information about the job", [("recieve", "receive", .typo), ("informations", "information", .plurals)]),
        ("I want discuss about it with the team", "I want to discuss it with the team", [("want discuss about", "want to discuss", .missingTo)]),
    ]

    @Test(arguments: cases) func findsTheSmallestEdits(_ wrong: String, _ right: String, _ expected: [(String, String, MistakeGroup)]) {
        let mistakes = TextScope.mistakes(from: wrong, to: right)
        #expect(mistakes.map(\.wrong) == expected.map(\.0))
        #expect(mistakes.map(\.fix) == expected.map(\.1))
        #expect(mistakes.map(\.group) == expected.map(\.2))
        #expect(fixed(wrong, mistakes) == right)
        for mistake in mistakes { #expect((1...60).contains(mistake.reason.count), "\(mistake.reason)") }
    }

    @Test func ignoresQuotesSpacesAndEndMarks() {
        #expect(TextScope.mistakes(from: "I don't know", to: "I don’t  know.").isEmpty)
        #expect(TextScope.mistakes(from: "sounds good, will do", to: "Sounds good, will do.").isEmpty)
        #expect(TextScope.mistakes(from: "He said \"yes\"", to: "He said “yes”.").isEmpty)
    }

    @Test func returnsNothingForANewSentence() {
        #expect(TextScope.mistakes(from: "I want ask you something about work", to: "Could we talk about a question I have at the office?").isEmpty)
        #expect(TextScope.mistakes(from: "", to: "Hello there my friend").isEmpty)
    }

    @Test func addsTheOffsetInUTF16() {
        #expect(TextScope.mistakes(from: "😀 I have car", to: "😀 I have a car", offset: 10).first?.range == NSRange(location: 15, length: 8))
    }
}
