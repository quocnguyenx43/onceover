import Foundation
import HarperBridge

/// One result of the Harper library.
struct HarperLint: Decodable {
    let start, end: Int
    let kind, rule, message: String
    let fixes: [String]
    var range: NSRange { NSRange(location: start, length: end - start) }

    static func check(_ text: String, ignoring words: Set<String> = []) -> [HarperLint] {
        // A zero byte ends a C string, so it must not be inside the text.
        let text = text.replacingOccurrences(of: "\0", with: " ")
        guard let result = onceover_harper_check(text, words.joined(separator: "\n")) else { return [] }
        defer { onceover_harper_free(result) }
        return (try? JSONDecoder().decode([HarperLint].self, from: Data(bytes: result, count: strlen(result)))) ?? []
    }

    static func isTypo(_ word: String) -> Bool { check(word).contains { $0.rule == "SpellCheck" } }
}

/// Turns Harper results into mistakes. harper/src/rules.rs turns the same rules on.
enum HarperRules {
    static func mistakes(in text: String, dictionary: Set<String>) -> [Mistake] {
        let string = text as NSString
        let lints = HarperLint.check(text, ignoring: dictionary)
        let unknownWords = lints.filter { $0.rule == "SpellCheck" }.map(\.range)
        return lints.compactMap { lint in
            lint.rule == "SpellCheck" ? typo(lint, in: string) : grammar(lint, in: string, unknownWords: unknownWords)
        }
    }

    /// Harper marks each word that it does not know. We keep only a word that is close to a known word.
    private static func typo(_ lint: HarperLint, in text: NSString) -> Mistake? {
        let wrong = text.substring(with: lint.range)
        let plain = wrong.lowercased().withPlainQuotes
        guard plain.count >= 4, !Vietnamese.isSyllable(plain), !knownWords.contains(plain) else { return nil }
        // At the start of a sentence, a capital word can still be a name, so it must be very close.
        let limit = plain.count >= 8 && !wrong.startsWithCapital ? 2 : 1
        guard !wrong.startsWithCapital || plain.count >= 6, !wrong.startsWithCapital || startsSentence(lint.range, in: text) else { return nil }
        let close = lint.fixes.map { ($0, $0.lowercased().distance(to: plain)) }.filter { $0.1 <= limit }
        // Learners drop a letter more often than they add one: "suport" is "support", not "sport".
        guard let fix = close.min(by: { ($0.1, -$0.0.count) < ($1.1, -$1.0.count) })?.0 else { return nil }
        // Most short unknown words are tool names and short forms ("args", "proc"), so only swapped letters count: "jsut".
        if plain.count == 4, fix.lowercased().sorted() != plain.sorted() { return nil }
        // "signup" -> "sign up", "prefilter" -> "pre-filter" and "Slack" -> "slack" are not typos.
        if fix.filter({ !" -".contains($0) }).lowercased() == plain || fix.hasSuffix("'s") { return nil }
        return Mistake(range: lint.range, wrong: wrong, fix: fix, group: .typo, reason: "Spelling")
    }

    private static func startsSentence(_ range: NSRange, in text: NSString) -> Bool {
        let before = text.substring(to: range.location).trimmingCharacters(in: .whitespaces)
        return before.isEmpty || ".!?\n\"“(".contains(before.last!)
    }

    private static func grammar(_ lint: HarperLint, in text: NSString, unknownWords: [NSRange]) -> Mistake? {
        guard let rule = rules[lint.rule], var fix = lint.fixes.first else { return nil }
        var range = lint.range
        let before = text.word(before: range), after = text.word(after: range)
        let previous = before.map { text.substring(with: $0) } ?? "", next = after.map { text.substring(with: $0) } ?? ""

        switch lint.rule {
        case "AnA":
            // Harper guesses the sound of "HIR" or "usize", and is often wrong.
            // "An" in the middle of a sentence is a name.
            guard !text.substring(with: range).startsWithCapital || startsSentence(range, in: text) else { return nil }
            // "a and b" are two names, not an article.
            guard let after, next.count > 1, !["and", "or", "is", "are", "in", "if", "as", "at", "of", "on"].contains(next), next.dropFirst().allSatisfy(\.isLowercase), !unknownWords.contains(where: after.overlaps) else { return nil }
        case "PronounVerbAgreement":
            // "My sister and he work together" is correct.
            if text.substring(with: range) == "guys" { return nil } // "Where are you guys?"
            if let before, text.word(before: before).map({ ["and", "or", "nor"].contains(text.substring(with: $0).lowercased()) }) == true { return nil }
        case "DidPast" where previous.lowercased() == "it": return nil // "The way we did it made sense"
        case "SimplePastToPastParticiple" where text.substring(with: range).lowercased() == "bit": return nil
        case "ModalBeAdjective" where ["first", "then", "later", "next", "last", "own", "either", "please", "instead"].contains(next.lowercased()): return nil
        default: break
        }

        let isInsertion = fix.hasPrefix(text.substring(with: range) + " ")
        if let after, lint.rule == "AnA" || isInsertion {
            fix += text.substring(with: NSRange(location: range.upperBound, length: after.upperBound - range.upperBound))
            range = range.union(after)
        }
        let wrong = text.substring(with: range)
        return Mistake(range: range, wrong: wrong, fix: fix, group: rule.0, reason: rule.1(Context(wrong: wrong, fix: fix, previous: previous, next: next)))
    }

    private struct Context { let wrong, fix, previous, next: String }

    private static func say(_ phrase: String) -> (Context) -> String { { _ in "We say \"\(phrase)\"" } }
    private static func because(_ reason: String) -> (Context) -> String { { _ in reason } }

    private static let rules: [String: (MistakeGroup, (Context) -> String)] = [
        "OpenCompounds": (.typo, { "Write \"\($0.fix.lowercased())\" as two words" }),
        "Didnt": (.typo, because("Spelling")),
        "EveryTime": (.typo, because("Write \"every time\" as two words")),

        "DidPast": (.tense, because("After \"did\", use the base verb")),
        "SimplePastToPastParticiple": (.tense, { "Use \"\($0.fix)\" after \"\($0.previous.lowercased())\"" }),
        "GetUsedTo": (.tense, say("get used to")),
        "UseToUsedTo": (.tense, say("used to")),
        "ModalBeAdjective": (.tense, because("Add \"be\" after this verb")),
        "WillNonLemma": (.tense, because("After \"will\", use the base verb")),
        "DoubleModal": (.tense, because("Use only one of these verbs")),
        "SupposedTo": (.tense, say("supposed to")),
        "ProgressiveNeedsBe": (.tense, because("The -ing form needs \"am\", \"is\" or \"are\"")),

        "PronounVerbAgreement": (.agreement, { context in
            ["he", "she", "it"].contains(context.previous.lowercased()) && context.fix.hasSuffix("s")
                ? "With \"\(context.previous.lowercased())\", the verb ends in \"s\"" : "Use \"\(context.fix)\" with \"\(context.previous)\""
        }),
        "BeAgree": (.agreement, because("\"Agree\" is already a verb")),
        "IAmAgreement": (.agreement, because("Use \"am\" with \"I\"")),

        "AnA": (.articles, { $0.fix.lowercased().hasPrefix("an ") ? "Use \"an\" before a vowel sound" : "Use \"a\" before a consonant sound" }),
        "AnotherAn": (.articles, because("\"Another\" already has \"an\" in it")),
        "AnAnother": (.articles, because("\"Another\" already has \"an\" in it")),

        "DependOf": (.prepositions, say("depend on")),
        "InterestedIn": (.prepositions, say("interested in")),
        "ArriveTo": (.prepositions, say("arrive at")),
        "ScaredOf": (.prepositions, say("scared of")),
        "FascinatedBy": (.prepositions, say("fascinated by")),
        "DespiteOf": (.prepositions, because("\"Despite\" takes no \"of\"")),
        "FondOn": (.prepositions, say("fond of")),
        "SinceDuration": (.prepositions, because("Use \"for\" with a length of time")),

        "OneOfTheSingular": (.plurals, because("After \"one of the\", use the plural")),
        "ABitOfPlural": (.plurals, because("After \"a bit of\", use the singular")),
        "MostOfTheTimes": (.plurals, say("most of the time")),
        "HumanBeings": (.plurals, say("human beings")),

        "Discuss": (.phrasal, because("\"Discuss\" takes no \"about\"")),
        "LookForwardTo": (.phrasal, say("look forward to")),
        "LookingForwardTo": (.phrasal, because("After \"look forward to\", use the -ing form")),
        "DoMistake": (.collocation, because("We \"make\" a mistake")),
        "TakeMedicine": (.collocation, because("We \"take\" medicine")),
        "OpenTheLight": (.collocation, because("We \"turn on\" a light")),

        "AdjectiveDoubleDegree": (.wordChoice, { $0.fix.hasSuffix("st") ? "\"\($0.fix)\" already means most" : "\"\($0.fix)\" already means more" }),
        "MoreBetter": (.wordChoice, { "\"\($0.fix)\" already means more" }),
        "ModalOf": (.wordChoice, because("It sounds like \"of\", but it is \"have\"")),
        "ThenThan": (.wordChoice, because("Use \"than\" to compare")),
        "LetsConfusion": (.wordChoice, because("\"Let's\" means \"let us\"")),
        "TheyreToTheir": (.wordChoice, because("\"Their\" means it belongs to them")),
        "ToLoseTooLoose": (.wordChoice, because("\"Lose\" is a verb, \"loose\" means not tight")),
        "LessWorse": (.wordChoice, because("\"Worse\" already compares")),
        "FeelFell": (.wordChoice, because("\"Fell\" is the past of \"fall\"")),
        "SafeToSave": (.wordChoice, because("\"Save\" is a verb, \"safe\" means no danger")),
    ]

    /// Chat words and tool names that the Harper dictionary does not have.
    private static let knownWords = Set("""
        banh coworking coworker coworkers cuz envs etcd finetune finetuned finetuning fullstack hehe hihi haha hahaha homestay hotfix hotfixes idk infos kubectl \
        lgtm lmao mgmt mins momo mongo msgs nginx offboarding okie okey pls plz ppl signup signups shopee telehealth thks thnx tldr tmrw todos ttyl wifi yday \
        zalo kinda sorta gonna wanna gotta lemme gimme dunno alright ahead asap async sync infra repo repos config configs auth admin prod preprod standup \
        retro retros backlog grafana postgres redis kafka webhook webhooks embeddings tokenizer pretrained hyperparameter hyperparameters arxiv preprint preprints \
        multimodal chatbot chatbots codepoint allowlist denylist stdout stderr param params util utils impl vlog vlogs selfie selfies href init regex alloc allocs stdin dtype stderr ctrl proto insta mlops devops gitops matmul numpy scipy pytorch serde rustc tokio \
        glibc grep sudo mkdir passwd cron crons noop async usize autoscale autoscaling datasheet normalizer initializer serializer deserializer \
        freelancer freelancers \
        meetup meetups hackathon hackathons webinar webinars upvote upvotes livestream unfollow doomscrolling binge vibe vibes hangout yeah yeahh yess nooo sooo
        """.split(whereSeparator: \.isWhitespace).map(String.init))
}
