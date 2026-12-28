import Foundation

public struct VocabWord: Codable, Hashable, Identifiable, Sendable {
    public var id: String { word.lowercased() }
    public var word: String
    public var meaning = ""
    public var example = ""
    /// Phrases that this word can replace: "a lot of" for "a considerable amount of".
    public var replaces: [String] = []
    public var uses = 0
    public var lastOffered: Date?
    public var isLearned: Bool { uses >= 3 }
    public init(word: String, meaning: String = "", example: String = "", replaces: [String] = []) {
        self.word = word; self.meaning = meaning; self.example = example; self.replaces = replaces
    }
}

public struct WordLists: Codable, Equatable, Sendable {
    /// Words that are never underlined, in lower case.
    public var dictionary: Set<String> = []
    public var vocab: [VocabWord] = []
    public init() {}

    public mutating func addToDictionary(_ text: String) {
        for line in text.split(whereSeparator: \.isNewline) {
            let word = line.trimmingCharacters(in: .whitespaces).lowercased()
            if !word.isEmpty { dictionary.insert(word) }
        }
    }
}
