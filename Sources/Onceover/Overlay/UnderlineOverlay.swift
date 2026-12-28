import AppKit

struct UnderlineMark: Identifiable, Equatable {
    let id: String
    /// Screen coordinates of AppKit, one for each line of text.
    var rects: [CGRect]
    var isTypo: Bool
    var isActive = false
    /// Above the IELTS target: a thin dotted line that does not stop you.
    var isAboveTarget = false
}

/// Wavy lines under the mistakes, on top of the app below. Clicks go through.
@MainActor
final class UnderlineOverlay {
    private let state: AppState
    private var panels: [CGRect: OverlayPanel] = [:]

    init(state: AppState) { self.state = state }

    /// Call it as often as the text moves. A mark with the same `id` moves at once, and a new one draws from left to right.
    func show(_ marks: [UnderlineMark], onDark: Bool) {
        let screens = NSScreen.screens
        for frame in panels.keys where !screens.contains(where: { $0.frame == frame }) { panels.removeValue(forKey: frame)?.orderOut(nil) }
        for screen in screens {
            let here = marks.compactMap { mark -> UnderlineMark? in
                var mark = mark
                mark.rects = mark.rects.filter(screen.frame.intersects)
                return mark.rects.isEmpty ? nil : mark
            }
            if here.isEmpty, panels[screen.frame] == nil { continue }
            let panel = panels[screen.frame] ?? makePanel(on: screen)
            (panel.contentView as? UnderlineView)?.show(here, onDark: onDark, lessMotion: state.lessMotion)
            if !panel.isVisible { panel.orderFrontRegardless() }
        }
    }

    func hide() {
        for panel in panels.values {
            (panel.contentView as? UnderlineView)?.show([], onDark: false, lessMotion: true)
            panel.orderOut(nil)
        }
    }

    private func makePanel(on screen: NSScreen) -> OverlayPanel {
        let panel = OverlayPanel(frame: screen.frame, level: .underlines, clickThrough: true)
        panel.contentView = UnderlineView(frame: CGRect(origin: .zero, size: screen.frame.size), origin: screen.frame.origin, scale: screen.backingScaleFactor)
        panels[screen.frame] = panel
        return panel
    }
}

/// One shape layer for each mark. The window server draws them, so a still underline costs nothing.
final class UnderlineView: NSView {
    private var lines: [String: (mark: UnderlineMark, layer: CAShapeLayer)] = [:]
    private let origin: CGPoint
    private let scale: CGFloat

    init(frame: CGRect, origin: CGPoint, scale: CGFloat) {
        self.origin = origin; self.scale = scale
        super.init(frame: frame)
        wantsLayer = true
    }
    @available(*, unavailable) required init?(coder: NSCoder) { fatalError() }

    func show(_ marks: [UnderlineMark], onDark: Bool, lessMotion: Bool) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        let ids = Set(marks.map(\.id))
        for (id, line) in lines where !ids.contains(id) { line.layer.removeFromSuperlayer(); lines[id] = nil }
        for mark in marks {
            let old = lines[mark.id], layer = old?.layer ?? CAShapeLayer()
            if old?.mark.rects != mark.rects || old?.mark.isAboveTarget != mark.isAboveTarget { layer.path = path(of: mark) }
            layer.strokeColor = Self.color(mark, onDark: onDark)
            layer.lineWidth = mark.isActive ? 2 : 1.5
            layer.lineDashPattern = mark.isAboveTarget ? [0, 3.5] : nil
            layer.opacity = mark.isAboveTarget ? 0.8 : 1
            lines[mark.id] = (mark, layer)
            guard old == nil else { continue }
            layer.fillColor = nil
            layer.lineCap = .round
            layer.lineJoin = .round
            layer.contentsScale = scale
            self.layer?.addSublayer(layer)
            if !lessMotion { draw(layer) }
        }
    }

    private func draw(_ layer: CAShapeLayer) {
        let animation = CABasicAnimation(keyPath: "strokeEnd")
        animation.fromValue = 0
        animation.duration = 0.5
        animation.timingFunction = CAMediaTimingFunction(controlPoints: 0.3, 0, 0.2, 1)
        layer.add(animation, forKey: "draw")
    }

    private func path(of mark: UnderlineMark) -> CGPath {
        let path = CGMutablePath()
        for rect in mark.rects {
            let left = rect.minX - origin.x, right = rect.maxX - origin.x, y = rect.minY - origin.y
            path.move(to: CGPoint(x: left, y: y))
            if mark.isAboveTarget { path.addLine(to: CGPoint(x: right, y: y)); continue }
            var x = left
            while x < right {
                x = min(x + 1, right)
                path.addLine(to: CGPoint(x: x, y: y + 1.5 * sin((x - left) / 10 * 2 * .pi)))
            }
        }
        return path
    }

    static func color(_ mark: UnderlineMark, onDark: Bool) -> CGColor {
        let hex = mark.isTypo ? (onDark ? 0xff8b80 : 0xc92a2a) : (onDark ? 0x7fb0ff : 0x1b4fe0)
        return CGColor(srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: 1)
    }
}
