import AppKit
import QuartzCore
import SwiftUI

/// The first launch: no window. The real desktop goes out of focus, and the mark floats in front of it as a line of light.
@MainActor
final class IntroController {
    private enum Phase { case enter, leave }

    private let lessMotion: Bool
    private let stage = IntroStage()
    private var panel: IntroPanel?
    private var veil = Veil()
    private var line: LineView?
    private var link: CADisplayLink?
    private var phase = Phase.enter
    private var phaseStart = 0.0
    private var clock = 0.0
    private var lastFrame = 0.0
    private var grown = 0.0
    private var grownWhenLeaving = 1.0
    private var target: () -> CGPoint? = { nil }
    private var done: () -> Void = {}

    init(lessMotion: Bool) { self.lessMotion = lessMotion }

    /// Covers the main screen. `target` is the place in the notch, in screen coordinates. `done` runs when the mark has arrived there.
    func start(target: @escaping () -> CGPoint?, done: @escaping () -> Void) {
        guard let screen = NSScreen.main else { return done() }
        show(in: screen.frame, target: target, done: done)
    }

    func show(in frame: CGRect, target: @escaping () -> CGPoint?, done: @escaping () -> Void) {
        self.target = target
        self.done = done
        let panel = IntroPanel(frame: frame), root = NSView(frame: CGRect(origin: .zero, size: frame.size))
        let line = LineView(renderer: LineRenderer(mark: MarkShape.rest))
        let text = NSHostingView(rootView: IntroText(stage: stage, lessMotion: lessMotion, start: { [weak self] in self?.leave() }, skip: { [weak self] in self?.leave() }))
        text.sizingOptions = []
        panel.contentView = root
        for view in [veil, line, text] {
            view.frame = root.bounds
            root.addSubview(view)
        }
        let area = IntroLayout(size: frame.size).line
        line.area = CGRect(x: area.minX, y: frame.height - area.maxY, width: area.width, height: area.height)
        if lessMotion { line.draw(at: LineRenderer.still); line.alphaValue = 0 }
        self.panel = panel
        self.line = line
        panel.makeKeyAndOrderFront(nil)

        let link = root.displayLink(target: self, selector: #selector(tick))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 30, maximum: 60, preferred: 60)
        link.add(to: .main, forMode: .common)
        self.link = link
        phaseStart = CACurrentMediaTime()
        lastFrame = phaseStart
    }

    private func leave() {
        guard phase == .enter, panel != nil else { return }
        phase = .leave
        phaseStart = CACurrentMediaTime()
        grownWhenLeaving = grown
        stage.isLeaving = true
        panel?.ignoresMouseEvents = true
        link?.isPaused = false
    }

    @objc private func tick(_ link: CADisplayLink) {
        let now = CACurrentMediaTime(), time = now - phaseStart
        // A long stop, such as sleep, must not make the line jump.
        clock += min(0.05, now - lastFrame)
        lastFrame = now
        switch phase {
        case .enter: enter(time)
        case .leave: goAway(time)
        }
    }

    private func enter(_ time: Double) {
        stage.showSkip = stage.showSkip || time > 0.3
        stage.showText = stage.showText || time > (lessMotion ? 0.2 : 1.7)
        if lessMotion {
            grown = min(1, time / 0.4)
            veil.fade(grown)
            line?.alphaValue = grown
            // Nothing moves from here, so nothing is drawn.
            if time > 1 { link?.isPaused = true }
        } else {
            if grown < 1 {
                grown = Bezier.grow(time / 1.7)
                veil.progress = grown
            }
            line?.draw(at: clock)
        }
    }

    private func goAway(_ time: Double) {
        if lessMotion {
            let left = grownWhenLeaving * (1 - min(1, time / 0.3))
            veil.fade(left)
            line?.alphaValue = left
            if time >= 0.3 { finish() }
            return
        }
        veil.progress = grownWhenLeaving * (1 - Bezier.grow(time / 0.9))
        if let line, let panel {
            let screenPoint = target() ?? CGPoint(x: panel.frame.midX, y: panel.frame.maxY - 16)
            let point = CGPoint(x: screenPoint.x - panel.frame.minX, y: screenPoint.y - panel.frame.minY)
            line.fly(to: point, progress: Bezier.flight(time / 0.95), opacity: 1 - min(1, max(0, (time - 0.65) / 0.3)))
            line.draw(at: clock)
        }
        if time >= 0.95 { finish() }
    }

    private func finish() {
        link?.invalidate()
        link = nil
        panel?.orderOut(nil)
        panel = nil
        line = nil
        done()
        done = {}
    }
}

/// Covers the screen without a window frame. It takes the keyboard, so Esc and Return work, and the app in front stays active.
private final class IntroPanel: NSPanel {
    init(frame: CGRect) {
        super.init(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        animationBehavior = .none
        // Above the menu bar and its icons, below the notch.
        level = .statusBar
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        setAccessibilityLabel("Welcome to Onceover")
    }

    override var canBecomeKey: Bool { true }
    /// macOS moves windows below the menu bar. This one covers it.
    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect { frameRect }
}
