import AppKit
import Observation
import OnceoverCore

/// Puts the notch on the screen, and gives it the keyboard only when the person types in it.
@MainActor
final class NotchController {
    private static let size = CGSize(width: 640, height: 600)
    private let state: AppState
    private let model: NotchModel
    private let panel: NotchPanel
    private let shadow: OverlayPanel
    private let glow: RetypeGlow
    private let light: LightDrop
    private var watcher: Task<Void, Never>?
    private var outsideClicks: Any?
    private var screen = NotchPlace.firstScreen

    /// The app that the person used when the notch took the keyboard.
    private(set) var previousApp: NSRunningApplication?

    init(state: AppState) {
        self.state = state
        model = NotchModel(state: state, place: .on(NotchPlace.firstScreen))
        panel = NotchPanel(frame: .zero, level: .notch, clickThrough: false)
        shadow = OverlayPanel(frame: .zero, level: .notchShadow, clickThrough: true)
        glow = RetypeGlow(state: state)
        light = LightDrop(state: state)
        panel.setContent(NotchView(model: model))
        shadow.setContent(NotchShadow(model: model))
        panel.onKey = { [weak self] in self?.handle($0) ?? false }
        place()
        NotificationCenter.default.addObserver(forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                if !NSScreen.screens.contains(where: { $0 == self.screen }) { self.screen = NotchPlace.firstScreen }
                self.place()
            }
        }
        watcher = Task { [weak self] in
            for await next in Observations({ state.notch }) { self?.change(to: next) }
        }
    }

    func show() {
        shadow.orderFrontRegardless()
        panel.orderFrontRegardless()
    }

    func hide() {
        releaseKeyboard()
        shadow.orderOut(nil)
        panel.orderOut(nil)
    }

    /// Moves to the screen that the person types on.
    func follow(_ next: NSScreen?) {
        guard let next, next != screen else { return }
        screen = next
        place()
    }

    /// The middle of the mark, in screen coordinates of AppKit.
    var markCenter: CGPoint {
        let top = model.place.top, mark = model.markOffset
        return CGPoint(x: top.x + mark.x, y: top.y - mark.y)
    }

    /// Gives the keyboard back to the app below. Call it before you send keys to that app.
    func releaseKeyboard() {
        panel.takesKeyboard = false
        guard panel.isKeyWindow else { return }
        // Only an ordered-out panel gives the key window back to the active app.
        panel.orderOut(nil)
        panel.orderFrontRegardless()
    }

    private func change(to next: NotchState) {
        if next.needsKeyboard { takeKeyboard() } else { releaseKeyboard() }
        let wasShown = model.shown
        let wasCorrect = if case .correct = model.shown { true } else { false }
        model.show(next)
        if case .retype = next, let screen { glow.show(on: screen) } else { glow.hide() }
        if case .correct = next, !wasCorrect { light.burst(at: markCenter) }
        if case .milestone = next, wasShown != next { light.burst(at: markCenter, isBig: true) }
        watchClicks(next.closesOnOutsideClick)
    }

    private func takeKeyboard() {
        guard !panel.takesKeyboard else { return }
        previousApp = NSWorkspace.shared.frontmostApplication
        panel.takesKeyboard = true
        if panel.isVisible { panel.makeKey() }
    }

    private func place() {
        model.place = .on(screen)
        let top = model.place.top
        panel.setFrame(CGRect(x: top.x - Self.size.width / 2, y: top.y - Self.size.height, width: Self.size.width, height: Self.size.height), display: true)
        shadow.setFrame(panel.frame.insetBy(dx: -90, dy: -90).offsetBy(dx: 0, dy: -90), display: true)
    }

    /// A click in another app closes the menu and the boxes that you type in, as for every menu on the Mac.
    private func watchClicks(_ on: Bool) {
        if on, outsideClicks == nil {
            outsideClicks = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
                MainActor.assumeIsolated { 
                    guard let self else { return }
                    if case .retype = self.model.shown { self.state.perform(.undo) } else { self.state.perform(.close) }
                }
            }
        } else if !on, let monitor = outsideClicks {
            NSEvent.removeMonitor(monitor)
            outsideClicks = nil
        }
    }

    /// True if the key is a shortcut of the card, and must not reach the text field.
    private func handle(_ event: NSEvent) -> Bool {
        // Telex and other input methods use Return and Esc themselves while they build a word.
        if (panel.firstResponder as? NSTextView)?.hasMarkedText() == true { return false }
        let flags = event.modifierFlags.intersection([.command, .control, .option, .shift])
        let key = event.charactersIgnoringModifiers?.lowercased() ?? "", isEscape = event.keyCode == 53, isReturn = event.keyCode == 36 || event.keyCode == 76
        switch model.shown {
        case .retype:
            if isEscape { state.perform(.undo); return true }
            if flags.contains(.command), key == "v" { model.pasteBlocked = true; return true }
            return false
        case .write(let card):
            if isEscape { state.perform(.close); return true }
            guard flags.isEmpty, !model.isWorking else { return false }
            if case .result = card, event.keyCode == 48 { state.perform(.insertDraft); return true }
            switch card {
            case .result, .failed:
                if key == "r" { state.perform(.tryAgain) }
                return key == "r"
            case .ask, .working: return false
            }
        case .mask:
            if isEscape { state.perform(.close); return true }
            if isReturn, !model.chosen.isEmpty { state.perform(.hide(model.chosen)) }
            return isReturn
        default: return false
        }
    }
}

/// The only panel that can take the keyboard. It never activates Onceover.
private final class NotchPanel: OverlayPanel {
    var takesKeyboard = false
    var onKey: (NSEvent) -> Bool = { _ in false }

    override var canBecomeKey: Bool { takesKeyboard }

    override func sendEvent(_ event: NSEvent) {
        if event.type == .keyDown, onKey(event) { return }
        super.sendEvent(event)
    }

    /// Command keys come here first, before the menu of the app.
    override func performKeyEquivalent(with event: NSEvent) -> Bool { onKey(event) || super.performKeyEquivalent(with: event) }
}
