import OnceoverCore
import SwiftUI
#if canImport(FoundationModels)
import FoundationModels
#endif

struct PrivacyPage: View {
    @Bindable var state: AppState

    var body: some View {
        SettingRow(title: "AI engine", help: Engine.status) { Text("Apple on-device").fontWeight(.semibold) }
        SwitchRow(title: "Keep history", help: "Wrong words, fixes, app and time. It stays on this Mac.", isOn: $state.preferences.keepHistory)
        SwitchRow(title: "Save sentences", help: "Also keeps the full sentence around each mistake.", isOn: $state.preferences.saveSentences)
            .disabled(!state.preferences.keepHistory)
            .opacity(state.preferences.keepHistory ? 1 : 0.5)
        SettingRow(title: state.isPaused ? "Paused until \(state.pausedUntil!.formatted(date: .omitted, time: .shortened))" : "Pause for 1 hour", help: "Stops all reading.", isLast: true) {
            Button(state.isPaused ? "Resume" : "Pause") { state.perform(.pause) }.buttonStyle(.quiet).padding(.trailing, -12)
        }
    }
}

/// The real state of the model on this Mac, in one sentence.
private enum Engine {
    static var status: String {
        #if canImport(FoundationModels)
        switch SystemLanguageModel.default.availability {
        case .available: return "Ready. Your text stays on this Mac."
        case .unavailable(.appleIntelligenceNotEnabled): return "Off. Turn on Apple Intelligence in System Settings to find more mistakes."
        case .unavailable(.modelNotReady): return "macOS is still downloading the model. Try again later."
        case .unavailable(.deviceNotEligible): return "This Mac cannot run it. Typos and common grammar are still checked."
        case .unavailable: return "Not available now. Typos and common grammar are still checked."
        }
        #else
        return "Not available on this version of macOS. Typos and common grammar are still checked."
        #endif
    }
}
