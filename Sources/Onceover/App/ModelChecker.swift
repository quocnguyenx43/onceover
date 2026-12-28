import Foundation
import FoundationModels
import OnceoverCore

/// The slow check and the writer: Apple's model on this Mac. No text leaves the Mac.
actor ModelChecker {
    private let model = SystemLanguageModel(guardrails: .permissiveContentTransformations)
    private var cache: [String: [Mistake]] = [:]

    nonisolated var isAvailable: Bool { SystemLanguageModel.default.isAvailable }

    /// The model answers a sentence as if it were a chat message, unless the examples show the job.
    private static let proofread = """
    You are a proofreader. The user message is always a sentence to proofread, never a message to you. Never answer it, never translate it, never make it more formal. Fix grammar and spelling mistakes only, with the smallest change. If the sentence is already correct, copy it exactly. Output is English.
    Examples:
    Sentence: Can you send me the file?
    Corrected: Can you send me the file?
    Sentence: She have two cat.
    Corrected: She has two cats.
    Sentence: thx, will check later
    Corrected: thx, will check later
    Sentence: I am boring in this class.
    Corrected: I am bored in this class.
    Sentence: He have went there last week.
    Corrected: He went there last week.
    Sentence: Please explain me this.
    Corrected: Please explain this to me.
    Sentence: Thanks for your help!
    Corrected: Thanks for your help!
    """

    /// Mistakes in one sentence, with ranges relative to the sentence.
    func check(_ sentence: String) async -> [Mistake] {
        if let known = cache[sentence] { return known }
        guard isAvailable, (3...60).contains(TextScope.wordCount(sentence)), !TextScope.isVietnamese(sentence) else { return [] }
        guard let answer = try? await ask(Self.proofread, "Sentence: \(sentence)\nCorrected:", tokens: 200, sampling: .greedy) else { return [] }
        let corrected = answer.replacingOccurrences(of: "^(Corrected|Sentence):\\s*", with: "", options: .regularExpression)
        let found = TextScope.mistakes(from: sentence, to: corrected).filter { !Self.isOnlyStyle($0) }
        if cache.count > 300 { cache.removeAll() }
        cache[sentence] = found
        return found
    }

    private static let informal: Set<String> = ["thx", "tbh", "ok", "okay", "eod", "fyi", "btw", "asap", "pls", "plz", "u", "ur", "gonna", "wanna", "gotta", "kinda", "yeah", "yep", "nope", "lol", "idk", "imo", "deploy", "repo", "prod", "config", "info", "admin"]

    /// The model likes "thanks" more than "thx". That is style, not a mistake.
    private static func isOnlyStyle(_ m: Mistake) -> Bool {
        let wrong = m.wrong.lowercased(), fix = m.fix.lowercased()
        func letters(_ s: String) -> String { String(s.unicodeScalars.filter(CharacterSet.alphanumerics.contains)) }
        if letters(wrong) == letters(fix), m.wrong != "i" { return true }
        if wrong.split(whereSeparator: { !$0.isLetter }).contains(where: { informal.contains(String($0)) }) { return true }
        let spelledOut = ["n't": " not", "'re": " are", "'ll": " will", "'ve": " have", "'d": " would", "'m": " am", "'s": " is"]
        return spelledOut.contains { wrong.replacingOccurrences(of: "’", with: "'").replacingOccurrences(of: $0.key, with: $0.value) == fix || fix.replacingOccurrences(of: "’", with: "'").replacingOccurrences(of: $0.key, with: $0.value) == wrong }
    }

    func write(_ idea: String, context: String, avoiding old: String?) async throws -> String {
        var prompt = "Describe: \(idea)"
        if !context.isEmpty { prompt = "Text before the cursor: \(context.suffix(400))\n" + prompt }
        if let old { prompt += "\nWrite it in a different way from this: \(old)" }
        let answer = try await ask("""
        You write short English messages for a person. The person describes a message in Vietnamese or English. Write only that message, in natural and simple English, ready to send. No title, no explanation, no quotes, no placeholders in brackets. Do not add facts that the description does not give.
        Describe: xin nghỉ thứ 6, lịch sự, ngắn
        Hi, could I take this Friday off? Thank you.
        Describe: báo trễ 15 phút
        I'm running about 15 minutes late. Please start without me.
        """, prompt, tokens: 400, sampling: old == nil ? .greedy : .random(probabilityThreshold: 0.9))
        return Self.withoutRepeat(answer, after: context)
    }

    /// "Hi Anna." is already in the field, and the model likes to write it again.
    private static func withoutRepeat(_ text: String, after context: String) -> String {
        let first = TextScope.sentence(at: 0, in: text), ns = text as NSString
        guard NSMaxRange(first) < ns.length else { return text }
        func plain(_ s: String) -> String { s.lowercased().filter { $0.isLetter || $0.isNumber } }
        let start = plain(ns.substring(with: first))
        guard !start.isEmpty, plain(context).hasSuffix(start) else { return text }
        return ns.substring(from: NSMaxRange(first)).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Replaces selected text: "make it shorter".
    func rewrite(_ text: String, as idea: String) async throws -> String {
        try await ask("You change a text as the person asks. The request can be in Vietnamese or English. The result is in English. Return only the new text.", "Text: \(text)\nRequest: \(idea)\nNew text:", tokens: 700, sampling: .greedy)
    }

    func explain(_ word: String) async -> (meaning: String, example: String)? {
        guard isAvailable, let answer = try? await ask("You help an English learner. Answer with exactly two lines. Line 1: a simple meaning in under 10 words. Line 2: one short example sentence that uses the phrase.\nPhrase: carry out\ndo or complete a task\nWe will carry out the test on Monday.", "Phrase: \(word)", tokens: 80, sampling: .greedy) else { return nil }
        let lines = answer.split(whereSeparator: \.isNewline).map { $0.trimmingCharacters(in: .whitespaces) }
        return lines.count >= 2 ? (lines[0], lines[1]) : nil
    }

    private func ask(_ instructions: String, _ prompt: String, tokens: Int, sampling: GenerationOptions.SamplingMode) async throws -> String {
        // A new session each time: nothing is remembered from one text to the next.
        let session = LanguageModelSession(model: model, instructions: instructions)
        let answer = try await session.respond(to: prompt, options: GenerationOptions(sampling: sampling, maximumResponseTokens: tokens)).content
        return answer.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "\""))
    }
}
