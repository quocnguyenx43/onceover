import AppKit
import QuartzCore

/// A Metal layer that shows the line. It draws only when it is told to.
final class LineView: NSView {
    private let metal = CAMetalLayer()
    private let renderer: LineRenderer?

    init(renderer: LineRenderer?) {
        self.renderer = renderer
        super.init(frame: .zero)
        wantsLayer = true
        metal.device = renderer?.device
        metal.pixelFormat = .bgra8Unorm
        metal.colorspace = CGColorSpace(name: CGColorSpace.sRGB)
        metal.isOpaque = false
        metal.framebufferOnly = true
        metal.maximumDrawableCount = 3
        layer?.addSublayer(metal)
    }

    required init?(coder: NSCoder) { nil }

    /// The place of the line in this view.
    var area: CGRect = .zero {
        didSet {
            let scale = window?.backingScaleFactor ?? 2
            Self.quietly {
                metal.bounds = CGRect(origin: .zero, size: area.size)
                metal.position = CGPoint(x: area.midX, y: area.midY)
                metal.contentsScale = scale
                metal.drawableSize = CGSize(width: area.width * scale, height: area.height * scale)
            }
        }
    }

    func draw(at time: Double) {
        guard let renderer, area.width > 0, let drawable = metal.nextDrawable() else { return }
        renderer.draw(at: time, into: drawable.texture, scale: metal.contentsScale, present: drawable)
    }

    /// `progress` 0 is the center of the screen, 1 is inside the notch.
    func fly(to point: CGPoint, progress: Double, opacity: Double) {
        let size = 1 + (0.05 - 1) * progress
        Self.quietly {
            metal.position = CGPoint(x: area.midX + (point.x - area.midX) * progress, y: area.midY + (point.y - area.midY) * progress)
            metal.transform = CATransform3DMakeScale(size, size, 1)
            metal.opacity = Float(opacity)
        }
    }

    static func quietly(_ change: () -> Void) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        change()
        CATransaction.commit()
    }
}
