import Testing
@testable import OnceoverCore

// All values are invented.
@Suite struct PrivateDataTests {
    static let sure: [(String, PrivateKind, String)] = [
        ("Write to linh.tran@example.com today", .email, "linh.tran@example.com"),
        ("Call 0912 345 678.", .phone, "0912 345 678"),
        ("Call 0912345678 now", .phone, "0912345678"),
        ("Call +84 912 345 678", .phone, "+84 912 345 678"),
        ("Office: 028 3822 1234", .phone, "028 3822 1234"),
        ("US: +1 (415) 555-0132", .phone, "+1 (415) 555-0132"),
        ("UK: +44 20 7946 0958", .phone, "+44 20 7946 0958"),
        ("CCCD 001099012345", .citizenID, "001099012345"),
        ("Card 4111 1111 1111 1111 ok", .card, "4111 1111 1111 1111"),
        ("Card 5555-5555-5555-4444", .card, "5555-5555-5555-4444"),
        ("key sk-proj-abc123DEF456ghi789", .key, "sk-proj-abc123DEF456ghi789"),
        ("ghp_abcdefghijklmnopqrstuvwxyz0123456789", .key, "ghp_abcdefghijklmnopqrstuvwxyz0123456789"),
        ("id AKIAABCDEFGHIJKLMNOP", .key, "AKIAABCDEFGHIJKLMNOP"),
        ("AIzaSyA1234567890abcdefghijklmnopqrstuv", .key, "AIzaSyA1234567890abcdefghijklmnopqrstuv"),
        ("xoxb-123456789012-abcdefGHIJ", .key, "xoxb-123456789012-abcdefGHIJ"),
    ]

    @Test(arguments: sure) func findsFixedPatterns(_ text: String, _ kind: PrivateKind, _ value: String) {
        let items = PrivateData.find(in: text)
        #expect(items.map(\.value) == [value])
        #expect(items.map(\.kind) == [kind])
        #expect(items.first?.isSure == true)
    }

    @Test(arguments: [
        ("Call Nguyễn Minh Anh at noon", "Nguyễn Minh Anh"), ("Tran Van Binh will come", "Tran Van Binh"), ("Hỏi chị Hương nhé", "Hương"),
        ("Dear Ms. Linh,", "Linh"), ("Thư Lê gave a talk", "Thư Lê"),
    ]) func guessesNames(_ text: String, _ name: String) {
        #expect(PrivateData.find(in: text).map(\.value) == [name])
        #expect(PrivateData.find(in: text).first?.isSure == false)
    }

    @Test(arguments: [
        "We meet in Hà Nội or Hồ Chí Minh", "Order 4111 1111 1111 1112 failed", "It cost 1 200 000 in 2026", "To Do: call the Bank", "Version 10.15.7 on 2026-12-29",
        "Le Monde is a paper", "The risk-taking team has 3 tasks", "Việt Nam won",
    ]) func leavesOtherTextAlone(_ text: String) { #expect(PrivateData.find(in: text).map(\.value) == []) }

    @Test func hidesAndRestores() {
        let text = "Call Nguyễn Minh Anh at 0912 345 678, or an@example.com. Nguyễn Minh Anh is busy, 0987654321 too."
        let items = Set(PrivateData.find(in: text))
        let hidden = PrivateData.hide(items, in: text)
        #expect(hidden == "Call [NAME_1] at [PHONE_1], or [EMAIL_1]. [NAME_1] is busy, [PHONE_2] too.")
        #expect(PrivateData.restore(hidden, from: items) == text)
        #expect(PrivateData.restore("I will call [NAME_1] today", from: items) == "I will call Nguyễn Minh Anh today")
    }

    @Test func hidesOnlyTheChosenItems() {
        let text = "Linh: 0912345678, linh@example.com"
        let phone = PrivateData.find(in: text).filter { $0.kind == .phone }
        #expect(PrivateData.hide(Set(phone), in: text) == "Linh: [PHONE_1], linh@example.com")
        #expect(PrivateData.hide([], in: text) == text)
        let short = PrivateItem(kind: .name, value: "An", tag: "[NAME_1]")
        #expect(PrivateData.hide([short], in: "An and Anna") == "[NAME_1] and Anna")
    }

    @Test func twoTextsNeverShareATag() {
        let first = "Call Nguyễn Minh Anh", second = "Call Trần Thu Hà and Nguyễn Minh Anh"
        let one = Set(PrivateData.find(in: first)), two = Set(PrivateData.find(in: second, known: one))
        #expect(PrivateData.hide(two, in: second) == "Call [NAME_2] and [NAME_1]")
        let all = one.union(two)
        #expect(PrivateData.restore("[NAME_1]", from: all) == "Nguyễn Minh Anh")
        #expect(PrivateData.restore("[NAME_2]", from: all) == "Trần Thu Hà")
        #expect(PrivateData.find(in: first, after: [.name: 7]).map(\.tag) == ["[NAME_8]"])
    }

    @Test(arguments: ["Card 4111 1111 1111 1111 123 ok", "Card 4111 1111 1111 1111 12/28", "Card 4111-1111-1111-1111 123 12", "Ref 77 4111 1111 1111 1111", "Card 4111111111111111 123", "Ref 1234 4111 1111 1111 1111", "4111 1111 1111 1111 18@example.com", "12 2028 4111 1111 1111 1111 123", "1 2 3 4 5 6 7 8 9 4111-1111-1111-1111 12 28 999"])
    func findsACardNextToOtherDigits(_ text: String) {
        let hidden = PrivateData.hide(Set(PrivateData.find(in: text)), in: text)
        #expect(hidden.contains("[CARD_1]"))
        #expect(!hidden.contains("1111"))
    }

    @Test func hidesBothWaysToStoreAnAccent() {
        let name = "Nguyễn Minh Ánh", text = "\(name.precomposedStringWithCanonicalMapping) and \(name.decomposedStringWithCanonicalMapping)"
        #expect(PrivateData.hide(Set(PrivateData.find(in: text)), in: text) == "[NAME_1] and [NAME_1]")
    }

    @Test(arguments: ["mail:an@example.com", "<b>0912345678</b>", "key=sk-proj-abc123DEF456ghi789;", "tel_0912345678", "(0912 345 678)", "xan@example.com,an@example.com", "Hỏi chị Hương_nhé"])
    func hidesEverythingItFound(_ text: String) {
        let hidden = PrivateData.hide(Set(PrivateData.find(in: text)), in: text)
        #expect(PrivateData.find(in: hidden).isEmpty)
        for item in PrivateData.find(in: text) { #expect(!hidden.contains(item.value)) }
    }

    @Test func aTagWithTwoValuesStays() {
        let items: Set = [PrivateItem(kind: .name, value: "Linh", tag: "[NAME_1]"), PrivateItem(kind: .name, value: "Hoa", tag: "[NAME_1]")]
        #expect(PrivateData.restore("Dear [NAME_1]", from: items) == "Dear [NAME_1]")
    }

    @Test func neverReusesATagInTheText() {
        #expect(PrivateData.find(in: "[PHONE_1] or 0912345678").map(\.tag) == ["[PHONE_2]"])
    }
}
