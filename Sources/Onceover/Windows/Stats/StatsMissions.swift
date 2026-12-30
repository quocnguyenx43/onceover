import OnceoverCore
import SwiftUI

/// Four goals over all time. The bar fills up to the next step.
struct StatsMissions: View {
    let missions: [Mission]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("Missions").font(.system(size: 15, weight: .semibold))
                Text("All time").note()
            }
            HStack(alignment: .top, spacing: 22) { ForEach(missions, id: \.kind) { MissionView(mission: $0) } }
        }
    }
}

private struct MissionView: View {
    let mission: Mission

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(mission.title).font(.system(size: 14)).lineLimit(1)
            GeometryReader { space in
                ZStack(alignment: .leading) {
                    Capsule().fill(Tone.line)
                    Capsule().fill(mission.next == nil ? Tone.green : Tone.fill).frame(width: mission.count == 0 ? 0 : max(5, space.size.width * mission.progress))
                }
            }
            .frame(height: 5)
            Text(state).note().monospacedDigit().lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(.calm(0.5), value: mission)
        .contentShape(.rect)
        .help(mission.explanation)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(mission.title): \(state). \(mission.explanation)")
    }

    private var state: String { mission.next.map { "\(mission.count.formatted()) of \($0.formatted())" } ?? "\(mission.count.formatted()), all steps done" }
}
