import Foundation

/// Rules for mistakes that English learners often make, and that Harper misses or explains badly.
/// Each rule must be sure: when correct English can look the same, the pattern asks for more words around it.
enum LearnerRules {
    static func mistakes(in text: String) -> [Mistake] {
        let string = text as NSString
        var result: [Mistake] = []
        for rule in all {
            for match in rule.pattern.matches(in: text, range: string.all) {
                let found = Found(text: string, match: match)
                guard let fix = rule.fix(found) else { continue }
                result.append(Mistake(range: match.range, wrong: found[0], fix: fix, group: rule.group, reason: rule.reason(found)))
            }
        }
        for match in word.matches(in: text, range: string.all) {
            let wrong = string.substring(with: match.range)
            guard let fix = typos[wrong.lowercased().withPlainQuotes] else { continue }
            result.append(Mistake(range: match.range, wrong: wrong, fix: fix, group: .typo, reason: "Spelling"))
        }
        return result
    }

    /// The groups of one match. A group that did not match is an empty string.
    private struct Found {
        let text: NSString, match: NSTextCheckingResult
        subscript(_ group: Int) -> String { match.range(at: group).location == NSNotFound ? "" : text.substring(with: match.range(at: group)) }
        func low(_ group: Int) -> String { self[group].lowercased() }
    }

    private struct Rule {
        let pattern: NSRegularExpression
        let group: MistakeGroup
        let fix: (Found) -> String?
        let reason: (Found) -> String
        init(_ pattern: String, _ group: MistakeGroup, _ fix: @escaping (Found) -> String?, _ reason: @escaping (Found) -> String) {
            self.pattern = NSRegularExpression(pattern, ignoreCase: true); self.group = group; self.fix = fix; self.reason = reason
        }
        init(_ pattern: String, _ group: MistakeGroup, _ fix: @escaping (Found) -> String?, _ reason: String) {
            self.init(pattern, group, fix) { _ in reason }
        }
    }

    // MARK: Words

    private static let word = NSRegularExpression(#"(?<![\w'’])[A-Za-z]+(?:['’][A-Za-z]+)?(?![\w'’])"#)
    private static let past = [
        "go": "went", "send": "sent", "see": "saw", "meet": "met", "have": "had", "make": "made", "write": "wrote", "finish": "finished", "call": "called",
        "get": "got", "buy": "bought", "forget": "forgot", "eat": "ate", "take": "took", "come": "came", "give": "gave", "tell": "told", "say": "said",
        "talk": "talked", "ask": "asked", "receive": "received", "visit": "visited", "work": "worked", "watch": "watched", "start": "started", "join": "joined",
    ]
    private static let base = Dictionary(uniqueKeysWithValues: past.map { ($1, $0) })
    private static let singular = [
        "goes": "go", "needs": "need", "wants": "want", "has": "have", "likes": "like", "works": "work", "knows": "know", "says": "say", "makes": "make",
        "sends": "send", "comes": "come", "gets": "get", "takes": "take", "gives": "give", "looks": "look", "thinks": "think", "is": "be", "does": "do",
    ]
    private static let ing = [
        "meet": "meeting", "hear": "hearing", "see": "seeing", "work": "working", "receive": "receiving", "talk": "talking", "discuss": "discussing",
        "speak": "speaking", "join": "joining", "read": "reading", "get": "getting", "go": "going", "learn": "learning", "know": "knowing", "have": "having",
        "visit": "visiting", "live": "living", "eat": "eating", "write": "writing", "make": "making", "use": "using", "play": "playing", "watch": "watching",
        "listen": "listening", "travel": "traveling", "cook": "cooking", "do": "doing", "take": "taking", "wait": "waiting", "start": "starting",
        "change": "changing", "buy": "buying", "study": "studying", "collaborate": "collaborating", "drink": "drinking", "run": "running",
    ]
    private static let plural = [
        "brother": "brothers", "sister": "sisters", "friend": "friends", "file": "files", "day": "days", "week": "weeks", "month": "months", "year": "years",
        "hour": "hours", "minute": "minutes", "problem": "problems", "question": "questions", "issue": "issues", "idea": "ideas", "student": "students",
        "teacher": "teachers", "person": "people", "thing": "things", "reason": "reasons", "book": "books", "car": "cars", "child": "children", "bug": "bugs",
        "meeting": "meetings", "task": "tasks", "example": "examples", "mistake": "mistakes", "word": "words", "country": "countries", "city": "cities",
        "company": "companies", "user": "users", "customer": "customers", "team": "teams", "project": "projects", "report": "reports", "email": "emails",
        "page": "pages", "option": "options", "step": "steps", "colleague": "colleagues", "article": "articles", "paper": "papers", "test": "tests",
    ]
    private static func any(_ words: some Sequence<String>) -> String { "(?:" + words.sorted().joined(separator: "|") + ")" }

    /// Verbs that are almost never nouns, so "want discuss" is surely wrong.
    private static let clearVerbs = "(?:discuss|ask|go|meet|see|send|know|make|join|improve|write|learn|say|get|buy|take|give|tell|find|become|explain|understand|create|add|keep|bring|speak|finish|be|have|apply|choose|receive)"
    /// "We need change" is correct, "we need change the plan" is not.
    private static let verbsOrNouns = "(?:talk to|talk with|work on|call|check|change|help|start|update|fix|review|test|use|show|move|read|finish|schedule)"
    private static let object = "(?:the|a|an|this|that|these|those|my|your|his|her|our|their|it|him|them|me|us|you)"
    private static let clauseStart = #"(?:^|[.!?,;:\n]\s{0,3}|\b(?:and|but|because|when|while|think|so|although|since) )"#
    /// A noun that ends here, not the first part of a longer noun: "two file" but not "two file names".
    private static let nounEnds = #"(?= ?[.,!?;:)\n]|\s*\z| (?:in|on|at|for|with|and|or|but|who|that|to|from|of|ago|later|before|after|left|is|are|was|were|have|has|today|now|yesterday|tomorrow|about|because|so|when|if)\b)"#
    private static let massNouns = "information|advice|feedback|equipment|furniture|homework|software|hardware|knowledge|luggage|baggage"
    private static let lastTime = #"\b(?:yesterday|last (?:week|night|month|year|monday|tuesday|wednesday|thursday|friday|saturday|sunday)|(?:\d{1,3}|a|an|two|three|a few) (?:minute|hour|day|week|month|year)s? ago)\b"#

    // MARK: Rules

    private static let all: [Rule] = verbRules + agreementRules + nounRules + phraseRules + wordRules

    private static let verbRules = [
        Rule(#"(?<!\b(?:could|should|would|must|might|may|to|not) )(?<!n['’]t )\b(?:has|have) went\b"#, .tense, { _ in "went" }, "Use \"went\" alone for the past"),
        Rule(#"\b(?!need be\b)(want|need)(s|ed)? ("# + clearVerbs + #")\b(?! sense\b)"#, .missingTo, { "\($0[1])\($0[2]) to \($0[3])" }, { "\"\($0.low(1))\($0.low(2))\" needs \"to\" before a verb" }),
        Rule(#"\b(want|need)(s|ed)? ("# + verbsOrNouns + ")(?= " + object + #"\b)"#, .missingTo, { "\($0[1])\($0[2]) to \($0[3])" }, { "\"\($0.low(1))\($0.low(2))\" needs \"to\" before a verb" }),
        Rule(#"(?<=\b(?:i|we|they|you|he|she) )(plans?|hopes?|planned|hoped|decided?|agreed?|tried|forgot|managed) ("# + clearVerbs + #")\b(?! sense\b)"#, .missingTo,
             { $0.low(1) == "hope" && $0.low(2) == "be" ? nil : "\($0[1]) to \($0[2])" }, { "\"\($0.low(1))\" needs \"to\" before a verb" }),
        Rule(#"\b(would like|['’]d like|able|have a chance|in order) ("# + clearVerbs + #")\b"#, .missingTo, { "\($0[1]) to \($0[2])" }, { "Add \"to\" before \"\($0.low(2))\"" }),
        Rule(#"\b(didn['’]t|did not) ("# + any(base.keys) + #")\b"#, .tense, { "\($0[1]) \(base[$0.low(2)]!)" }, "After \"did not\", use the base verb"),
        Rule(#"\b((?:does|do|did|ca|wo|could|should|would)n['’]t|(?:does|do|did|can|will|could|should|would|must) not|cannot) ("# + any(singular.keys) + #")\b"#, .tense,
             { "\($0[1]) \(singular[$0.low(2)]!)" }, { "After \"\($0.low(1))\", use the base verb" }),
        Rule("(?<=" + clauseStart + "|\\b(?:what|why|how|where) )(does|did) (he|she|it) (" + any(singular.keys) + ")\\b", .tense,
             { "\($0[1]) \($0[2]) \(singular[$0.low(3)]!)" }, { "After \"\($0.low(1))\", use the base verb" }),
        // "I send the file yesterday". Another clause between them can have its own time: "I send reports, but yesterday I did not".
        Rule("(?<=" + clauseStart + "(?:i|we|they) )(" + any(past.keys) + #")\b(?=(?: (?!(?:but|because|when|if|that|which|what|who|from|and|so|since|than|until|did|was|were|had)\b)[\w'’]+){0,8}? "# + lastTime + #"(?!['’]))"#, .tense,
             { found in found.low(1) == "have" ? nil : past[found.low(1)] }, "It is finished, so use the past"),
        Rule("(?<=" + clauseStart + "(?:i|we|they) )have(?= (?:a|an|the|some|no|many|two|three|lunch|dinner|breakfast)\\b(?: (?!(?:but|because|when|if|that|which|what|who|from|and|so|since)\\b)[\\w'’]+){0,6}? " + lastTime + "(?!['’]))", .tense,
             { _ in "had" }, "It is finished, so use the past"),
        Rule("(?<=(?:^|[.!?\\n]\\s{0,3})" + lastTime + ",? (?:i|we|they|he|she) )(" + any(past.keys) + #")\b(?! (?:been|\w+ed|gone|done|seen)\b)"#, .tense,
             { past[$0.low(1)] }, "It is finished, so use the past"),
        Rule("(?<=" + clauseStart + "(?:i|you|we|they|he|she) )(can|could|must|should|might) to (?=(?:" + clearVerbs + "|" + verbsOrNouns + ")\\b)(\\w+)", .tense,
             { "\($0[1]) \($0[2])" }, { "After \"\($0.low(1))\", use the verb without \"to\"" }),
        Rule(#"\bto (went|wrote|forgot|bought|took|gave|came|ate|told|saw)\b"#, .tense, { "to \(base[$0.low(1)]!)" }, "After \"to\", use the base verb"),
        Rule(#"\b((?:i am|i['’]m|get|gets|getting|got) used to) ("# + any(ing.keys) + #")\b"#, .tense, { "\($0[1]) \(ing[$0.low(2)]!)" }, "After \"be used to\", use the -ing form"),
    ]

    private static let agreementRules = [
        Rule(#"\bam agree\b"#, .agreement, { _ in "agree" }, "\"Agree\" is already a verb"),
        Rule("(?<=" + clauseStart + ")(they|we|you) (was|is|has)\\b", .agreement, { "\($0[1]) \(["was": "were", "is": "are", "has": "have"][$0.low(2)]!)" },
             { "Use \"\(["was": "were", "is": "are", "has": "have"][$0.low(2)]!)\" with \"\($0.low(1))\"" }),
        Rule("(?<=(?:^|[.!?\\n]\\s{0,3}|\\b(?:but|because|think|so|when) ))((?:every|some|no)(?:one|body)|everything|something|nothing) (have|are|don['’]t|want|need|know|like|think)\\b", .agreement,
             { found in
                 let verb = found.low(2).withPlainQuotes
                 return "\(found[1]) " + (["have": "has", "are": "is", "don't": "doesn't"][verb] ?? verb + "s")
             }, { "\"\($0[1].capitalizedFirst)\" is singular" }),
        Rule("(?<=(?:^|[.!?\\n]\\s{0,3}|\\b(?:but|because|think) ))((?:(?:the|these|those|many|some|most|all|young|old|other) ){0,2}(?:people|children|women|men)) (is|was|has)\\b", .agreement,
             { "\($0[1]) \(["was": "were", "is": "are", "has": "have"][$0.low(2)]!)" }, "This noun is plural"),
        Rule(#"\bthere (?:is|was) (?=(?:so many|too many|many|several|two|three|four|five|six|a few|lots of)\b)"#, .agreement,
             { $0.low(0).contains("was") ? "there were " : "there are " }, "Use \"there are\" with a plural"),
    ]

    private static let nounRules = [
        Rule(#"\b(?:do|make|made|making|makes|did) (?:a )?researche?s?(?= (?:about|on|for|into)\b| ?[.,!?\n]|\s*\z)"#, .collocation,
             { found in
                 let verb = found.low(0).split(separator: " ")[0]
                 guard let right = ["make": "do", "made": "did", "making": "doing", "makes": "does"][verb] else { return found.low(0).hasSuffix("s") || found.low(0).contains(" a ") ? "\(verb) research" : nil }
                 return right + " research"
             }, "We \"do\" research"),
        Rule(#"\bmany ("# + massNouns + ")(?:s\\b|" + nounEnds + ")", .plurals, { "a lot of \($0.low(1))" }, { "\"\($0[1].capitalizedFirst)\" has no plural" }),
        Rule(#"\b("# + massNouns + #")s\b"#, .plurals, { $0[1] }, "This noun has no plural"),
        Rule(#"(?<!-)\ban? ((?:good|useful|bad|great|important|new|quick|helpful) )?("# + massNouns + ")" + #"(?= ?[.,!?;\n]|\s*\z| (?:about|on|from|for|to|that|which|in)\b)"#, .articles,
             { "some \($0[1])\($0[2])" }, { "\"\($0[2].capitalizedFirst)\" takes no \"a\"" }),
        Rule(#"(?<![\d.,:/$€£-])\b(two|three|four|five|six|seven|eight|nine|ten|many|several|[2-9]|[1-9]\d{1,2}) ("# + any(plural.keys) + ")" + nounEnds, .plurals,
             { "\($0[1]) \(plural[$0.low(2)]!)" }, { "Use the plural after \"\($0.low(1))\"" }),
        Rule(#"\b(one of (?:my|our|the|his|her|their|your|these|those)) ("# + any(plural.keys) + ")" + nounEnds, .plurals,
             { "\($0[1]) \(plural[$0.low(2)]!)" }, "After \"one of\", use the plural"),
        Rule(#"\bthis (things|files|apps|problems|days|people|ideas|students|children|books|bugs|users|customers|mistakes|words|photos|pictures)\b(?! (?:a|an|the|for)\b)"#, .plurals,
             { "these \($0[1])" }, "Use \"these\" with a plural"),
        Rule(#"(?<!\bhow )\bmuch (people|friends|things|problems|books|students|users|questions|cars|bugs|meetings)\b"#, .plurals, { "many \($0[1])" }, "Use \"many\" with things you can count"),
        Rule(#"\bevery (days|weeks|months|years|students|users)\b"#, .plurals, { "every \($0[1].dropLast())" }, "After \"every\", use the singular"),
        Rule("(?<=" + clauseStart + #")(i am|i['’]m|he is|he['’]s|she is|she['’]s) (student|teacher|doctor|engineer|developer|designer|nurse|lawyer|researcher|freshman|beginner|intern|freelancer)(?= ?[.,!?\n]|\s*\z| (?:at|in|from|and|who)\b)"#, .articles,
             { "\($0[1]) \("aeiou".contains($0.low(2).first!) ? "an" : "a") \($0[2])" }, "Use \"a\" or \"an\" before a job"),
        Rule(#"\bin (morning|afternoon|evening)(?= ?[.,!?\n]|\s*\z)"#, .articles, { "in the \($0[1])" }, { "We say \"in the \($0.low(1))\"" }),
    ]

    private static let phraseRules = [
        Rule(#"\bdepend(s|ed|ing)? of\b(?! course)"#, .prepositions, { "depend\($0[1]) on" }, "We say \"depend on\""),
        Rule(#"\binterested (?:on|about)\b"#, .prepositions, { _ in "interested in" }, "We say \"interested in\""),
        Rule(#"\b(i am|i['’]m|he is|he['’]s|she is|she['’]s|you are|we are|they are) ((?:very |not |really |so )?good) in (?=(?:maths?|mathematics|physics|chemistry|english|vietnamese|cooking|swimming|sports?|writing|speaking|drawing|coding|programming)\b)"#, .prepositions,
             { "\($0[1]) \($0[2]) at " }, "We say \"good at\""),
        Rule(#"\bmarried with (?=(?:a|an|my|his|her|him|me)\b)(?!\w+ (?:child|baby|kid|son|daughter|family))"#, .prepositions, { _ in "married to " }, "We say \"married to\""),
        Rule(#"\blisten(s|ed|ing)? (music|me|him|them|podcasts|songs|the|my|your|his)\b"#, .prepositions, { "listen\($0[1]) to \($0[2])" }, "We say \"listen to\""),
        Rule(#"\bwaiting (me|you|him|her|us|them|the|your|my|his)\b"#, .prepositions, { "waiting for \($0[1])" }, "We say \"wait for\""),
        Rule(#"\b(explain|reply|introduce) (me|us)\b(?! to\b)"#, .prepositions, { "\($0[1]) to \($0[2])" }, { "We say \"\($0.low(1)) to\" a person" }),
        Rule(#"\bin (monday|tuesday|wednesday|thursday|friday|saturday|sunday)\b(?!['’])"#, .prepositions, { "on \($0[1].capitalizedFirst)" }, "Use \"on\" with a day"),
        Rule(#"\bin (last|next) (week|month|year|night)\b(?!['’])(?= ?[.,!?\n]|\s*\z)"#, .prepositions, { "\($0[1]) \($0[2])" }, { "\"\($0[1].capitalizedFirst) \($0.low(2))\" takes no \"in\"" }),
        Rule(#"\bresponsible of\b"#, .prepositions, { _ in "responsible for" }, "We say \"responsible for\""),
        Rule(#"\bsimilar with\b(?! (?:respect|regard))"#, .prepositions, { _ in "similar to" }, "We say \"similar to\""),
        Rule(#"\b(go|goes|going|went|come|came|get|got) to home\b(?= ?[.,!?\n]|\s*\z| (?:and|at|after|now|early|late)\b)"#, .prepositions, { "\($0[1]) home" }, { "\"\($0[1].capitalizedFirst) home\" takes no \"to\"" }),
        Rule(#"\bin the other hand\b"#, .prepositions, { _ in "on the other hand" }, "We say \"on the other hand\""),
        Rule(#"\bin my point of view\b"#, .prepositions, { _ in "from my point of view" }, "We say \"from my point of view\""),

        Rule(#"\bdiscuss(es|ed|ing)? about\b"#, .phrasal, { "discuss\($0[1])" }, "\"Discuss\" takes no \"about\""),
        Rule(#"\bmention(s|ed|ing)? about\b"#, .phrasal, { "mention\($0[1])" }, "\"Mention\" takes no \"about\""),
        Rule(#"\bemphasi([sz])e(s|d)? on\b"#, .phrasal, { "emphasi\($0[1])e\($0[2])" }, "\"Emphasize\" takes no \"on\""),
        Rule(#"\b(to|please|can|could|should|will|you) contact with (me|us|him|her|them|you)\b"#, .phrasal, { "\($0[1]) contact \($0[2])" }, "\"Contact\" takes no \"with\""),
        Rule(#"\b(look(?:s|ed|ing)?) forward to ("# + any(ing.keys) + #")\b"#, .phrasal, { "\($0[1]) forward to \(ing[$0.low(2)]!)" }, "After \"look forward to\", use the -ing form"),
        Rule(#"\b(enjoys?|enjoyed|avoids?|avoided|suggests?) to ("# + any(ing.keys) + #")\b"#, .phrasal, { "\($0[1]) \(ing[$0.low(2)]!)" }, { "After \"\($0.low(1))\", use the -ing form" }),
        Rule(#"\bcope up with\b"#, .phrasal, { _ in "cope with" }, "We say \"cope with\""),

        Rule(#"\bstrong rain\b"#, .collocation, { _ in "heavy rain" }, "We say \"heavy rain\""),
        Rule(#"\b(make|made|making) (a |some )?(photos?|homework)\b"#, .collocation,
             { found in
                 let right = found.low(3) == "homework" ? ["make": "do", "made": "did", "making": "doing"] : ["make": "take", "made": "took", "making": "taking"]
                 return "\(right[found.low(1)]!) \(found[2])\(found[3])"
             }, { $0.low(3) == "homework" ? "We \"do\" homework" : "We \"take\" a photo" }),
        Rule(#"\b(do|did|doing) (a )decision\b"#, .collocation, { "\(["do": "make", "did": "made", "doing": "making"][$0.low(1)]!) \($0[2])decision" }, "We \"make\" a decision"),
    ]

    private static let wordRules = [
        Rule(#"\bmore (better|easier|faster|bigger|cheaper|worse|smaller|harder|stronger)\b"#, .wordChoice, { $0[1] }, { "\"\($0.low(1))\" already means more" }),
        Rule(#"\bsaid (me|him|us)\b(?! (?:too|either|neither|and)\b)"#, .wordChoice, { "told \($0[1])" }, "We \"tell\" a person something"),
        Rule(#"\bi very (like|love|want|enjoy|need)\b"#, .wordChoice, { "I really \($0[1])" }, "Use \"really\" before a verb"),
        Rule(#"\baccording to me\b"#, .wordChoice, { _ in "in my opinion" }, "Use \"in my opinion\" for your own idea"),
        Rule(#"(?<=(?:^|[.!?\n]\s{0,3})(?:although|though|even though) [^.!?\n,]{3,80}, )but (?!not\b)(\w+)"#, .wordChoice, { $0[1] }, "Use \"although\" or \"but\", not both"),
        Rule(#"(?<=^|[.!?,\n]\s?)your welcome(?= ?[.!?,\n]|\s*\z)"#, .wordChoice, { _ in "you're welcome" }, "\"You're\" means \"you are\""),
        Rule(#"\bits (a|an|the|been|not)\b(?!-)"#, .wordChoice, { "it's \($0[1])" }, "\"It's\" means \"it is\" or \"it has\""),
        Rule(#"(?<=^|[.!?\n]\s{0,3})lets (go|meet|do|discuss|talk|see|start|get|have|make|try|call|check|move|keep|wait)\b"#, .wordChoice, { "let's \($0[1])" }, "\"Let's\" means \"let us\""),
        Rule(#"(?<!\b(?:the|an|a|my|your|our|their|his|her) )\beveryday(?= ?[.,!?\n]|\s*\z)"#, .wordChoice, { _ in "every day" }, "\"Everyday\" is only used before a noun"),

        Rule(#"(?<![\w'’./\-])(?<!\b(?:the|an|letter|index|position|step|row|column|item|element|variable) )i(?=['’]|\s+(?![=<>+]))"#, .capital, { $0[0] == "I" ? nil : "I" }, "\"I\" is always a capital letter"),
        Rule(#"\b(?:monday|tuesday|wednesday|thursday|friday|saturday|sunday|january|february|april|june|july|september|october|november|december|english|vietnamese|japanese|korean|chinese|german|spanish|vietnam|hanoi|saigon|singapore|japan|korea|america|europe|asia)\b"#, .capital,
             { $0[0].startsWithCapital ? nil : $0[0].capitalizedFirst }, "Names, days and languages take a capital"),
    ]

    private static let typos = [
        "teh": "the", "hte": "the", "adn": "and", "nad": "and", "recieve": "receive", "recieved": "received", "tomorow": "tomorrow", "tommorow": "tomorrow",
        "tommorrow": "tomorrow", "definately": "definitely", "seperate": "separate", "wich": "which", "whcih": "which", "becuase": "because", "becasue": "because",
        "thier": "their", "freind": "friend", "occured": "occurred", "untill": "until", "beleive": "believe", "wierd": "weird", "goverment": "government",
        "enviroment": "environment", "alot": "a lot", "thankyou": "thank you", "alltogether": "altogether", "allready": "already", "forword": "forward",
        "atleast": "at least", "aswell": "as well", "infact": "in fact", "inspite": "in spite", "eventhough": "even though", "waht": "what", "taht": "that",
        "dont": "don't", "cant": "can't", "didnt": "didn't", "doesnt": "doesn't", "isnt": "isn't", "wasnt": "wasn't", "arent": "aren't", "werent": "weren't",
        "havent": "haven't", "hasnt": "hasn't", "hadnt": "hadn't", "couldnt": "couldn't", "shouldnt": "shouldn't", "wouldnt": "wouldn't", "wont": "won't",
        "im": "I'm", "ive": "I've", "youre": "you're", "theyre": "they're", "thats": "that's", "whats": "what's",
    ]
}
