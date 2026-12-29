import Foundation

public enum PrivateData {
    /// Private values in reading order. The same value always gets the same tag.
    public static func find(in text: String) -> [PrivateItem] {
        let string = text as NSString
        var found: [(kind: PrivateKind, range: NSRange)] = []
        // The order matters: a card number must not become a phone number.
        for (kind, pattern) in patterns {
            for range in pattern.ranges(in: text) where isValid(string.substring(with: range), kind) && !found.contains(where: { $0.range.overlaps(range) }) {
                found.append((kind, range))
            }
        }
        for range in names(in: string) where !found.contains(where: { $0.range.overlaps(range) }) { found.append((.name, range)) }

        var items: [PrivateItem] = [], counts: [PrivateKind: Int] = [:]
        for (kind, range) in found.sorted(by: { $0.range.location < $1.range.location }) {
            let value = string.substring(with: range)
            if items.contains(where: { $0.value == value }) { continue }
            // A text can already have tags in it, for example an AI answer.
            var tag: String
            repeat {
                counts[kind, default: 0] += 1
                tag = "[\(kind.rawValue)_\(counts[kind]!)]"
            } while text.contains(tag)
            items.append(PrivateItem(kind: kind, value: value, tag: tag))
        }
        return items
    }

    public static func hide(_ items: Set<PrivateItem>, in text: String) -> String {
        // The longest first: "Nguyễn Minh Anh" before "Minh".
        let values = items.map(\.value).sorted { ($0.count, $0) > ($1.count, $1) }
        let tags = Dictionary(items.map { ($0.value, $0.tag) }) { first, _ in first }
        return replace(values, in: text, ends: true) { tags[$0] }
    }

    public static func restore(_ text: String, from items: Set<PrivateItem>) -> String {
        let values = Dictionary(items.map { ($0.tag, $0.value) }) { first, _ in first }
        return replace(Array(values.keys), in: text, ends: false) { values[$0] }
    }

    /// Replaces all words in one pass, so that a new text is never replaced again.
    private static func replace(_ words: [String], in text: String, ends: Bool, with new: (String) -> String?) -> String {
        guard !words.isEmpty else { return text }
        let any = "(?:" + words.map(NSRegularExpression.escapedPattern).joined(separator: "|") + ")"
        let regex = NSRegularExpression(ends ? #"(?<![\p{L}\p{M}\p{N}])"# + any + #"(?![\p{L}\p{M}\p{N}])"# : any)
        let result = NSMutableString(string: text)
        for range in regex.ranges(in: text).reversed() {
            if let value = new((text as NSString).substring(with: range)) { result.replaceCharacters(in: range, with: value) }
        }
        return result as String
    }

    // MARK: Fixed patterns

    private static let patterns: [(PrivateKind, NSRegularExpression)] = [
        (.key, NSRegularExpression(#"-----BEGIN [A-Z ]*PRIVATE KEY-----[\s\S]*?(?:-----END [A-Z ]*PRIVATE KEY-----|\z)"#)),
        (.key, NSRegularExpression(
            #"(?<![\w-])(?:sk-[\w-]{8,}|[spr]k_(?:live|test)_\w{10,}|gh[opusr]_\w{16,}|github_pat_\w{20,}|glpat-[\w-]{16,}|(?:AKIA|ASIA)[0-9A-Z]{16}|AIza[\w-]{30,}|xox[a-z]-[\w-]{10,}|hf_\w{20,}|npm_\w{20,}|eyJ[\w-]{10,}\.[\w-]{10,}\.[\w-]+)"#)),
        (.email, NSRegularExpression(#"[\p{L}\p{N}._%+-]+@[\p{L}\p{N}-]+(?:\.[\p{L}\p{N}-]+)+"#)),
        (.card, NSRegularExpression(#"(?<![\w+.-])\d(?:[ -]?\d){12,18}(?![\w]|[.-]\d)"#)),
        (.citizenID, NSRegularExpression(#"(?<![\w+.-])(?:\d{12}|0\d{2} \d{3} \d{3} \d{3})(?![\w]|[.-]\d)"#)),
        (.phone, NSRegularExpression(#"(?<![\w+.-])(?:(?:\+?84[ .-]?(?:\(0\))?|0)(?:[35789]\d|2\d{1,2})(?:[ .-]?\d){7,8}|\(0\d{2,3}\)(?:[ .-]?\d){7,8}|\+\d{1,3}(?:[ .-]?\(?\d{1,4}\)?){2,5})(?!\w|[.-]\d)"#)),
    ]

    private static func isValid(_ value: String, _ kind: PrivateKind) -> Bool {
        let digits = value.compactMap(\.wholeNumberValue)
        switch kind {
        case .card: return passesLuhn(digits)
        case .phone: return value.hasPrefix("+") ? (8...15).contains(digits.count) : (10...12).contains(digits.count)
        default: return true
        }
    }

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
