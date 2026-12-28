import Foundation

/// Small JSON files in ~/Library/Application Support/Onceover. Only this user can read them.
public enum Storage {
    public static var folder: URL = {
        let base = ProcessInfo.processInfo.environment["ONCEOVER_HOME"].map { URL(fileURLWithPath: $0) }
            ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("Onceover")
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        return base
    }()

    public static func save<T: Encodable>(_ value: T, as name: String) {
        let encoder = JSONEncoder(); encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(value) else { return }
        try? data.write(to: folder.appendingPathComponent(name + ".json"), options: .atomic)
    }

    public static func load<T: Decodable>(_ name: String) -> T? {
        (try? Data(contentsOf: folder.appendingPathComponent(name + ".json"))).flatMap { try? JSONDecoder().decode(T.self, from: $0) }
    }
}
