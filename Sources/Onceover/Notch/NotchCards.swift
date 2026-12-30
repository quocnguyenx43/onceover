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
            NotchButton(title: "Retype", key: "tab", isMain: true) { state.perform(.jump) }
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

struct MilestoneView: View {
    let card: MilestoneCard
    let state: AppState

    var body: some View {
        CardRow {
            FocusText(card.title)
            Text(card.note).notchNote()
        } buttons: {
            NotchButton(title: "See stats") { state.perform(.open(.stats)) }
        }
    }
}

/// What you do while you write. Stats, Words, Settings and Quit are in the menu bar.
struct MenuView: View {
    let state: AppState

    var body: some View {
        VStack(spacing: 2) {
            if !state.hasPermission { row("Allow access", MenuIcon.access, .open(.onboarding)) }
            row("Jump to the mistake", MenuIcon.jump, .jump, .jump)
            MenuRow(title: "Practice mode", key: key(.practice), action: { state.perform(.togglePractice) }) { TickBox(isOn: state.preferences.practice).padding(2) }
                .accessibilityValue(state.preferences.practice ? "On" : "Off")
            row("Describe and write", MenuIcon.write, .openWrite, .write)
            row("Mask or unmask", MenuIcon.mask, .mask, .mask)
            row(state.isPaused ? "Resume" : "Pause for 1 hour", state.isPaused ? MenuIcon.resume : MenuIcon.pause, .pause)
        }
    }

    private func key(_ command: Command) -> String { state.preferences.shortcuts[command]?.symbols ?? "" }

    private func row(_ title: String, _ symbol: String, _ action: Action, _ command: Command? = nil) -> some View {
        MenuRow(title: title, key: command.map(key) ?? "", action: { state.perform(action) }) { Image(systemName: symbol).font(.system(size: 13, weight: .medium)) }
    }
}

private struct MenuRow<Icon: View>: View {
    let title: String
    let key: String
    let action: () -> Void
    @ViewBuilder let icon: Icon
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                icon.foregroundStyle(hovering ? .white : NotchTone.soft).frame(width: 22, height: 22)
                Text(title)
                Spacer()
                KeyHint(key: key)
            }
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(hovering ? .white : NotchTone.row)
            .padding(.horizontal, 12)
            .frame(height: 36)
            .background(.white.opacity(hovering ? 0.1 : 0), in: .rect(cornerRadius: 11))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .animation(.easeOut(duration: 0.2), value: hovering)
        .onHover { hovering = $0 }
    }
}
