import AppKit
import SwiftUI

/// A soft light at the edge of the screen while you retype. The blur is drawn once into small pictures, and only their opacity moves.
@MainActor
final class RetypeGlow {
    private let state: AppState
    private var panel: OverlayPanel?
    private var isShown = false

    init(state: AppState) { self.state = state }

    func show(on screen: NSScreen) {
        guard !isShown else { return }
        isShown = true
        let panel = panel?.frame == screen.frame ? panel! : make(on: screen)
        self.panel = panel
        panel.orderFrontRegardless()
        fade(to: 0.6)
    }

    func hide() {
        guard isShown else { return }
        isShown = false
        fade(to: 0)
    }

    private func fade(to opacity: Float) {
        guard let panel, let layer = panel.contentView?.layer else { return }
        let from = layer.presentation()?.opacity ?? layer.opacity
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        CATransaction.setCompletionBlock { [weak self] in
            MainActor.assumeIsolated { if self?.isShown == false { self?.close() } }
        }
        layer.opacity = opacity
        if !state.lessMotion {
            let animation = CABasicAnimation(keyPath: "opacity")
            animation.fromValue = from
            animation.duration = 0.9
            animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            layer.add(animation, forKey: "fade")
        }
        CATransaction.commit()
    }

    /// The pictures go away with the panel, so the glow uses no memory between two retypes.
    private func close() {
        panel?.orderOut(nil)
        panel = nil
    }

    private func make(on screen: NSScreen) -> OverlayPanel {
        let panel = OverlayPanel(frame: screen.frame, level: .glow, clickThrough: true), size = screen.frame.size
        let view = NSView(frame: CGRect(origin: .zero, size: size)), root = CALayer()
        view.layer = root
        view.wantsLayer = true
        root.opacity = 0
        panel.contentView = view

        let edge = CALayer(), top = CALayer()
        edge.frame = CGRect(origin: .zero, size: size)
        edge.contents = Self.picture(GlowEdge(), size)
        top.frame = CGRect(x: size.width / 2 - 380, y: size.height - 110, width: 760, height: 260)
        top.contents = Self.picture(GlowTop(), top.frame.size)
        root.sublayers = [edge, top]
        if !state.lessMotion {
            let breathe = CABasicAnimation(keyPath: "opacity")
            breathe.fromValue = 1
            breathe.toValue = 0.45
            breathe.duration = 1.2
            breathe.autoreverses = true
            breathe.repeatCount = .infinity
            breathe.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            top.add(breathe, forKey: "breathe")
        }
        return panel
    }

    /// A blur has no small details, so a quarter of the size is enough.
    static func picture(_ view: some View, _ size: CGSize) -> CGImage? {
        let renderer = ImageRenderer(content: view.frame(width: size.width, height: size.height))
        renderer.scale = 0.25
        return renderer.cgImage
    }
}

struct GlowEdge: View {
    var body: some View {
        Rectangle()
            .strokeBorder(.linearGradient(NotchTone.line, startPoint: .leading, endPoint: .trailing), lineWidth: 62)
            .padding(-60)
            .blur(radius: 26)
            .opacity(0.55)
            .clipped()
    }
}

struct GlowTop: View {
    var body: some View {
        let light = Gradient(stops: [.init(color: .white.opacity(0.6), location: 0), .init(color: NotchTone.mint.opacity(0.2), location: 0.55), .init(color: .clear, location: 1)])
        Rectangle().fill(.ellipticalGradient(light, center: .center, startRadiusFraction: 0, endRadiusFraction: 0.5))
    }
}
