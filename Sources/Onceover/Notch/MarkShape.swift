import SwiftUI

/// The line of the logo as 120 points in a box of 100 x 100. The maths is the same as in design/mock/mark.js.
enum MarkShape {
    static let count = 120

    /// The full logo: a wave, one loop, a tick.
    static let rest = walk(tall: 1.8, slant: 0.1) { s in
        42 - 84 * turn(0, 0.17, s) + 402 * turn(0.09, 0.77, s, softness: 0.32) + 62 * turn(0.63, 1, s)
    }
    static let tick = walk(tall: 1.05, box: 76) { s in -46 + 100 * turn(0.2, 0.46, s) }
    static let wave = even(line { u in CGPoint(x: u * 88, y: -13 * sin(u * .pi * 4)) }, box: 88)
    static let orbit = even(line { u in
        let angle = u * 2 * .pi, k = 1 + pow(sin(angle), 2)
        return CGPoint(x: 44 * cos(angle) / k, y: 52 * sin(angle) * cos(angle) / k)
    }, box: 86)

    /// The wave straightens into the tick while the person types.
    static func write(_ progress: Double) -> [CGPoint] {
        zip(wave, tick).map { CGPoint(x: $0.x + ($1.x - $0.x) * progress, y: $0.y + ($1.y - $0.y) * progress) }
    }

    static func path(_ points: [CGPoint]) -> Path {
        Path { path in
            path.move(to: points[0])
            for i in 1..<(points.count - 1) {
                let a = points[i], b = points[i + 1]
                path.addQuadCurve(to: CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2), control: a)
            }
            path.addLine(to: points[points.count - 1])
        }
    }

    /// A turn at a steady rate with soft starts and ends, so that the curve never jumps.
    private static func turn(_ from: Double, _ to: Double, _ s: Double, softness r: Double = 0.45) -> Double {
        let x = min(1, max(0, (s - from) / (to - from))), k = 1 / (1 - r)
        func f(_ u: Double) -> Double { u < r ? k * (u / 2 - r / (2 * .pi) * sin(.pi * u / r)) : k * (u - r / 2) }
        return x <= 1 - r ? f(x) : 1 - f(1 - x)
    }

    /// Walks along a heading in degrees.
    private static func walk(tall: Double, slant: Double = 0, box: Double = 88, heading: (Double) -> Double) -> [CGPoint] {
        var x = 0.0, y = 0.0, raw = [CGPoint.zero]
        for i in 0..<1200 {
            let h = heading((Double(i) + 0.5) / 1200) * .pi / 180
            x += cos(h); y -= sin(h)
            raw.append(CGPoint(x: x - slant * y * tall, y: y * tall))
        }
        return even(raw, box: box)
    }

    private static func line(_ point: (Double) -> CGPoint) -> [CGPoint] { (0...1200).map { point(Double($0) / 1200) } }

    /// Fits the line in the middle of the box, and spaces the points evenly.
    private static func even(_ raw: [CGPoint], box: Double) -> [CGPoint] {
        let xs = raw.map(\.x), ys = raw.map(\.y)
        let left = xs.min()!, right = xs.max()!, top = ys.min()!, bottom = ys.max()!
        let scale = box / max(right - left, bottom - top)
        let p = raw.map { CGPoint(x: 50 + scale * ($0.x - (left + right) / 2), y: 50 + scale * ($0.y - (top + bottom) / 2)) }
        var lengths = [0.0]
        for i in 1..<p.count { lengths.append(lengths[i - 1] + hypot(p[i].x - p[i - 1].x, p[i].y - p[i - 1].y)) }
        var j = 0
        return (0..<count).map { i in
            let distance = lengths.last! * Double(i) / Double(count - 1)
            while j < lengths.count - 2, lengths[j + 1] < distance { j += 1 }
            let step = lengths[j + 1] - lengths[j], u = step == 0 ? 0 : (distance - lengths[j]) / step
            return CGPoint(x: p[j].x + (p[j + 1].x - p[j].x) * u, y: p[j].y + (p[j + 1].y - p[j].y) * u)
        }
    }
}
