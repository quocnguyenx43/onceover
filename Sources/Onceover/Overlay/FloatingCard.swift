import AppKit
import SwiftUI

/// A small clickable panel beside some text. It never takes the focus.
@MainActor
final class FloatingCard {
    private var panel: OverlayPanel?
    private let state: AppState

    init(state: AppState) { self.state = state }

    var frame: CGRect? { panel.flatMap { $0.isVisible ? $0.frame : nil } }

    /// Below the text, or above it if there is no room.
    func show(_ content: some View, beside rect: CGRect, below: CGFloat, above: CGFloat) {
        let host = OverlayHost(rootView: AnyView(content.environment(\.lessMotion, state.lessMotion).fixedSize()))
        host.sizingOptions = [.intrinsicContentSize]
        let size = host.fittingSize, room = (NSScreen.at(CGPoint(x: rect.midX, y: rect.midY)) ?? NSScreen.main)?.visibleFrame ?? .infinite
        var origin = CGPoint(x: max(room.minX + 6, min(rect.minX, room.maxX - size.width - 6)), y: rect.minY - below - size.height)
        if origin.y < room.minY + 6 { origin.y = rect.maxY + above }

        let isNew = frame == nil, panel = panel ?? OverlayPanel(frame: .zero, level: .hints, clickThrough: false)
        self.panel = panel
        panel.contentView = host
        panel.hasShadow = true
        panel.setFrame(CGRect(origin: origin, size: size), display: true)
        panel.invalidateShadow()
        guard isNew else { return }
        panel.alphaValue = state.lessMotion ? 1 : 0
        panel.orderFrontRegardless()
        guard !state.lessMotion else { return }
        panel.setFrameOrigin(CGPoint(x: origin.x, y: origin.y + 4))
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.3
            context.timingFunction = CAMediaTimingFunction(controlPoints: 0.22, 1, 0.36, 1)
            panel.animator().alphaValue = 1
            panel.animator().setFrame(CGRect(origin: origin, size: size), display: true)
        }
    }

    func hide() { panel?.orderOut(nil) }
}
