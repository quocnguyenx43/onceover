import AppKit
import SwiftUI

enum MarkState: Equatable {
    case rest, think, found, right, off
    /// 0 is the wave, 1 is the tick.
    case write(Double)
}

enum MarkColors: Equatable {
    /// Coral, white, mint. Only for dark surfaces: the middle is white.
    case line
    /// One color, for light surfaces and for photos.
    case single(Color)
}

/// Moves the points of the mark with a spring. It runs only while something changes.
@MainActor @Observable
final class MarkMotion {
    struct Frame {
        var points: [CGPoint]
        var stops: [SIMD3<Double>]
        /// 0: a full line. 1: a faint line with a light that runs along it.
        var running = 0.0
        /// Where the light starts, from 0 to 1.
        var light = 0.0
    }

    private(set) var frame: Frame
    @ObservationIgnored private var state: MarkState
    @ObservationIgnored private var speed = [CGVector](repeating: .zero, count: MarkShape.count)
    @ObservationIgnored private var time = 0.0
    @ObservationIgnored private var clock: FrameClock?

    init(_ state: MarkState) {
        self.state = state
        frame = Frame(points: Self.goal(state), stops: Self.stops(state), running: state == .think ? 1 : 0)
    }

    func go(to next: MarkState, still: Bool) {
        state = next
        if still { finish() } else { start() }
    }

    func start() {
        guard clock == nil else { return }
        clock = FrameClock { [weak self] seconds in
            guard let self else { return false }
            let moving = advance(seconds)
            if !moving { clock = nil }
            return moving
        }
    }

    func stop() {
        clock?.stop()
        clock = nil
    }

    private func finish() {
        stop()
        speed = speed.map { _ in .zero }
        frame = Frame(points: Self.goal(state), stops: Self.stops(state))
    }

    /// Returns false when the line is still and nothing is left to do.
    private func advance(_ seconds: Double) -> Bool {
        var next = frame
        let goal = Self.goal(state), step = 1.0 / 120
        var rest = min(seconds, 0.05), far = 0.0
        while rest > 0 {
            let dt = min(step, rest)
            rest -= dt; time += dt; far = 0
            for i in next.points.indices {
                let sway = state == .found ? sin(time * 2.1 - Double(i) * 0.08) * 2 : 0
                let dx = goal[i].x - next.points[i].x, dy = goal[i].y + sway - next.points[i].y
                speed[i].dx += (dx * 110 - speed[i].dx * 20) * dt
                speed[i].dy += (dy * 110 - speed[i].dy * 20) * dt
                next.points[i].x += speed[i].dx * dt
                next.points[i].y += speed[i].dy * dt
                far = max(far, abs(dx) + abs(dy) + (abs(speed[i].dx) + abs(speed[i].dy)) * 0.05)
            }
        }
        let blend = 1 - exp(-seconds * 9), colors = Self.stops(state), running = state == .think ? 1.0 : 0
        for i in 0..<3 { next.stops[i] += (colors[i] - next.stops[i]) * blend }
        next.running += (running - next.running) * blend
        next.light = (next.light + seconds / 1.5).truncatingRemainder(dividingBy: 1)

        let settled = far < 0.08 && abs(running - next.running) < 0.01 && zip(next.stops, colors).allSatisfy { ($0 - $1).max() < 0.01 && ($1 - $0).max() < 0.01 }
        if settled, state != .found, state != .think { finish(); return false }
        frame = next
        return true
    }

    private static func goal(_ state: MarkState) -> [CGPoint] {
        switch state {
        case .rest, .off: MarkShape.rest
        case .think: MarkShape.orbit
        case .found: MarkShape.wave
        case .right: MarkShape.tick
        case .write(let progress): MarkShape.write(progress)
        }
    }

    private static func stops(_ state: MarkState) -> [SIMD3<Double>] {
        let coral = rgb(0xff8f73), white = rgb(0xffffff), mint = rgb(0x8ff0c4), grey = rgb(0x5d6472)
        return switch state {
        case .rest, .think, .write: [coral, white, mint]
        case .found: [coral, rgb(0xffc0ad), coral]
        case .right: [mint, rgb(0xc8f8e2), mint]
        case .off: [grey, grey, grey]
        }
    }

    private static func rgb(_ hex: Int) -> SIMD3<Double> { SIMD3(Double(hex >> 16 & 255), Double(hex >> 8 & 255), Double(hex & 255)) / 255 }
}

/// Calls back before each frame of the screen, until the callback returns false.
@MainActor
final class FrameClock: NSObject {
    private var link: CADisplayLink?
    private var last: CFTimeInterval?
    private let tick: (Double) -> Bool

    init(_ tick: @escaping (Double) -> Bool) {
        self.tick = tick
        super.init()
        link = (NSScreen.main ?? NSScreen.screens.first)?.displayLink(target: self, selector: #selector(frame))
        link?.preferredFrameRateRange = CAFrameRateRange(minimum: 30, maximum: 60, preferred: 60)
        link?.add(to: .main, forMode: .common)
    }

    func stop() {
        link?.invalidate()
        link = nil
    }

    @objc private func frame(_ link: CADisplayLink) {
        let seconds = last.map { link.timestamp - $0 } ?? 1.0 / 60
        last = link.timestamp
        if !tick(seconds) { stop() }
    }
}
