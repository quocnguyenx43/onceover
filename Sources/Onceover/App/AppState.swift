import Observation
import OnceoverCore
import SwiftUI

/// What the notch shows. The coordinator sets it, and the notch only draws it.
enum NotchState: Equatable {
    case quiet
    /// Not available here, or paused. The text is short: "Off here", "Paused".
    case off(String)
    case thinking
    case found(Int)
    /// A short message beside the notch, for example "Fixed". `good` shows the tick.
    case note(String, good: Bool)
    case practice(PracticeCard)
    case retype(RetypeCard)
    case correct(CorrectCard)
    case tip(word: String, example: String)
    /// A new step in a mission.
    case milestone(MilestoneCard)
    case write(WriteCard)
    case mask([PrivateItem])
    case menu
}

/// "forward to meeting" with a reason, and the buttons Later and Retype.
struct PracticeCard: Equatable {
    var before = ""        // grey text around the fix. Only for a message that was already sent
    var fix: String
    var after = ""
    var reason: String
    var help: HelpLevel
    var sent = false       // true: "Sent. Type it right once?"
}

struct RetypeCard: Equatable {
    var before = ""
    var target: String
    var typed: String
    var after = ""
    var reason: String
    var help: HelpLevel
    var wrong: Bool        // the last letter is wrong
    var progress: Double   // 0 to 1
    /// true: the person types in the notch, so the notch shows a text field and takes the keyboard.
    var inNotch: Bool
}

struct CorrectCard: Equatable {
    var text: String
    var detail: String     // Missing "to": 3 of 5 right the first time
    var nextLevel: HelpLevel?
}

struct MilestoneCard: Equatable {
    var title: String      // 1,000 words checked
    var note: String
}

enum WriteCard: Equatable {
    case ask               // a text field: "What do you want to say?"
    case working(String)
    case result(String)
    case failed(String)    // a sentence that says what went wrong and what to do
}

enum AppWindow: String { case stats, words, settings, onboarding, intro }

/// Everything a view can ask for.
enum Action {
    case jump, later, close, undo, togglePractice, pause
    case openWrite, describe(String), tryAgain, insertDraft
    case mask, hide(Set<PrivateItem>)
    case typedInNotch(String)
    case setHelp(HelpLevel)
    case saveSelectionToVocab
    case open(AppWindow)
    case practise(wrong: String, fix: String)   // "Practice this" in Stats
    case quit
}

@MainActor @Observable
final class AppState {
    var preferences: Preferences { didSet { if preferences != oldValue { Storage.save(preferences, as: "preferences"); preferencesChanged(oldValue) } } }
    var words: WordLists { didSet { Storage.save(words, as: "words"); wordsChanged() } }
    var notch: NotchState = .quiet
    var pausedUntil: Date?
    /// Why nothing is checked at this moment: "Off here", "Paused". Nil if it works.
    var offReason: String?
    /// The last step that the person knows about, for each mission. Nil before the first look.
    var missionSteps: [String: Int]? { didSet { Storage.save(missionSteps, as: "missions") } }
    /// Accessibility permission. The coordinator keeps it up to date.
    var hasPermission = false
    let history: History

    @ObservationIgnored var perform: (Action) -> Void = { _ in }
    @ObservationIgnored var preferencesChanged: (Preferences) -> Void = { _ in }
    @ObservationIgnored var wordsChanged: () -> Void = {}

    init(history: History) {
        self.history = history
        preferences = Storage.load("preferences") ?? Preferences()
        words = Storage.load("words") ?? WordLists()
        missionSteps = Storage.load("missions")
    }

    var isPaused: Bool { pausedUntil.map { $0 > .now } ?? false }
    var lessMotion: Bool { preferences.motion == .less || (preferences.motion == .system && NSWorkspace.shared.accessibilityDisplayShouldReduceMotion) }
}
