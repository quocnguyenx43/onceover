import OnceoverCore
import SwiftUI

/// The three lists. A row opens its details below them.
struct StatsLists: View {
    let summary: Summary
    @Binding var openRow: String?
    let practise: (CountedMistake) -> Void
    static let detail = "detail"

    var body: some View {
        let lists = [("Top typos", StatsRow.single(summary.typos)), ("Top grammar", StatsRow.byGroup(summary.grammar)), ("Top phrases", StatsRow.single(summary.phrases))]
        let all = lists.flatMap(\.1), most = all.map(\.count).max() ?? 1
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 22) {
                ForEach(lists, id: \.0) { title, rows in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title).font(.system(size: 15, weight: .semibold)).padding(.bottom, 2)
                        if rows.isEmpty { Text("None in this period.").note() }
                        ForEach(rows) { row in
                            StatsRowView(row: row, share: Double(row.count) / Double(most), isOpen: openRow == row.id) {
                                withAnimation(.calm(0.35)) { openRow = openRow == row.id ? nil : row.id }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            if let row = all.first(where: { $0.id == openRow }) {
                StatsDetail(row: row, practise: practise).id(Self.detail).transition(.opacity)
            }
        }
    }
}

private struct StatsRowView: View {
    let row: StatsRow
    let share: Double
    let isOpen: Bool
    let toggle: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: toggle) {
            VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    // A long phrase gets smaller letters before it is cut.
                    ViewThatFits(in: .horizontal) {
                        Text(row.title)
                        Text(row.title).font(.system(size: 13))
                    }
                    .lineLimit(1)
                    .foregroundStyle(hovering || isOpen ? Tone.blue : Tone.ink)
                    Spacer(minLength: 0)
                    Text(row.count.formatted()).fontWeight(.semibold).monospacedDigit().fixedSize()
                }
                .font(.system(size: 14))
                GeometryReader { space in
                    Capsule().fill(Tone.fill).frame(width: max(4, space.size.width * share))
                }
                .frame(height: 3)
            }
            .padding(.vertical, 6)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .animation(.easeOut(duration: 0.15), value: hovering)
        .help(row.title)
        .accessibilityLabel("\(row.title), \(row.count) times")
        .accessibilityHint(isOpen ? "Hides the details" : "Shows the details")
    }
}

/// What was wrong, the fix, how often and when, for up to three pairs.
private struct StatsDetail: View {
    let row: StatsRow
    let practise: (CountedMistake) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(row.items.prefix(3).enumerated()), id: \.element.id) { index, item in
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(item.wrong) → \(item.fix)").fontWeight(.semibold)
                        Text("\(item.count == 1 ? "Once" : "\(item.count.formatted()) times"). Last time: \(item.last.formatted(.dateTime.day().month().hour().minute())).").note()
                    }
                    Spacer()
                    if index == 0 {
                        Button("Practice this") { practise(item) }.buttonStyle(.pill)
                    } else {
                        Button("Practice this") { practise(item) }.buttonStyle(.quiet)
                    }
                }
            }
        }
        .padding(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 14))
        .background(Tone.side, in: .rect(cornerRadius: 12))
    }
}
