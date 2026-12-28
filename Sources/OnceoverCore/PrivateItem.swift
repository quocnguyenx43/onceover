import Foundation

public enum PrivateKind: String, CaseIterable, Sendable {
    case name = "NAME", email = "EMAIL", phone = "PHONE", citizenID = "ID", card = "CARD", key = "KEY"
    public var title: String {
        switch self {
        case .name: "Name"
        case .email: "Email"
        case .phone: "Phone"
        case .citizenID: "Citizen ID"
        case .card: "Bank card"
        case .key: "API key"
        }
    }
}

/// One private value in a text, and the tag that takes its place: [PHONE_1].
public struct PrivateItem: Hashable, Identifiable, Sendable {
    public var id: String { tag }
    public let kind: PrivateKind
    public let value: String
    public let tag: String
    /// false for names: they are a guess.
    public var isSure: Bool { kind != .name }
    public init(kind: PrivateKind, value: String, tag: String) { self.kind = kind; self.value = value; self.tag = tag }
}
