import Charts
import OnceoverCore
import SwiftUI

/// "Are you making fewer mistakes?" Move the pointer over the line to read one week or month.
struct StatsChart: View {
    /// Weeks or months with writing. The others have no rate, so the line skips them.
    private let points: [RatePoint]
    /// All of them since the first writing, for "last 8 weeks".
    private let span: Int
    private let period: Period
    @State private var pointed: Date?

    init(line: [RatePoint], period: Period) {
        points = line.filter { $0.words > 0 }
        span = line.drop { $0.words == 0 }.count
        self.period = period
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Are you making fewer mistakes?").font(.system(size: 15, weight: .semibold))
            Text(caption).note().monospacedDigit().contentTransition(.opacity).animation(.easeOut(duration: 0.15), value: caption)
            if points.count > 1 { chart } else {
                Text("The line starts after your second \(period == .week ? "week" : "month").").note()
                    .frame(maxWidth: .infinity, minHeight: 120)
            }
        }
    }

    private var chart: some View {
        Chart {
            RuleMark(y: .value("Zero", 0)).foregroundStyle(Tone.line).lineStyle(StrokeStyle(lineWidth: 1))
            ForEach(points, id: \.start) { point in
                LineMark(x: .value("Start", point.start), y: .value("Mistakes per 100 words", point.per100))
                    .foregroundStyle(Tone.blue)
                    .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                PointMark(x: .value("Start", point.start), y: .value("Mistakes per 100 words", point.per100))
                    .foregroundStyle(Tone.blue)
                    .symbolSize(point == marked ? 80 : 28)
                    .annotation(position: .top, spacing: 5) {
                        Text(Self.rate(point.per100)).font(.system(size: 13, weight: point == marked ? .semibold : .regular)).monospacedDigit().foregroundStyle(Tone.ink)
                    }
                    .accessibilityLabel(label(of: point))
                    .accessibilityValue("\(Self.rate(point.per100)) mistakes per 100 words")
            }
        }
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .chartYScale(domain: 0...max(1, points.map(\.per100).max() ?? 1) * 1.3)
        .chartXScale(range: .plotDimension(startPadding: 14, endPadding: 18))
        .chartXSelection(value: $pointed)
        .frame(height: 130)
    }

    private var selected: RatePoint? {
        guard let pointed else { return nil }
        return points.min { abs($0.start.timeIntervalSince(pointed)) < abs($1.start.timeIntervalSince(pointed)) }
    }

    private var marked: RatePoint? { selected ?? points.last }

    private var caption: String {
        if let selected { return "\(label(of: selected)): \(Self.rate(selected.per100)), \(selected.words.formatted()) words" }
        guard points.count > 1 else { return "Per 100 words" }
        return "Per 100 words, last \(span) \(period == .week ? "weeks" : "months")"
    }

    private func label(of point: RatePoint) -> String {
        period == .week ? "Week of \(point.start.formatted(.dateTime.day().month()))" : point.start.formatted(.dateTime.month(.wide).year())
    }

    static func rate(_ value: Double) -> String { value.formatted(.number.precision(.fractionLength(1))) }
}
