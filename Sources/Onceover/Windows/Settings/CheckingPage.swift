import OnceoverCore
import SwiftUI

struct CheckingPage: View {
    @Bindable var state: AppState

    var body: some View {
        if !state.hasPermission {
            SettingRow(title: "Onceover cannot read your text yet", help: "Turn it on in System Settings > Privacy & Security > Accessibility.") {
                Button("Open System Settings") { Permission.openSettings() }.buttonStyle(.pill)
            }
        }
        SwitchRow(title: "Check my writing", isOn: $state.preferences.checking)
        Group {
            SwitchRow(title: "Typos", help: "Red underline", isOn: $state.preferences.typos)
            SwitchRow(title: "Grammar", help: "Blue underline", isLast: true, isOn: $state.preferences.grammar)
        }
        .disabled(!state.preferences.checking)
        .opacity(state.preferences.checking ? 1 : 0.5)
    }
}

struct PracticePage: View {
    @Bindable var state: AppState

    var body: some View {
        SwitchRow(title: "Practice mode", help: "You retype the mistake. Tab does not fix it for you.", isOn: $state.preferences.practice)
        Group {
            PickRow(title: "When to stop me", choices: [(.now, "Right away"), (.sentenceEnd, "End of sentence"), (.jump, "When I press Jump")], selection: $state.preferences.stopMoment)
            PickRow(title: "Help", help: help, choices: [(.copy, "Copy"), (.hint, "Hint"), (.test, "Test")], selection: $state.preferences.help)
            PickRow(title: "IELTS target", help: "\(Self.meaning(of: state.preferences.target)) A difficulty level, not a score.", isLast: true,
                    choices: [(nil, "No target"), (.five, "5.5"), (.six, "6.5"), (.seven, "7.5")], selection: $state.preferences.target)
        }
        .disabled(!state.preferences.practice)
        .opacity(state.preferences.practice ? 1 : 0.5)
    }

    private var help: String {
        switch state.preferences.help {
        case .copy: "Shows the answer, and you type it."
        case .hint: "Shows the first letter and the rule."
        case .test: "Only says that it is wrong."
        }
    }

    static func meaning(of target: Band?) -> String {
        switch target {
        case nil: "Stops you for every grammar mistake."
        case .five: "Verb tense, agreement and missing \"to\"."
        case .six: "Adds articles, prepositions and plurals."
        case .seven: "Adds phrasal verbs, collocations and word choice."
        }
    }
}
