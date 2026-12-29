import Foundation

/// Compares the words of a sentence with the words of its corrected version.
struct SentenceDiff {
    private struct Word { let text: String, range: NSRange }
    /// Words `old` of the original become words `new` of the corrected sentence. `wrong` and `right` are the changed words without neighbours.
    private struct Edit { var old, new: Range<Int>; var wrong, right: [String] }

    private let original, corrected: NSString
    private let old, new: [Word]

    init(_ original: String, _ corrected: String) {
        self.original = original as NSString; self.corrected = corrected as NSString
        old = Self.words(in: original); new = Self.words(in: corrected)
    }

    func mistakes(offset: Int) -> [Mistake] {
        let edits = changes()
        let changed = edits.reduce(0) { $0 + max($1.old.count, $1.new.count) }
        // Then the model wrote a new sentence, and that is not a correction.
        if changed > 1, changed * 2 > max(old.count, new.count) { return [] }
        return join(edits.map(withNeighbours)).compactMap { mistake($0, offset: offset) }
    }

    /// Only words count, so a change in quotes, spaces or punctuation is not a change.
    private static let word = NSRegularExpression(#"[\p{L}\p{M}\p{N}]+(?:['’.\-@_/][\p{L}\p{M}\p{N}]+)*"#)
    private static func words(in text: String) -> [Word] {
        word.ranges(in: text).map { Word(text: (text as NSString).substring(with: $0).withPlainQuotes, range: $0) }
    }

    private func isSame(_ i: Int, _ j: Int) -> Bool {
        let a = old[i].text, b = new[j].text
        // Many people start a chat message with a small letter. That is a choice.
        return a == b || (i == 0 && j == 0 && a != "i" && a.lowercased() == b.lowercased())
    }

    /// The longest common list of words. All other words are edits.
    private func changes() -> [Edit] {
        var length = Array(repeating: Array(repeating: 0, count: new.count + 1), count: old.count + 1)
        for i in old.indices.reversed() {
            for j in new.indices.reversed() {
                length[i][j] = isSame(i, j) ? length[i + 1][j + 1] + 1 : max(length[i + 1][j], length[i][j + 1])
            }
        }
        var edits: [Edit] = [], i = 0, j = 0
        while i < old.count || j < new.count {
            let (startI, startJ) = (i, j)
            while i < old.count || j < new.count {
                if i < old.count, j < new.count, isSame(i, j) { break }
                if j == new.count || (i < old.count && length[i + 1][j] >= length[i][j + 1]) { i += 1 } else { j += 1 }
            }
            if i > startI || j > startJ { edits += split(startI..<i, startJ..<j) }
            if i < old.count { i += 1; j += 1 }
        }
        return edits
    }

    /// "recieve informations" -> "receive information" is two mistakes, not one.
    private func split(_ i: Range<Int>, _ j: Range<Int>) -> [Edit] {
        let pairs = zip(i, j)
        if i.count == j.count, pairs.allSatisfy({ Self.isSameVerbOrNoun(old[$0].text.lowercased(), new[$1].text.lowercased()) }) {
            return pairs.map { edit($0..<$0 + 1, $1..<$1 + 1) }
        }
        return [edit(i, j)]
    }
    private func edit(_ i: Range<Int>, _ j: Range<Int>) -> Edit { Edit(old: i, new: j, wrong: old[i].map(\.text), right: new[j].map(\.text)) }

    /// An added or removed word needs neighbours, so that there is always something to select and something to type.
    private func withNeighbours(_ edit: Edit) -> Edit {
        guard edit.old.isEmpty || edit.new.isEmpty else { return edit }
        var edit = edit
        let hasBefore = edit.old.lowerBound > 0 && edit.new.lowerBound > 0
        let hasAfter = edit.old.upperBound < old.count && edit.new.upperBound < new.count
        let isInsertion = edit.old.isEmpty
        if hasBefore { edit.old = edit.old.lowerBound - 1..<edit.old.upperBound; edit.new = edit.new.lowerBound - 1..<edit.new.upperBound }
        if hasAfter, isInsertion || !hasBefore { edit.old = edit.old.lowerBound..<edit.old.upperBound + 1; edit.new = edit.new.lowerBound..<edit.new.upperBound + 1 }
        return edit
    }

    /// Edits that share a neighbour become one mistake. The first one gives the reason.
    private func join(_ edits: [Edit]) -> [Edit] {
        var result: [Edit] = []
        for edit in edits {
            if let last = result.last, edit.old.lowerBound < last.old.upperBound || edit.new.lowerBound < last.new.upperBound {
                result[result.count - 1] = Edit(old: last.old.lowerBound..<edit.old.upperBound, new: last.new.lowerBound..<edit.new.upperBound, wrong: last.wrong, right: last.right)
            } else { result.append(edit) }
        }
        return result
    }

    private func mistake(_ edit: Edit, offset: Int) -> Mistake? {
        guard !edit.old.isEmpty, !edit.new.isEmpty else { return nil }
        let range = old[edit.old.lowerBound].range.union(old[edit.old.upperBound - 1].range)
        let fix = corrected.substring(with: new[edit.new.lowerBound].range.union(new[edit.new.upperBound - 1].range))
        let before = edit.old.lowerBound > 0 ? old[edit.old.lowerBound - 1].text.lowercased() : ""
        let first = edit.wrong.isEmpty || edit.right.isEmpty ? old[edit.old.lowerBound].text.lowercased() : before
        let (group, reason) = Self.explain(edit.wrong, edit.right, after: first)
        return Mistake(range: NSRange(location: range.location + offset, length: range.length), wrong: original.substring(with: range), fix: fix, group: group, reason: reason)
    }

    // MARK: Group

    private static let articles: Set = ["a", "an", "the"]
    private static let prepositions: Set = ["in", "on", "at", "to", "for", "of", "with", "about", "from", "by", "into", "onto", "over", "under", "during", "since", "until", "between", "among", "through"]
    private static let helpers: Set = ["am", "is", "are", "was", "were", "be", "been", "being", "have", "has", "had", "do", "does", "did", "will", "would"]
    private static let present: Set = ["am", "is", "are", "have", "has", "do", "does", "don't", "doesn't", "haven't", "hasn't", "isn't", "aren't"]
    private static let pastHelpers: Set = ["was", "were", "had", "did", "wasn't", "weren't"]
    private static let subjects: Set = ["i", "you", "he", "she", "it", "we", "they", "who", "that", "which", "everyone", "everybody", "someone", "nobody", "this"]
    private static let takesTo: Set = ["listen", "listened", "listening", "go", "goes", "going", "went", "come", "came", "reply", "replied", "talk", "talked", "talking", "speak", "spoke", "explain", "explained", "belong", "belongs", "according", "similar", "married", "next", "due", "back"]
    private static let takesNothing: Set = ["discuss", "discussed", "discussing", "discusses", "mention", "mentioned", "contact", "contacted", "emphasize", "marry", "join", "enter", "reach"]
    private static let lightVerbs: Set = ["make", "makes", "made", "making", "do", "does", "did", "doing", "take", "takes", "took", "taking", "have", "has", "had", "give", "gave", "say", "said", "tell", "told"]
    private static let irregularPast = [
        "go": "went", "send": "sent", "see": "saw", "meet": "met", "make": "made", "write": "wrote", "get": "got", "buy": "bought", "forget": "forgot", "eat": "ate", "take": "took",
        "come": "came", "give": "gave", "tell": "told", "say": "said", "know": "knew", "think": "thought", "find": "found", "leave": "left", "feel": "felt", "bring": "brought",
        "speak": "spoke", "teach": "taught", "begin": "began", "run": "ran", "keep": "kept", "pay": "paid", "sell": "sold", "win": "won", "build": "built", "spend": "spent", "lose": "lost",
    ]
    private static let participles = ["gone": "go", "seen": "see", "written": "write", "forgotten": "forget", "eaten": "eat", "taken": "take", "given": "give", "known": "know", "spoken": "speak", "begun": "begin", "done": "do", "gotten": "get"]
    private static let baseOfPast = Dictionary(uniqueKeysWithValues: irregularPast.map { ($1, $0) }).merging(participles) { a, _ in a }

    private static func explain(_ wrong: [String], _ right: [String], after before: String) -> (MistakeGroup, String) {
        let a = wrong.map { $0.lowercased() }, b = right.map { $0.lowercased() }
        let added = b.filter { !a.contains($0) }, removed = a.filter { !b.contains($0) }
        let changed = Set(added + removed), fix = right.joined(separator: " ")

        if a == b { return (.capital, "\"\(short(fix))\" needs a capital letter") }
        if changed.isSubset(of: articles) {
            return (.articles, added.isEmpty ? "No \"\(removed.first ?? "the")\" here" : "Use \"\(added[0])\" here")
        }
        if changed == ["to"], a.isEmpty, !takesTo.contains(before) { return (.missingTo, "\"\(short(before))\" needs \"to\" before a verb") }
        if changed.isSubset(of: prepositions) {
            if takesNothing.contains(before), let word = removed.first, added.isEmpty { return (.phrasal, "\"\(before.capitalizedFirst)\" takes no \"\(word)\"") }
            return (.prepositions, added.isEmpty ? "No \"\(removed[0])\" here" : "Use \"\(added[0])\" here")
        }
        if a.count == 1, b.count == 1 { return explainWord(a[0], b[0], fix: fix, after: before) }
        if removed == ["am"], b == ["agree"] || added.isEmpty { return (.agreement, "No \"am\" here") }
        if !changed.isDisjoint(with: helpers) { return (.tense, "Check the form of the verb") }
        if !Set(removed).isDisjoint(with: lightVerbs), !Set(added).isDisjoint(with: lightVerbs) { return (.collocation, "These words go together in English") }
        if a.count == 1, a[0] == b.joined() { return (.typo, "Write it as two words") }
        return (.wordChoice, "This is the natural way to say it")
    }

    private static func explainWord(_ a: String, _ b: String, fix: String, after before: String) -> (MistakeGroup, String) {
        let tense = (MistakeGroup.tense, "Check the tense: \"\(short(fix))\""), agreement = (MistakeGroup.agreement, "The verb must match its subject")
        if present.contains(a), present.contains(b) { return agreement }
        if pastHelpers.contains(a), pastHelpers.contains(b), baseVerb(a) == baseVerb(b) { return agreement }
        if helpers.contains(a), helpers.contains(b) { return tense }
        if a.withPlainQuotes.filter({ $0 != "'" }) == b.filter({ $0 != "'" }) { return (.typo, "Spelling") }
        if lightVerbs.contains(a), lightVerbs.contains(b), baseVerb(a) != baseVerb(b) { return (.collocation, "We say \"\(short(fix))\" here") }
        if baseVerb(a) == baseVerb(b), baseOfPast[a] != nil || baseOfPast[b] != nil { return tense }
        if a + "s" == b || a + "es" == b || a.dropLast() + "ies" == b || b + "s" == a || b + "es" == a || b.dropLast() + "ies" == a {
            return subjects.contains(before) ? agreement : (.plurals, b.count > a.count ? "Use the plural here" : "Use the singular here")
        }
        if stem(a) == stem(b), a != b, [a, b].contains(where: { $0.hasSuffix("ing") || $0.hasSuffix("ed") }) {
            return before == "to" && b.hasSuffix("ing") ? (.phrasal, "Use the -ing form here") : tense
        }
        if a.distance(to: b) <= (a.count > 4 ? 2 : 1), HarperLint.isTypo(a) { return (.typo, "Spelling") }
        return (.wordChoice, "\"\(short(fix))\" fits better here")
    }

    private static func baseVerb(_ word: String) -> String {
        ["was": "be", "were": "be", "had": "have", "did": "do", "has": "have", "does": "do", "makes": "make", "takes": "take", "making": "make", "taking": "take", "doing": "do", "wasn't": "ben't", "weren't": "ben't"][word]
            ?? baseOfPast[word] ?? word
    }

    /// The word without -ed or -ing: "stopping", "stopped" and "stop" are all "stop".
    private static func stem(_ word: String) -> String {
        for ending in ["ing", "ied", "ed", "e"] where word.count > ending.count + 2 && word.hasSuffix(ending) {
            var stem = String(word.dropLast(ending.count))
            if ending == "ied" { return stem + "y" }
            if ending != "e", stem.count > 3, stem.last == stem.dropLast().last, !"sl".contains(stem.last!) { stem.removeLast() }
            return stem
        }
        return word
    }

    private static func isSameVerbOrNoun(_ a: String, _ b: String) -> Bool {
        stem(a) == stem(b) || baseVerb(a) == baseVerb(b) || a.distance(to: b) <= (min(a.count, b.count) > 4 ? 2 : 1)
    }

    /// Keeps the reason on one line.
    private static func short(_ text: String) -> String { text.count > 24 ? text.prefix(23) + "…" : text }
}
