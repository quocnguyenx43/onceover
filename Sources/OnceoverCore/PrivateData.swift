import Foundation

public enum PrivateData {
    /// Private values in reading order. The same value always gets the same tag.
    /// `known` has the values that are hidden now. `numbers` has the last number used for each kind, also in older texts:
    /// if two people got [NAME_1], the wrong name could come back.
    public static func find(in text: String, known: Set<PrivateItem> = [], after numbers: [PrivateKind: Int] = [:]) -> [PrivateItem] {
        let string = text as NSString
        var items: [PrivateItem] = [], counts = numbers
        let tags = Dictionary(known.map { ($0.value, $0) }) { first, _ in first }
        for (kind, range) in detect(in: text) {
            let value = string.substring(with: range)
            if items.contains(where: { $0.value == value }) { continue }
            if let item = tags[value] { items.append(item); continue }
            // A text can already have tags in it, for example an AI answer.
            var tag: String
            repeat {
                counts[kind, default: 0] += 1
                tag = "[\(kind.rawValue)_\(counts[kind]!)]"
            } while text.contains(tag) || known.contains { $0.tag == tag }
            items.append(PrivateItem(kind: kind, value: value, tag: tag))
        }
        return items
    }

    /// Every private value in the text, from left to right.
    private static func detect(in text: String) -> [(kind: PrivateKind, range: NSRange)] {
        let string = text as NSString
        var found: [(kind: PrivateKind, range: NSRange)] = []
        // The order matters: a card number must not become a phone number.
        for (kind, pattern) in patterns {
            for range in pattern.ranges(in: text).flatMap({ kind == .card ? cards(in: string, $0, besides: found.map(\.range)) : [$0] }) where isValid(string.substring(with: range), kind) && !found.contains(where: { $0.range.overlaps(range) }) {
                found.append((kind, range))
            }
        }
        for range in names(in: string) where !found.contains(where: { $0.range.overlaps(range) }) { found.append((.name, range)) }
        return found.sorted { $0.range.location < $1.range.location }
    }

    /// Hides the places that `find` saw, and every other place with the same words.
    /// An accent can be stored in two ways. Swift says that both are equal, but a search sees two different texts.
    public static func hide(_ items: Set<PrivateItem>, in text: String) -> String {
        let string = text as NSString, tags = Dictionary(items.map { ($0.value, $0.tag) }) { first, _ in first }
        var places = detect(in: text).compactMap { found in tags[string.substring(with: found.range)].map { (range: found.range, tag: $0) } }
        // The longest first: "Nguyễn Minh Anh" before "Minh".
        for (value, tag) in tags.sorted(by: { ($0.key.count, $0.key) > ($1.key.count, $1.key) }) {
            for form in Set([value, value.precomposedStringWithCanonicalMapping, value.decomposedStringWithCanonicalMapping].map { Array($0.utf16) }) {
                let words = NSRegularExpression.escapedPattern(for: String(decoding: form, as: UTF16.self))
                for range in NSRegularExpression(#"(?<![\p{L}\p{M}\p{N}])"# + words + #"(?![\p{L}\p{M}\p{N}])"#).ranges(in: text) where !places.contains(where: { $0.range.overlaps(range) }) {
                    places.append((range, tag))
                }
            }
        }
        let result = NSMutableString(string: text)
        for place in places.sorted(by: { $0.range.location > $1.range.location }) { result.replaceCharacters(in: place.range, with: place.tag) }
        return result as String
    }

    /// Puts the real values back, in one pass. A tag with two different values stays: a wrong name is worse than no name.
    public static func restore(_ text: String, from items: Set<PrivateItem>) -> String {
        let values = Dictionary(grouping: items, by: \.tag).compactMapValues { Set($0.map(\.value)).count == 1 ? $0[0].value : nil }
        guard !values.isEmpty else { return text }
        let result = NSMutableString(string: text)
        for range in NSRegularExpression(values.keys.map(NSRegularExpression.escapedPattern).joined(separator: "|")).ranges(in: text).reversed() {
            if let value = values[(text as NSString).substring(with: range)] { result.replaceCharacters(in: range, with: value) }
        }
        return result as String
    }

    // MARK: Fixed patterns

    private static let patterns: [(PrivateKind, NSRegularExpression)] = [
        (.key, NSRegularExpression(#"-----BEGIN [A-Z ]*PRIVATE KEY-----[\s\S]*?(?:-----END [A-Z ]*PRIVATE KEY-----|\z)"#)),
        (.key, NSRegularExpression(
            #"(?<![\w-])(?:sk-[\w-]{8,}|[spr]k_(?:live|test)_\w{10,}|gh[opusr]_\w{16,}|github_pat_\w{20,}|glpat-[\w-]{16,}|(?:AKIA|ASIA)[0-9A-Z]{16}|AIza[\w-]{30,}|xox[a-z]-[\w-]{10,}|hf_\w{20,}|npm_\w{20,}|eyJ[\w-]{10,}\.[\w-]{10,}\.[\w-]+)"#)),
        (.email, NSRegularExpression(#"[\p{L}\p{N}._%+-]+@[\p{L}\p{N}-]+(?:\.[\p{L}\p{N}-]+)+"#)),
        (.card, NSRegularExpression(#"(?<![\w+.-])\d(?:[ -]?\d){12,}(?![\w]|[.-]\d)"#)),
        (.citizenID, NSRegularExpression(#"(?<![\w+.-])(?:\d{12}|0\d{2} \d{3} \d{3} \d{3})(?![\w]|[.-]\d)"#)),
        (.phone, NSRegularExpression(#"(?<![\w+.-])(?:(?:\+?84[ .-]?(?:\(0\))?|0)(?:[35789]\d|2\d{1,2})(?:[ .-]?\d){7,8}|\(0\d{2,3}\)(?:[ .-]?\d){7,8}|\+\d{1,3}(?:[ .-]?\(?\d{1,4}\)?){2,5})(?!\w|[.-]\d)"#)),
    ]

    private static func isValid(_ value: String, _ kind: PrivateKind) -> Bool {
        let digits = value.compactMap(\.wholeNumberValue)
        switch kind {
        case .phone: return value.hasPrefix("+") ? (8...15).contains(digits.count) : (10...12).contains(digits.count)
        default: return true
        }
    }

    /// A security code or a date beside a card number looks like more digits of the card, so look at each run of digit groups.
    /// Two runs can pass the check by chance. Then hide both: too much is safer than too little.
    private static func cards(in text: NSString, _ range: NSRange, besides taken: [NSRange]) -> [NSRange] {
        let groups = digitGroups.ranges(in: text.substring(with: range)).map { NSRange(location: $0.location + range.location, length: $0.length) }
        var runs: [NSRange] = []
        for first in groups.indices {
            var count = 0
            for last in groups.indices[first...] {
                count += groups[last].length
                if count > 19 { break }
                if count >= 13 { runs.append(groups[first].union(groups[last])) }
            }
        }
        return runs.filter { run in !taken.contains { $0.overlaps(run) } && passesLuhn(text.substring(with: run).compactMap(\.wholeNumberValue)) }.reduce(into: []) { merged, run in
            if let last = merged.last, last.overlaps(run) { merged[merged.count - 1] = last.union(run) } else { merged.append(run) }
        }
    }
    private static let digitGroups = NSRegularExpression(#"\d+"#)

    /// The check that every bank card number passes. Nine of ten random numbers do not.
    private static func passesLuhn(_ digits: [Int]) -> Bool {
        let sum = digits.reversed().enumerated().reduce(0) { sum, item in
            let value = item.offset % 2 == 1 ? item.element * 2 : item.element
            return sum + (value > 9 ? value - 9 : value)
        }
        return sum % 10 == 0 && Set(digits).count > 1
    }

    // MARK: Vietnamese names

    private static let capitalWords = NSRegularExpression(#"(?<![\p{L}\p{M}\p{N}@#_])\p{Lu}[\p{Ll}\p{M}]*(?: \p{Lu}[\p{Ll}\p{M}]*(?![\p{L}\p{N}]))*"#)
    private static let titleBefore = NSRegularExpression(#"(?<!\p{L})(?:anh|chị|em|cô|chú|bác|thầy|ông|bà|mr\.?|ms\.?|mrs\.?) \z"#, ignoreCase: true)
    private static let familyNames: Set<String> = [
        "nguyen", "tran", "le", "pham", "hoang", "huynh", "phan", "vu", "vo", "dang", "bui", "do", "ho", "ngo", "duong", "ly", "dinh", "trinh", "truong", "doan", "mai", "dao", "luong", "cao", "ta", "to",
    ]
    /// Without accents, these are also English words or parts of other names.
    private static let unsureFamilyNames: Set<String> = ["le", "do", "ho", "ly", "mai", "dao", "cao", "ta", "to", "dang", "vo", "vu"]
    private static let places: Set<String> = [
        "ho chi minh", "ha noi", "da nang", "viet nam", "sai gon", "hai phong", "can tho", "da lat", "nha trang", "hoi an", "phu quoc", "vung tau", "ha long", "quang ninh", "binh duong", "dong nai", "thu duc", "tan binh", "cau giay",
    ]

    /// A guess: a Vietnamese family name with one to four words after it, words with accents, or one word after "anh", "chị", "Ms.".
    private static func names(in text: NSString) -> [NSRange] {
        capitalWords.ranges(in: text as String).compactMap { run in
            var words: [(text: String, range: NSRange)] = [], location = run.location
            for part in text.substring(with: run).components(separatedBy: " ") {
                words.append((part, NSRange(location: location, length: part.utf16.count)))
                location += part.utf16.count + 1
            }
            func range(_ part: ArraySlice<(text: String, range: NSRange)>) -> NSRange? {
                guard let first = part.first, let last = part.last else { return nil }
                let plain = part.map { Vietnamese.withoutAccents($0.text) }.joined(separator: " ")
                return places.contains(plain) ? nil : first.range.union(last.range)
            }
            func syllables(from start: Int) -> ArraySlice<(text: String, range: NSRange)> {
                words[start...].prefix(5).prefix { Vietnamese.isSyllable(Vietnamese.withoutAccents($0.text)) }
            }

            for start in words.indices where familyNames.contains(Vietnamese.withoutAccents(words[start].text)) {
                let name = syllables(from: start), plain = Vietnamese.withoutAccents(words[start].text)
                let isAccented = name.contains { Vietnamese.hasAccent($0.text) }
                if name.count >= (isAccented || !unsureFamilyNames.contains(plain) ? 2 : 3) { return range(name) }
            }
            let before = text.substring(with: NSRange(location: max(0, run.location - 8), length: min(8, run.location)))
            if titleBefore.firstMatch(in: before, range: (before as NSString).all) != nil {
                let name = syllables(from: 0)
                if !name.isEmpty { return range(name) }
            }
            if let start = words.firstIndex(where: { Vietnamese.hasAccent($0.text) }) {
                let name = syllables(from: start)
                if name.count >= 2 { return range(name) }
            }
            return nil
        }
    }
}
