import AppKit

/// The blur and the dark light over the real desktop. Both grow from the center.
final class Veil: NSView {
    private let blur = NSVisualEffectView()
    private let shade = CAGradientLayer()
    private let shadeView = NSView()

    init() {
        super.init(frame: .zero)
        blur.material = .fullScreenUI
        blur.blendingMode = .behindWindow
        blur.state = .active
        blur.appearance = NSAppearance(named: .darkAqua)
        shadeView.wantsLayer = true
        shade.type = .radial
        shade.colors = Self.shadeColors
        shade.locations = Self.shadeStops
        shade.startPoint = CGPoint(x: 0.5, y: 0.56)
        shade.endPoint = CGPoint(x: 1.25, y: 1.31)
        shadeView.layer?.addSublayer(shade)
        addSubview(blur)
        addSubview(shadeView)
        progress = 0
    }

    required init?(coder: NSCoder) { nil }

    static let shadeColors = [CGColor(srgbRed: 0.012, green: 0.063, blue: 0.118, alpha: 0.94), CGColor(srgbRed: 0.024, green: 0.165, blue: 0.271, alpha: 0.72), CGColor(srgbRed: 0.016, green: 0.071, blue: 0.133, alpha: 0.4)]
    static let shadeStops: [NSNumber] = [0, 0.45, 1]

    override func layout() {
        super.layout()
        blur.frame = bounds
        shadeView.frame = bounds
        LineView.quietly { shade.frame = bounds }
    }

    /// 0 is the clear desktop, 1 is fully covered.
    var progress: Double = 0 {
        didSet {
            blur.isHidden = progress <= 0
            blur.maskImage = progress >= 1 ? nil : Self.mask(progress)
            // Without this, the last of the blur is a small dark dot.
            blur.alphaValue = min(1, progress * 5)
            LineView.quietly { shade.opacity = Float(progress) }
        }
    }

    /// Less motion: the same end state, without growth from the center.
    func fade(_ amount: Double) {
        blur.isHidden = amount <= 0
        blur.maskImage = nil
        blur.alphaValue = amount
        LineView.quietly { shade.opacity = Float(amount) }
    }

    /// A soft disc that is small on purpose: macOS stretches it over the screen, and one is made for each frame.
    private static func mask(_ progress: Double) -> NSImage {
        let size = CGSize(width: 192, height: 120)
        let edge = progress * 1.1, solid = max(0, edge - 0.45)
        let image = NSImage(size: size, flipped: false) { rect in
            guard let context = NSGraphicsContext.current?.cgContext else { return false }
            let colors = [CGColor(gray: 0, alpha: 1), CGColor(gray: 0, alpha: 1), CGColor(gray: 0, alpha: 0)] as CFArray
            guard let gradient = CGGradient(colorsSpace: nil, colors: colors, locations: [0, solid / max(edge, 0.001), 1]) else { return false }
            // An ellipse with the shape of the screen, a little above the middle.
            context.translateBy(x: rect.width * 0.5, y: rect.height * 0.54)
            context.scaleBy(x: rect.width * 1.2, y: rect.height * 1.2)
            context.drawRadialGradient(gradient, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: max(edge, 0.001), options: [])
            return true
        }
        image.resizingMode = .stretch
        return image
    }
}
