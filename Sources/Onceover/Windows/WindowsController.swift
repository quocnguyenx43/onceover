import AppKit
import SwiftUI

/// Opens the windows, one of each. The app has no Dock icon, except while a window is open.
@MainActor
final class WindowsController: NSObject, NSWindowDelegate {
    /// Where the mark lands when the intro ends, in screen coordinates. Nil means the top center of the screen.
    var notchPoint: () -> CGPoint? = { nil }
    /// Called when the mark has arrived in the notch.
    var introFinished: () -> Void = {}

    private let state: AppState
    private var windows: [AppWindow: NSWindow] = [:]
    private var intro: IntroController?

    init(state: AppState) {
        self.state = state
        super.init()
        NSApp.mainMenu = MainMenu.make(target: self)
    }

    func open(_ window: AppWindow) {
        if window == .intro { return openIntro() }
        let shown = windows[window] ?? make(window)
        windows[window] = shown
        NSApp.setActivationPolicy(.regular)
        if shown.isMiniaturized { shown.deminiaturize(nil) }
        shown.makeKeyAndOrderFront(nil)
        NSApp.activate()
    }

    private func make(_ kind: AppWindow) -> NSWindow {
        let window = Self.window(kind, state: state) { [weak self] in self?.windows[kind]?.close() }
        window.delegate = self
        window.center()
        // This restores the last position, and saves it again after each move.
        if kind != .onboarding { window.setFrameAutosaveName("Onceover \(kind.rawValue)") }
        return window
    }

    /// A window with its content, not shown yet. The preview draws the same one.
    static func window(_ kind: AppWindow, state: AppState, close: @escaping () -> Void) -> NSWindow {
        switch kind {
        case .stats: window("Stats", CGSize(width: 900, height: 640), least: CGSize(width: 760, height: 520), lessMotion: state.lessMotion, StatsView(state: state))
        case .words: window("Words", CGSize(width: 680, height: 520), least: CGSize(width: 560, height: 380), lessMotion: state.lessMotion, WordsView(state: state))
        case .settings: window("Settings", CGSize(width: 820, height: 520), least: CGSize(width: 720, height: 440), lessMotion: state.lessMotion, SettingsView(state: state))
        case .onboarding, .intro: window("", CGSize(width: 470, height: 562), least: nil, lessMotion: state.lessMotion, OnboardingView(state: state, close: close))
        }
    }

    /// `least` is the smallest size. Nil means that the size is fixed.
    static func window(_ title: String, _ size: CGSize, least: CGSize?, lessMotion: Bool = false, _ content: some View) -> NSWindow {
        let style: NSWindow.StyleMask = [.titled, .closable, .miniaturizable, .fullSizeContentView]
        let window = NSWindow(contentRect: CGRect(origin: .zero, size: size), styleMask: least == nil ? style : style.union(.resizable), backing: .buffered, defer: true)
        window.title = title
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.backgroundColor = Tone.windowNS
        window.isReleasedWhenClosed = false
        window.tabbingMode = .disallowed
        let host = NSHostingView(rootView: WindowBody(title: title, content: content).environment(\.lessMotion, lessMotion))
        host.sizingOptions = []
        window.contentView = host
        window.setContentSize(size)
        if let least { window.contentMinSize = least }
        return window
    }

    func windowWillClose(_ notification: Notification) {
        guard let closed = notification.object as? NSWindow else { return }
        windows = windows.filter { $0.value !== closed }
        if windows.isEmpty { NSApp.setActivationPolicy(.accessory) }
    }

    private func openIntro() {
        guard intro == nil else { return }
        let controller = IntroController(lessMotion: state.lessMotion)
        intro = controller
        controller.start(target: notchPoint) { [weak self] in
            guard let self else { return }
            intro = nil
            introFinished()
            if !state.preferences.didOnboard { open(.onboarding) }
        }
    }

    @objc func showSettings() { open(.settings) }
    @objc func showStats() { open(.stats) }
    @objc func showWords() { open(.words) }
    @objc func quit() { state.perform(.quit) }
}

/// The content below the title bar, with the title in the middle as in the mock.
private struct WindowBody<Content: View>: View {
    let title: String
    let content: Content

    var body: some View {
        content
            .font(.system(size: 15))
            .foregroundStyle(Tone.ink)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .top) {
                GeometryReader { space in
                    Text(title).font(.system(size: 13, weight: .semibold)).foregroundStyle(Tone.ink)
                        .frame(width: space.size.width, height: space.safeAreaInsets.top)
                        .offset(y: -space.safeAreaInsets.top)
                        .accessibilityHidden(true)
                }
                .allowsHitTesting(false)
            }
    }
}
