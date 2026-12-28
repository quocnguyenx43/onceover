import SwiftUI

/// The living logo. `lineWidth` is for a mark that is 100 points wide: 7 is normal, 8 is for small sizes.
struct MarkView: View {
    private let state: MarkState
    private let lineWidth: CGFloat
    private let colors: MarkColors
    @State private var motion: MarkMotion
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.lessMotion) private var lessMotion

    init(state: MarkState, lineWidth: CGFloat = 7, colors: MarkColors = .line) {
        self.state = state; self.lineWidth = lineWidth; self.colors = colors
        _motion = State(initialValue: MarkMotion(state))
    }

    var body: some View {
        let frame = motion.frame
        Canvas { context, size in
            let scale = min(size.width, size.height) / 100
            context.translateBy(x: (size.width - 100 * scale) / 2, y: (size.height - 100 * scale) / 2)
            context.scaleBy(x: scale, y: scale)
            let line = MarkShape.path(frame.points), style = StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)
            var faint = context
            faint.opacity = 1 - 0.78 * frame.running
            faint.stroke(line, with: shading(frame), style: style)
            guard frame.running > 0.01 else { return }
            context.opacity = frame.running
            context.stroke(light(on: line, from: frame.light), with: shading(frame), style: style)
        }
        .aspectRatio(1, contentMode: .fit)
        .onChange(of: state) { motion.go(to: state, still: still) }
        .onChange(of: still) { motion.go(to: state, still: still) }
        .onAppear { if !still { motion.start() } }
        .onDisappear { motion.stop() }
        .accessibilityHidden(true)
    }

    private var still: Bool { reduceMotion || lessMotion }

    private func light(on line: Path, from start: Double) -> Path {
        var part = line.trimmedPath(from: start, to: min(1, start + 0.3))
        if start > 0.7 { part.addPath(line.trimmedPath(from: 0, to: start - 0.7)) }
        return part
    }

    private func shading(_ frame: MarkMotion.Frame) -> GraphicsContext.Shading {
        if case .single(let color) = colors { return .color(color) }
        let stops = zip(frame.stops, [0, 0.48, 1]).map { Gradient.Stop(color: Color(.sRGB, red: $0.x, green: $0.y, blue: $0.z), location: $1) }
        return .linearGradient(Gradient(stops: stops), startPoint: CGPoint(x: 6, y: 0), endPoint: CGPoint(x: 94, y: 0))
    }
}

extension EnvironmentValues {
    /// Show the final state at once. Set it from `AppState.lessMotion`.
    var lessMotion: Bool {
        get { self[LessMotionKey.self] }
        set { self[LessMotionKey.self] = newValue }
    }

    private struct LessMotionKey: EnvironmentKey { static let defaultValue = false }
}
