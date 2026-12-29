import Foundation
import OnceoverCore
import Testing

struct PreferencesTests {
    @Test func survivesSaving() throws {
        var preferences = Preferences()
        preferences.target = nil
        preferences.help = .test
        preferences.apps["com.example.app"] = .off
        preferences.shortcuts[.jump] = Shortcut(code: 40, control: true)
        #expect(try JSONDecoder().decode(Preferences.self, from: JSONEncoder().encode(preferences)) == preferences)
    }

    @Test func keepsOldSettingsWhenANewOneIsMissing() throws {
        let old = Data(#"{"practice": false, "target": 7.5, "unknown": 1, "help": "removed level"}"#.utf8)
        let preferences = try JSONDecoder().decode(Preferences.self, from: old)
        #expect(!preferences.practice)
        #expect(preferences.target == .seven)
        #expect(preferences.help == .copy)
        #expect(preferences.shortcuts == Preferences.defaultShortcuts)
    }

    @Test func aTypoNeverStopsAndTheTargetDecides() {
        func mistake(_ group: MistakeGroup) -> Mistake { Mistake(range: NSRange(), wrong: "a", fix: "b", group: group, reason: "") }
        var preferences = Preferences()
        #expect(!preferences.stops(for: mistake(.typo), in: "com.example.app"))
        #expect(preferences.stops(for: mistake(.articles), in: "com.example.app"))
        #expect(!preferences.stops(for: mistake(.phrasal), in: "com.example.app"))
        #expect(!preferences.stops(for: mistake(.tense), in: "com.apple.Terminal"))
        preferences.target = nil
        #expect(preferences.stops(for: mistake(.phrasal), in: "com.example.app"))
    }
}
