import AppKit
import SwiftUI

/// A transparent panel over all apps, on all spaces and over full-screen apps. It never activates Onceover.
class OverlayPanel: NSPanel {
    /// Set `clickThrough` only for panels that are never clicked. macOS lets clicks through where the others have no pixels.
    init(frame: CGRect, level: NSWindow.Level, clickThrough: Bool) {
        super.init(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        self.level = level
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        isExcludedFromWindowsMenu = true
        animationBehavior = .none
        collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        if clickThrough { ignoresMouseEvents = true }
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
    /// macOS moves windows down below the menu bar. The notch is above it.
    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect { frameRect }

    func setContent(_ view: some View) { contentView = OverlayHost(rootView: AnyView(view)) }
}

/// The first click presses the button, also when another app is active.
final class OverlayHost: NSHostingView<AnyView> {
    required init(rootView: AnyView) {
        super.init(rootView: rootView)
        sizingOptions = []
        safeAreaRegions = []
    }
    @available(*, unavailable) required init?(coder: NSCoder) { fatalError() }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

extension NSWindow.Level {
    static let underlines = NSWindow.Level.floating
    static let hints = NSWindow.Level.popUpMenu
    static let glow = NSWindow.Level(NSWindow.Level.mainMenu.rawValue + 1)
    static let notchShadow = NSWindow.Level(NSWindow.Level.mainMenu.rawValue + 2)
    static let notch = NSWindow.Level(NSWindow.Level.mainMenu.rawValue + 3)
    static let light = NSWindow.Level(NSWindow.Level.mainMenu.rawValue + 4)
}

extension NSScreen {
    static func at(_ point: CGPoint) -> NSScreen? { screens.first { NSMouseInRect(point, $0.frame, false) } }
}
