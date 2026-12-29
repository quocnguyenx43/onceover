import Foundation

enum Vietnamese {
    /// Parts of the text (between punctuation marks) that are Vietnamese, with or without accents.
    static func parts(of text: String) -> [NSRange] {
        let string = text as NSString
        return part.ranges(in: text).filter { isVietnamese(words(in: string.substring(with: $0))) }
    }

    /// True if the word can be one Vietnamese syllable without accents: "nhieu", "Thanh", "xong".
    static func isSyllable(_ word: String) -> Bool {
        syllable.firstMatch(in: word, options: .anchored, range: (word as NSString).all) != nil
    }

    static func hasAccent(_ word: String) -> Bool {
        let word = word.precomposedStringWithCanonicalMapping.lowercased()
        return word.contains(where: accents.contains) && !loanwords.contains(word)
    }

    static func withoutAccents(_ word: String) -> String {
        word.lowercased().replacingOccurrences(of: "đ", with: "d").folding(options: .diacriticInsensitive, locale: nil)
    }

    private static func words(in text: String) -> [String] {
        word.ranges(in: text).map { (text as NSString).substring(with: $0) }
    }

    private static func isVietnamese(_ words: [String]) -> Bool {
        let accented = words.filter(hasAccent)
        // A name in an English sentence is not a Vietnamese part: "I met Nguyễn yesterday".
        if accented.contains(where: { !$0.startsWithCapital }) || (!accented.isEmpty && accented.count * 2 >= words.count) { return true }
        // Without accents, one word is not enough proof: "can", "on" and "the" also look like syllables.
        let plain = words.map { $0.lowercased() }.filter { $0 != "ok" }
        let common = plain.filter(commonWords.contains).count
        let syllables = plain.filter(isSyllable).count
        return plain.count >= 2 && (common >= 2 && syllables * 10 >= plain.count * 6 || common >= 1 && syllables * 10 >= plain.count * 8)
    }

    private static let part = NSRegularExpression(#"[^,.!?;:()\n]+"#)
    private static let word = NSRegularExpression(#"[\p{L}\p{M}]+(?:['’][\p{L}]+)*"#)
    private static let syllable = NSRegularExpression(
        "(?:ngh|ng|nh|ch|gh|gi|kh|ph|qu|th|tr|[bcdghklmnpqrstvx])?"
            + "(?:uy(?:en|et|nh|ch|a|n|t|u)|(?:ie|ye|uo|oa)(?:ch|nh|ng|[cimnoptuy])|u(?:enh|ech|ang|an|at|ay|ou)|oe[not]?|oo[cn]g?|uo|"
            + "[aeiouy](?:ch|nh|ng|[cmnpt])|a[iouy]|e[ou]|i[aeu]|o[aei]|u[aeiuy]|[aeiouy])\\z",
        ignoreCase: true)

    private static let accents = Set("ăâđêôơưàảãáạằẳẵắặầẩẫấậèẻẽéẹềểễếệìỉĩíịòỏõóọồổỗốộờởỡớợùủũúụừửữứựỳỷỹýỵ")
    private static let loanwords: Set<String> = [
        "à", "café", "cafés", "résumé", "résumés", "cliché", "clichés", "fiancé", "fiancée", "déjà", "crème", "entrée", "sauté", "décor",
        "protégé", "exposé", "crêpe", "crêpes", "rôle", "château", "pâté", "touché", "matinée", "soufflé", "voilà", "séance", "né", "née", "pokémon",
    ]
    /// Very common words that are not English words.
    private static let commonWords: Set<String> = [
        "khong", "ko", "duoc", "dc", "anh", "em", "nhe", "nha", "toi", "minh", "oi", "roi", "lam", "gui", "chua", "nay", "mai", "viec", "cong", "cua",
        "voi", "neu", "thi", "ngay", "tuan", "gio", "chieu", "hom", "nguoi", "biet", "hieu", "xin", "chao", "vang", "nhieu", "nghi", "hoc", "xong",
        "cung", "dang", "gi", "vay", "nua", "luon", "het", "trong", "ngoai", "truoc", "nhung", "rat", "muon", "phai", "giup", "nhau", "uong", "khoe",
        "duoi", "tren", "cuoi", "dau", "khi", "nhu", "vui", "xem", "mua", "tien", "nghe", "noi", "hoi", "thoi", "tot", "dep", "chieu", "tham",
    ]
}
