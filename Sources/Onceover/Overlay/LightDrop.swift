import SwiftUI

/// One point of light goes from a new mistake to the mark, one at a time.
@MainActor
final class LightDrop {
    static let flight = 0.62
    private let state: AppState
    private var panel: OverlayPanel?

    init(state: AppState) { self.state = state }

    /// Points are screen coordinates of AppKit. Returns when the light arrives, or at once with less motion.
    func send(from start: CGPoint, to end: CGPoint) async {
        guard !state.lessMotion, panel == nil, let screen = NSScreen.at(start), NSMouseInRect(end, screen.frame.insetBy(dx: -1, dy: -1), false) else { return }
        let frame = CGRect(x: min(start.x, end.x), y: min(start.y, end.y), width: abs(end.x - start.x), height: abs(end.y - start.y)).insetBy(dx: -20, dy: -20)
        func local(_ point: CGPoint) -> CGPoint { CGPoint(x: point.x - frame.minX, y: frame.maxY - point.y) }
        play(DropView(start: local(start), end: local(end)), in: frame, seconds: Self.flight + 0.1)
        try? await Task.sleep(for: .seconds(Self.flight))
    }

    /// A few slow motes under the mark when the answer is right. Many of them for a milestone.
    func burst(at point: CGPoint, isBig: Bool = false) {
        guard !state.lessMotion, panel == nil else { return }
        let size = isBig ? CGSize(width: 900, height: 420) : CGSize(width: 440, height: 220)
        play(MotesView(count: isBig ? 70 : 14, reach: isBig ? 2.4 : 1), in: CGRect(x: point.x - size.width / 2, y: point.y + 20 - size.height, width: size.width, height: size.height), seconds: isBig ? 2.6 : 1.9)
    }

    private func play(_ view: some View, in frame: CGRect, seconds: Double) {
        let panel = OverlayPanel(frame: frame, level: .light, clickThrough: true)
        panel.setContent(view)
        panel.orderFrontRegardless()
        self.panel = panel
        Task {
            try? await Task.sleep(for: .seconds(seconds))
            panel.orderOut(nil)
            if self.panel === panel { self.panel = nil }
        }
    }
}

struct DropView: View {
    let start: CGPoint
    let end: CGPoint
    @State private var began = Date.now

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, _ in Self.draw(in: &context, from: start, to: end, at: timeline.date.timeIntervalSince(began)) }
        }
    }

    static func draw(in context: inout GraphicsContext, from start: CGPoint, to end: CGPoint, at time: Double) {
        let flight = LightDrop.flight
        let bend = CGPoint(x: start.x + (end.x - start.x) * 0.18, y: start.y + (end.y - start.y) * 0.62)
        func point(_ u: Double) -> CGPoint {
            let v = 1 - u
            return CGPoint(x: v * v * start.x + 2 * v * u * bend.x + u * u * end.x, y: v * v * start.y + 2 * v * u * bend.y + u * u * end.y)
        }
        let head = ease(time / flight), tail = ease((time - 0.11) / flight)
        let shown = min(1, max(0, time / 0.16)) * min(1, max(0, (flight + 0.06 - time) / 0.16))
        for i in 1...24 {
            let k = Double(i) / 24
            var part = Path()
            part.move(to: point(tail + (head - tail) * (k - 1.0 / 24)))
            part.addLine(to: point(tail + (head - tail) * k))
            let color = Color(.sRGB, red: 1, green: (143 + 92 * k) / 255, blue: (115 + 110 * k) / 255, opacity: 0.75 * shown * k * k)
            context.stroke(part, with: .color(color), style: StrokeStyle(lineWidth: 0.4 + 1.9 * k, lineCap: .round))
        }
        let light = point(head), coral = NotchTone.coral
        let glow = Gradient(stops: [.init(color: NotchTone.hex(0xffd6c8).opacity(0.5 * shown), location: 0), .init(color: NotchTone.hex(0xffa087).opacity(0.18 * shown), location: 0.25), .init(color: coral.opacity(0), location: 1)])
        context.fill(circle(light, 15), with: .radialGradient(glow, center: light, startRadius: 0, endRadius: 15))
        context.fill(circle(light, 2.3), with: .color(NotchTone.hex(0xfff6f2).opacity(shown)))
    }

    private static func ease(_ x: Double) -> Double {
        let x = min(1, max(0, x))
        return x < 0.5 ? 4 * x * x * x : 1 - pow(2 - 2 * x, 3) / 2
    }
}

private func circle(_ center: CGPoint, _ radius: Double) -> Path { Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: 2 * radius, height: 2 * radius)) }

private struct MotesView: View {
    private struct Mote {
        let angle = Double.random(in: 0...Double.pi), speed = Double.random(in: 40...170), wait = Double.random(in: 0...0.12)
        let life = Double.random(in: 1...1.8), radius = Double.random(in: 1...2.6), mint = Double.random(in: 0...1)
    }
    let reach: Double
    @State private var motes: [Mote]
    @State private var began = Date.now

    init(count: Int, reach: Double) {
        self.reach = reach
        _motes = State(initialValue: (0..<count).map { _ in Mote() })
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                for mote in motes {
                    let time = timeline.date.timeIntervalSince(began) - mote.wait, age = time / (mote.life * min(1.4, reach))
                    guard time > 0, age < 1 else { continue }
                    // Air slows a mote down: it goes 0.47 s x speed in total.
                    let way = reach * mote.speed * 0.47 * (1 - exp(-time / 0.47))
                    let place = CGPoint(x: size.width / 2 + cos(mote.angle) * way * 1.4, y: 20 + sin(mote.angle) * way + 2.8 * time)
                    context.fill(circle(place, mote.radius * (1 - age / 2)), with: .color(Color.white.mix(with: NotchTone.mint, by: mote.mint).opacity(pow(1 - age, 1.5))))
                }
            }
        }
    }
}
