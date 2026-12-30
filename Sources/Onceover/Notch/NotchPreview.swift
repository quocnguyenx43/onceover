import AppKit
import OnceoverCore
import SwiftUI

/// Draws every state to PNG files without a window on the screen, so that anyone can look at them.
@MainActor
enum NotchPreview {
    static func render(to folder: URL) {
        // The preview changes preferences, and must not touch the files of the person.
        let realFolder = Storage.folder
        Storage.folder = FileManager.default.temporaryDirectory.appendingPathComponent("onceover-preview-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: Storage.folder); Storage.folder = realFolder }
        for url in [folder, Storage.folder] { try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true) }
        let state = AppState(history: History(url: Storage.folder.appendingPathComponent("history.sqlite")))
        state.preferences.motion = .less
        state.hasPermission = true

        for (name, notch) in states { save(NotchScene(model: model(state, notch, notchWidth: 185)), CGSize(width: 680, height: 420), "notch-\(name)", folder) }
        for (name, notch) in states.prefix(5) { save(NotchScene(model: model(state, notch, notchWidth: 0)), CGSize(width: 340, height: 60), "pill-\(name)", folder) }
        state.hasPermission = false
        save(NotchScene(model: model(state, .menu, notchWidth: 185)), CGSize(width: 680, height: 460), "notch-menu-no-access", folder)
        save(MarkSheet(), CGSize(width: 760, height: 420), "marks", folder)
        save(ChipView(fix: "I want to discuss") {}.padding(30).background(.white), CGSize(width: 260, height: 94), "chip", folder)
        save(ChipView(fix: "show", wrong: "shwo") {}.padding(30).background(.white), CGSize(width: 260, height: 94), "chip-no-underline", folder)
        for scheme in [ColorScheme.light, .dark] { save(PopoverSheet().environment(\.colorScheme, scheme), CGSize(width: 440, height: 440), "popover-\(scheme)", folder, dark: scheme == .dark) }
        for onDark in [false, true] { save(underlines(onDark: onDark), "underlines-\(onDark ? "dark" : "light")", folder) }
        save(GlowSheet(), CGSize(width: 1200, height: 700), "glow", folder)
        save(DropSheet(), CGSize(width: 700, height: 300), "light", folder)
    }

    private static let states: [(String, NotchState)] = {
        let reason = "After \"look forward to\" use the -ing form", fix = "forward to meeting"
        func practice(_ help: HelpLevel, sent: Bool = false) -> NotchState { .practice(PracticeCard(before: "I look ", fix: fix, after: " you.", reason: reason, help: help, sent: sent)) }
        func retype(_ typed: String, wrong: Bool = false, progress: Double, help: HelpLevel = .copy, inNotch: Bool = false) -> NotchState {
            .retype(RetypeCard(before: inNotch ? "I look " : "", target: fix, typed: typed, after: inNotch ? " you." : "", reason: reason, help: help, wrong: wrong, progress: progress, inNotch: inNotch))
        }
        let items = [PrivateItem(kind: .name, value: "Nguyễn Văn Mẫu", tag: "[NAME_1]"), PrivateItem(kind: .email, value: "mau.nguyen@example.com", tag: "[EMAIL_1]"),
                     PrivateItem(kind: .phone, value: "0900 000 000", tag: "[PHONE_1]"), PrivateItem(kind: .citizenID, value: "000000000000", tag: "[ID_1]")]
        return [
            ("quiet", .quiet), ("off", .off("Off here")), ("thinking", .thinking), ("found", .found(2)), ("note", .note("Fixed", good: true)),
            ("note-long", .note("Select a word first", good: false)),
            ("practice", practice(.copy)), ("practice-hint", practice(.hint)), ("practice-test", practice(.test)), ("practice-sent", practice(.copy, sent: true)),
            ("retype", retype("forward to", progress: 0.55)), ("retype-wrong", retype("forward to mer", wrong: true, progress: 0.72)),
            ("retype-hint", retype("", progress: 0, help: .hint)), ("retype-notch", retype("forward", progress: 0.39, inNotch: true)),
            ("correct", .correct(CorrectCard(text: fix, detail: "Verb tense: 5 of 7 right the first time", nextLevel: nil))),
            ("correct-level", .correct(CorrectCard(text: fix, detail: "Verb tense: 5 of 5 right the first time", nextLevel: .hint))),
            ("tip", .tip(word: "a considerable amount of", example: "It takes a considerable amount of time.")),
            ("milestone", .milestone(Mission(kind: .words, count: 1_000).milestone)),
            ("write", .write(.ask)), ("write-working", .write(.working("xin nghỉ thứ 6, lịch sự, ngắn"))),
            ("write-result", .write(.result("Hi Anna, could I take this Friday off? I'll finish the report before then."))),
            ("write-failed", .write(.failed("Apple Intelligence is off. Turn it on in System Settings, then try again."))),
            ("mask", .mask(items)), ("menu", .menu),
        ]
    }()

    private static func model(_ state: AppState, _ notch: NotchState, notchWidth: CGFloat) -> NotchModel {
        let model = NotchModel(state: state, place: NotchPlace(top: .zero, notchWidth: notchWidth, height: notchWidth == 0 ? 24 : 32))
        model.show(notch)
        if case .mask(let items) = notch { model.chosen.remove(items[2]) }
        return model
    }

    private static func underlines(onDark: Bool) -> NSView {
        let view = NSView(frame: CGRect(x: 0, y: 0, width: 560, height: 120))
        view.wantsLayer = true
        view.layer?.backgroundColor = NSColor(white: onDark ? 0.09 : 1, alpha: 1).cgColor
        let text = NSTextField(labelWithString: "Thank you for teh report. I look forward to meet you.")
        text.font = .systemFont(ofSize: 18)
        text.textColor = onDark ? .white : .black
        text.frame = CGRect(x: 30, y: 50, width: 500, height: 22)
        func rect(_ part: String) -> CGRect {
            let all = text.stringValue as NSString, range = all.range(of: part), font = [NSAttributedString.Key.font: text.font!]
            return CGRect(x: 32 + all.substring(to: range.location).size(withAttributes: font).width, y: 48, width: part.size(withAttributes: font).width, height: 22)
        }
        let lines = UnderlineView(frame: view.bounds, origin: .zero, scale: 2)
        lines.show([
            UnderlineMark(id: "1", rects: [rect("teh")], isTypo: true),
            UnderlineMark(id: "2", rects: [rect("forward to meet")], isTypo: false, isActive: true),
            UnderlineMark(id: "3", rects: [rect("Thank you")], isTypo: false, isAboveTarget: true),
        ], onDark: onDark, lessMotion: true)
        view.addSubview(text)
        view.addSubview(lines)
        return view
    }

    private static func save(_ view: some View, _ size: CGSize, _ name: String, _ folder: URL, dark: Bool = true) {
        let host = NSHostingView(rootView: view)
        host.frame = CGRect(origin: .zero, size: size)
        host.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
        save(host, name, folder)
    }

    /// The window is never shown. SwiftUI needs it, and a moment to measure the content.
    private static func save(_ view: NSView, _ name: String, _ folder: URL) {
        let window = NSWindow(contentRect: view.frame, styleMask: .borderless, backing: .buffered, defer: true)
        window.isReleasedWhenClosed = false
        window.contentView = view
        view.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: .now + 0.15)
        view.layoutSubtreeIfNeeded()
        let size = view.bounds.size
        guard let image = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size.width * 2), pixelsHigh: Int(size.height * 2), bitsPerSample: 8, samplesPerPixel: 4,
                                           hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) else { return }
        image.size = size
        view.cacheDisplay(in: view.bounds, to: image)
        try? image.representation(using: .png, properties: [:])?.write(to: folder.appendingPathComponent(name + ".png"))
    }
}

private struct Backdrop: View {
    var body: some View {
        LinearGradient(stops: [.init(color: NotchTone.hex(0x1d50e7), location: 0), .init(color: NotchTone.hex(0x1d7cfc), location: 0.6), .init(color: NotchTone.hex(0x61b5fe), location: 1)], startPoint: .top, endPoint: .bottom)
    }
}

private struct NotchScene: View {
    let model: NotchModel
    var body: some View {
        // Read here, so that the shadow is drawn again when the content has its real height.
        let _ = model.size
        ZStack(alignment: .top) {
            Backdrop()
            // An offscreen window does not draw a blur, so the shadow comes in as a picture.
            if let shadow = ImageRenderer(content: NotchShadow(model: model).frame(width: 680, height: 460)).cgImage { Image(decorative: shadow, scale: 1).frame(height: 0, alignment: .top) }
            NotchView(model: model)
            // The real notch, a little lighter, to show what it hides.
            if model.place.notchWidth > 0 { UnevenRoundedRectangle(bottomLeadingRadius: 9, bottomTrailingRadius: 9).fill(Color(white: 0.09)).frame(width: model.place.notchWidth, height: model.place.height) }
        }
    }
}

private struct MarkSheet: View {
    private let states: [(String, MarkState)] = [("rest", .rest), ("think", .think), ("found", .found), ("write 0.5", .write(0.5)), ("right", .right), ("off", .off)]
    var body: some View {
        VStack(spacing: 24) {
            row(size: 90, width: 5.5, .line).padding(20).background(NotchTone.hex(0x05070d))
            row(size: 40, width: 7, .single(NotchTone.hex(0x10162a))).padding(20).background(.white)
            row(size: 22, width: 8, .line).padding(20).background(.black)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(white: 0.5))
        .environment(\.lessMotion, true)
    }

    private func row(size: CGFloat, width: CGFloat, _ colors: MarkColors) -> some View {
        HStack(spacing: 24) { ForEach(states, id: \.0) { MarkView(state: $0.1, lineWidth: width, colors: colors).frame(width: size, height: size) } }
    }
}

private struct PopoverSheet: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            MistakeView(card: MistakeCard(title: "the", reason: "Spelling", isTypo: true, mustRetype: false)) { _ in }
            MistakeView(card: MistakeCard(title: "forward to meeting", reason: "After \"look forward to\" use the -ing form", isTypo: false, mustRetype: true)) { _ in }
            MistakeView(card: MistakeCard(title: "a considerable amount of", reason: "This noun has no plural form, so use \"a considerable amount of\" and not \"a considerable number of\"", isTypo: false, mustRetype: false)) { _ in }
        }
        .fixedSize()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.gray.opacity(0.4))
    }
}

private struct GlowSheet: View {
    var body: some View {
        ZStack {
            Color(white: 0.15)
            if let edge = RetypeGlow.picture(GlowEdge(), CGSize(width: 1200, height: 700)) { Image(decorative: edge, scale: 0.25) }
            GlowTop().frame(width: 760, height: 260).position(x: 600, y: -20)
        }
    }
}

private struct DropSheet: View {
    var body: some View {
        Canvas { context, _ in
            for time in [0.2, 0.31, 0.42, 0.58] { DropView.draw(in: &context, from: CGPoint(x: 80, y: 270), to: CGPoint(x: 600, y: 20), at: time) }
        }
        .background(Backdrop())
    }
}
