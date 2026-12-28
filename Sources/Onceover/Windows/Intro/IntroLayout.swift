import CoreGraphics

/// Places of the parts, with y down, as in the mock. Large screens get a larger line.
struct IntroLayout {
    let line: CGRect
    let textTop: CGFloat
    let scale: CGFloat

    init(size: CGSize) {
        scale = min(1.35, max(1, size.height / 1000))
        let width = min(620 * scale, size.width * 0.96), height = min(420 * scale, size.height * 0.5)
        let middle = size.height * 0.39
        line = CGRect(x: (size.width - width) / 2, y: middle - height / 2, width: width, height: height)
        textTop = middle + min(150 * scale, size.height * 0.19)
    }
}

/// The CSS function cubic-bezier(x1, y1, x2, y2).
struct Bezier {
    let x1, y1, x2, y2: Double

    static let grow = Bezier(x1: 0.3, y1: 0, x2: 0.2, y2: 1)
    static let flight = Bezier(x1: 0.6, y1: 0, x2: 0.2, y2: 1)

    func callAsFunction(_ x: Double) -> Double {
        if x <= 0 { return 0 }
        if x >= 1 { return 1 }
        var low = 0.0, high = 1.0
        for _ in 0..<24 {
            let t = (low + high) / 2
            if value(t, x1, x2) < x { low = t } else { high = t }
        }
        return value((low + high) / 2, y1, y2)
    }

    private func value(_ t: Double, _ a: Double, _ b: Double) -> Double {
        let s = 1 - t
        return 3 * s * s * t * a + 3 * s * t * t * b + t * t * t
    }
}
