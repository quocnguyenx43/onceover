import OnceoverCore
import SwiftUI

struct StatsView: View {
    let state: AppState
    @State private var period: Period
    @State private var summary: Summary
    @State private var missions: [Mission]
    @State private var openRow: String?
    @State private var askDelete: Bool

    init(state: AppState, period: Period = .week, openRow: String? = nil, askDelete: Bool = false) {
        self.state = state
        _period = State(initialValue: period)
        _summary = State(initialValue: state.history.summary(period))
        _missions = State(initialValue: state.history.missions())
        _openRow = State(initialValue: openRow)
        _askDelete = State(initialValue: askDelete)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Segments(label: "Period", choices: [(.week, "Week"), (.month, "Month"), (.all, "All time")], selection: $period)
                Spacer()
                Text("Only on this Mac").note()
            }
            .padding(.bottom, 14)
            if summary.words == 0 && summary.mistakes == 0 {
                StatsEmpty(state: state, period: period)
            } else {
                ScrollViewReader { scroller in
                    ScrollView { filled }.scrollBounceBehavior(.basedOnSize)
                        .onChange(of: openRow) { if openRow != nil { withAnimation(.calm(0.35)) { scroller.scrollTo(StatsLists.detail) } } }
                }
                foot
            }
        }
        .padding(EdgeInsets(top: 10, leading: 24, bottom: 18, trailing: 24))
        .onChange(of: period) { openRow = nil; askDelete = false; reload() }
        .task {
            // The person can write in another app while this window is open.
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(10))
                reload()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in reload() }
    }

    private func reload() { summary = state.history.summary(period); missions = state.history.missions() }

    private var filled: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .bottom, spacing: 28) {
                headline.frame(width: 226, alignment: .leading)
                StatsChart(line: summary.line, period: period)
            }
            Hairline().padding(.vertical, 18)
            StatsMissions(missions: missions)
            Hairline().padding(.vertical, 18)
            StatsLists(summary: summary, openRow: $openRow) { state.perform(.practise(wrong: $0.wrong, fix: $0.fix)) }
        }
        .padding(.bottom, 16)
    }

    private var headline: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(StatsChart.rate(summary.per100))
                .font(.system(size: 72, weight: .bold)).tracking(-2.2).monospacedDigit()
                .contentTransition(.numericText(value: summary.per100))
                .animation(.calm(0.5), value: summary.per100)
                .padding(.vertical, -8)
            Text("mistakes per 100 words")
            Text(comparison).note().fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private var comparison: String {
        let words = "\(summary.words.formatted()) \(summary.words == 1 ? "word" : "words") checked"
        let started = summary.line.filter { $0.words > 0 }
        switch period {
        case .week: return (summary.previousPer100.map { "Last week: \(StatsChart.rate($0))\n" } ?? "") + words
        case .month: return (summary.previousPer100.map { "Last month: \(StatsChart.rate($0))\n" } ?? "") + words
        case .all: return (started.count > 1 ? "First month: \(StatsChart.rate(started[0].per100))\n" : "") + words
        }
    }

    private var foot: some View {
        VStack(spacing: 12) {
            Hairline()
            HStack(spacing: 4) {
                if askDelete {
                    Text("Delete every count on this Mac? You cannot undo this.")
                    Spacer()
                    Button("Keep") { askDelete = false }.buttonStyle(.quiet).keyboardShortcut(.cancelAction)
                    Button("Delete everything") { state.history.deleteAll(); state.missionSteps = [:]; askDelete = false; openRow = nil; reload() }.buttonStyle(.pill)
                } else {
                    Text(summary.retyped == 0 ? "Practice: nothing retyped yet" : "Practice: \(summary.retyped.formatted()) retyped, \(summary.rightFirstTime.formatted()) right the first time")
                    Spacer()
                    Button("Delete all history") { askDelete = true }.buttonStyle(.quiet).padding(.trailing, -12)
                }
            }
            .frame(height: 34)
            .animation(.calm(0.3), value: askDelete)
        }
    }
}

/// Nothing to count yet. It says why, and what to do.
private struct StatsEmpty: View {
    let state: AppState
    let period: Period

    var body: some View {
        VStack(spacing: 8) {
            MarkTile(state: .rest).padding(.bottom, 10)
            Text(title).font(.system(size: 22, weight: .semibold)).tracking(-0.4)
            Text(detail).foregroundStyle(Tone.soft).multilineTextAlignment(.center).frame(maxWidth: 380)
            if !state.preferences.keepHistory {
                Button("Open settings") { state.perform(.open(.settings)) }.buttonStyle(.pill).padding(.top, 10)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.bottom, 40)
    }

    private var title: String {
        if !state.preferences.keepHistory { return "History is off" }
        return switch period {
        case .week: "No writing checked this week"
        case .month: "No writing checked this month"
        case .all: "No writing checked yet"
        }
    }

    private var detail: String {
        state.preferences.keepHistory ? "Write a few sentences in any app. Your most common mistakes show up here." : "Turn on Keep history to see which mistakes you make most."
    }
}
