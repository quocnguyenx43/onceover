import OnceoverCore
import SwiftUI

/// Text on the left, buttons on the right.
struct CardRow<Words: View, Buttons: View>: View {
    @ViewBuilder let words: Words
    @ViewBuilder let buttons: Buttons

    var body: some View {
        HStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 0) { words }.frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 8) { buttons }
        }
    }
}

struct PracticeView: View {
    let card: PracticeCard
    let state: AppState

    var body: some View {
        CardRow {
            if card.sent {
                Text("Sent. Type it right once?").notchNote()
                FocusText([.init(text: card.before, color: NotchTone.around), .init(text: card.help == .copy ? card.fix : "____"), .init(text: card.after, color: NotchTone.around)])
            } else {
                FocusText(title)
            }
            Text(note).notchNote()
        } buttons: {
            NotchButton(title: "Later") { state.perform(.later) }
            NotchButton(title: "Retype", key: state.preferences.shortcuts[.jump]?.symbols ?? "", isMain: true) { state.perform(.jump) }
        }
    }

    private var title: String {
        switch card.help {
        case .copy: card.fix
        case .hint: "Starts with \"\(card.fix.prefix(1))\""
        case .test: "There is a mistake here"
        }
    }

    private var note: String {
        guard card.help == .test else { return card.reason }
        return card.sent ? "There is a mistake here." : "Find it and type it again."
    }
}

struct CorrectView: View {
    let card: CorrectCard
    let state: AppState

    var body: some View {
        CardRow {
            FocusText(card.text)
            Text(card.detail).notchNote()
        } buttons: {
            if let level = card.nextLevel {
                NotchButton(title: "Stay here") { state.perform(.close) }
                NotchButton(title: "Try \(level.rawValue.capitalized)", isMain: true) { state.perform(.setHelp(level)) }
            }
        }
    }
}

struct TipView: View {
    let word: String
    let example: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Try your word").notchNote().focusIn()
            FocusText(word)
            Text(example).notchNote().focusIn(delay: 0.1)
        }
    }
}

struct MenuView: View {
    let state: AppState

    var body: some View {
        VStack(spacing: 0) {
            if !state.hasPermission { row("Allow access", .open(.onboarding)) }
            row("Jump to the mistake", .jump, .jump)
            row(state.preferences.practice ? "Turn practice off" : "Turn practice on", .togglePractice, .practice)
            row("Describe and write", .openWrite, .write)
            row("Mask or unmask", .mask, .mask)
            row("Stats", .open(.stats))
            row("Words", .open(.words))
            row("Settings", .open(.settings))
            row(state.isPaused ? "Resume" : "Pause for 1 hour", .pause)
            row("Quit Onceover", .quit)
        }
    }

    private func row(_ title: String, _ action: Action, _ command: Command? = nil) -> some View {
        MenuRow(title: title, key: command.flatMap { state.preferences.shortcuts[$0]?.symbols } ?? "") { state.perform(action) }
    }
}

private struct MenuRow: View {
    let title: String
    let key: String
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                Spacer()
                KeyHint(key: key)
            }
            .font(.system(size: 14))
            .foregroundStyle(hovering ? .white : NotchTone.row)
            .padding(.horizontal, 12)
            .frame(height: 38)
            .background(.white.opacity(hovering ? 0.1 : 0), in: .rect(cornerRadius: 11))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .animation(.easeOut(duration: 0.2), value: hovering)
        .onHover { hovering = $0 }
    }
}
