import Foundation

public enum PrivateData {
    /// Private values in reading order. The same value always gets the same tag.
    public static func find(in text: String) -> [PrivateItem] { [] }
    public static func hide(_ items: Set<PrivateItem>, in text: String) -> String { text }
    public static func restore(_ text: String, from items: Set<PrivateItem>) -> String { text }
}
