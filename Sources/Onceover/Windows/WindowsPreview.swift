import AppKit
import OnceoverCore
import SwiftUI

/// Draws every window, page and state to PNG files without showing them. For developers: `Onceover --preview <folder>`.
enum WindowsPreview {
    @MainActor static func render(to folder: URL) {
        let realFolder = Storage.folder
        defer { Storage.folder = realFolder }
        // Nothing here may touch the real settings.
        Storage.folder = FileManager.default.temporaryDirectory.appendingPathComponent("onceover-preview-\(UUID().uuidString)")
        try? FileManager.default.createDirectory(at: Storage.folder, withIntermediateDirectories: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: Storage.folder) }

        // The empty one comes first: both use the same folder.
        let empty = PreviewSample.empty(), full = PreviewSample.filled()
        for (look, name) in [("light", NSAppearance.Name.aqua), ("dark", .darkAqua)] {
            let appearance = NSAppearance(named: name)!
            func save(_ file: String, _ window: NSWindow) { snapshot(window, appearance, to: folder.appendingPathComponent("\(file)-\(look).png")) }

            for period in Period.allCases { save("stats-\(period.rawValue)", stats(StatsView(state: full, period: period))) }
            save("stats-open-row", stats(StatsView(state: full, openRow: MistakeGroup.tense.rawValue)))
            save("stats-delete", stats(StatsView(state: full, askDelete: true)))
            save("stats-empty", stats(StatsView(state: empty)))
            save("words-vocab", words(WordsView(state: full)))
            save("words-vocab-edit", words(WordsView(state: full, editing: "carry out")))
            save("words-vocab-empty", words(WordsView(state: empty)))
            save("words-dictionary", words(WordsView(state: full, tab: .dictionary)))
            save("words-dictionary-empty", words(WordsView(state: empty, tab: .dictionary)))
            for page in SettingsPage.allCases { save("settings-\(page.rawValue.lowercased())", settings(SettingsView(state: full, page: page, apps: PreviewSample.apps))) }
            save("settings-no-permission", settings(SettingsView(state: empty)))
            for step in OnboardingView.Step.allCases { save("onboarding-\(step.rawValue + 1)", onboarding(OnboardingView(state: empty, step: step) {})) }
            save("onboarding-1-help", onboarding(OnboardingView(state: empty, step: .permission, asked: true) {}))
        }
        IntroPreview.render(to: folder)
    }

    @MainActor private static func stats(_ view: StatsView) -> NSWindow { WindowsController.window("Stats", CGSize(width: 900, height: 640), least: .zero, view) }
    @MainActor private static func words(_ view: WordsView) -> NSWindow { WindowsController.window("Words", CGSize(width: 680, height: 520), least: .zero, view) }
    @MainActor private static func settings(_ view: SettingsView) -> NSWindow { WindowsController.window("Settings", CGSize(width: 820, height: 520), least: .zero, view) }
    @MainActor private static func onboarding(_ view: OnboardingView) -> NSWindow { WindowsController.window("", CGSize(width: 470, height: 562), least: nil, view) }

    @MainActor private static func snapshot(_ window: NSWindow, _ appearance: NSAppearance, to file: URL) {
        window.appearance = appearance
        guard let frame = window.contentView?.superview else { return }
        settle(frame)
        write(picture(of: frame), to: file)
        window.close()
    }

    /// SwiftUI needs a few turns of the run loop before its first picture is complete.
    @MainActor static func settle(_ view: NSView) {
        for _ in 0..<6 {
            view.layoutSubtreeIfNeeded()
            RunLoop.main.run(until: .now + 0.03)
        }
    }

    @MainActor static func picture(of view: NSView) -> NSBitmapImageRep {
        let size = view.bounds.size
        let picture = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size.width * 2), pixelsHigh: Int(size.height * 2), bitsPerSample: 8, samplesPerPixel: 4,
                                       hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        picture.size = size
        view.cacheDisplay(in: view.bounds, to: picture)
        return picture
    }

    static func write(_ picture: NSBitmapImageRep, to file: URL) {
        try? picture.representation(using: .png, properties: [:])?.write(to: file)
    }
}

/// Invented data. It is only for the pictures.
@MainActor
enum PreviewSample {
    static func empty() -> AppState { AppState(history: History(url: newFile())) }

    static func filled() -> AppState {
        let state = AppState(history: History(url: newFile()))
        fill(state.history)
        state.hasPermission = true
        state.words.addToDictionary("Lumin\nkubectl\nngrok")
        state.words.vocab = [
            word("a considerable amount of", "a large quantity of", "It takes a considerable amount of time.", uses: 1),
            word("carry out", "do or complete a task", "We will carry out the test on Monday.", uses: 2),
            word("in the long run", "over a long period", "It saves money in the long run.", uses: 3),
        ]
        return state
    }

    static var apps: [AppEntry] {
        ["com.apple.mail", "com.apple.Notes", "com.apple.Safari", "com.apple.Terminal", "com.apple.TextEdit"].compactMap { AppEntry(id: $0) }
    }

    private static func newFile() -> URL { Storage.folder.appendingPathComponent("\(UUID().uuidString).sqlite") }

    private static func word(_ text: String, _ meaning: String, _ example: String, uses: Int) -> VocabWord {
        var word = VocabWord(word: text, meaning: meaning, example: example)
        word.uses = uses
        return word
    }

    private static func fill(_ history: History) {
        // The newest week comes first. Each week adds to its month as well.
        let rates = [3.6, 4.4, 4.7, 4.9, 5.2, 5.9, 5.8, 6.1, 6.0, 6.4, 6.3, 6.9, 7.0, 7.2, 7.1, 7.6, 7.4, 7.9]
        let kinds: [(String, String, MistakeGroup, Int)] = [
            ("teh", "the", .typo, 9), ("recieve", "receive", .typo, 4), ("wich", "which", .typo, 3),
            ("want discuss", "want to discuss", .missingTo, 9), ("need finish", "need to finish", .missingTo, 2), ("has went", "went", .tense, 6), ("did not sent", "did not send", .tense, 2), ("a hour", "an hour", .articles, 5),
            ("forward to meet", "forward to meeting", .phrasal, 4), ("depend of", "depend on", .phrasal, 3), ("discuss about", "discuss", .phrasal, 2),
        ]
        let total = kinds.reduce(0) { $0 + $1.3 }
        for (week, rate) in rates.enumerated() {
            let date = Date.now.addingTimeInterval(Double(-week * 7 * 86_400) - 600), count = Int((rate * 13.8).rounded())
            history.addWords(1_380, at: date)
            for index in 0..<count {
                // Walk through the kinds in proportion to how common they are.
                var place = index * total / count, kind = kinds[0]
                for item in kinds { if place < item.3 { kind = item; break }; place -= item.3 }
                let mistake = Mistake(range: NSRange(location: 0, length: 0), wrong: kind.0, fix: kind.1, group: kind.2, reason: "")
                history.add(mistake, app: "com.apple.mail", sentence: nil, at: date.addingTimeInterval(Double(-index)))
            }
            for index in 0..<14 { history.addRetype(group: .tense, rightFirstTime: index < 11 - week / 3, at: date) }
        }
    }
}
