import AppKit
import OnceoverCore

/// Connects the keyboard, the text field of the other app, the checkers and the screen.
@MainActor
final class Coordinator {
    let state: AppState
    let notch: NotchController
    let windows: WindowsController
    private let statusMenu: StatusMenu
    let model = ModelChecker()
    private let underlines: UnderlineOverlay, chip: HintChip, popover: MistakePopover, drop: LightDrop
    private(set) lazy var keys = KeyTap { event in Task { @MainActor [weak self] in self?.receive(event) } }

    // The field that the person writes in, and what we know about it
    var field: FocusedField?
    var snapshot: FocusedField.Snapshot?
    private var fieldFrame: CGRect?
    private(set) var marks: [Mistake] = []
    private var rects: [String: [CGRect]] = [:]
    private var active: Mistake?
    private var hintEnds = Date.distantPast
    private var known: Set<String> = [], offered: Set<String> = [], recorded: Set<String> = [], countedSentences: Set<String> = []
    private var fromModel: [String: [Mistake]] = [:]
    private var ignored: Set<String> = Storage.load("ignored") ?? [] { didSet { Storage.save(ignored, as: "ignored") } }

    /// Grows with each key press. Work that started for an older number is thrown away.
    private var edit = 0
    private var lastKeyWasLetter = false
    private var quickCheck: Task<Void, Never>?, slowCheck: Task<Void, Never>?, closing: Task<Void, Never>?, hintTimer: Task<Void, Never>?, hover: Task<Void, Never>?
    private var undo: (range: NSRange, old: String, new: String, key: String)?
    private var mouse: Any?

    // Owned by the extensions
    var retype: RetypeRun?
    var sentMistake: SentMistake?
    var draft: DraftRequest?
    var hidden = HiddenValues()
    var maskTarget: (FocusedField, FocusedField.Snapshot, String?)?
    var lastWordSentence = ""
    /// Waits here until the notch is free.
    var milestone: MilestoneCard?

    init(state: AppState) {
        self.state = state
        notch = NotchController(state: state)
        windows = WindowsController(state: state)
        statusMenu = StatusMenu(state: state)
        underlines = UnderlineOverlay(state: state); chip = HintChip(state: state); popover = MistakePopover(state: state); drop = LightDrop(state: state)
    }

    func start() {
        state.perform = { [weak self] in self?.perform($0) }
        state.preferencesChanged = { [weak self] _ in self?.settingsChanged() }
        state.wordsChanged = { [weak self] in self?.recheck() }
        ShortcutRecorder.recordingChanged = { [weak self] in self?.arm() }
        windows.notchPoint = { [notch] in notch.markCenter }
        windows.introFinished = { [weak self] in self?.set(.note("Ready", good: true), close: 1.6) }
        notch.show()
        // The first check loads the dictionary. Do it before the first word.
        Task.detached(priority: .utility) { _ = FastChecker.check("Hello") }
        watchPermission()
        let center = NSWorkspace.shared.notificationCenter
        center.addObserver(forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main) { [weak self] note in
            let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            MainActor.assumeIsolated { self?.switched(to: app) }
        }
        center.addObserver(forName: NSWorkspace.activeSpaceDidChangeNotification, object: nil, queue: .main) { [weak self] _ in MainActor.assumeIsolated { self?.clear() } }
        mouse = NSEvent.addGlobalMonitorForEvents(matching: .mouseMoved) { [weak self] _ in MainActor.assumeIsolated { self?.mouseMoved() } }
        switched(to: NSWorkspace.shared.frontmostApplication)
        if !state.preferences.didOnboard { windows.open(.intro) }
    }

    private func watchPermission() {
        state.hasPermission = AXIsProcessTrusted() && keys.start()
        if state.hasPermission { arm(); quiet(); return }
        quiet()
        Task { try? await Task.sleep(for: .seconds(1)); watchPermission() }
    }

    // MARK: Events

    /// True while the person types in the notch. Those keys say nothing about the app under it.
    private var notchHasKeyboard: Bool {
        switch state.notch {
        case .write, .mask: true
        case .retype(let card): card.inNotch
        default: false
        }
    }

    private func receive(_ event: KeyTap.Event) {
        switch event {
        case .typed where notchHasKeyboard, .moved where notchHasKeyboard: break
        case .taken(.tab): if case .practice = state.notch { perform(.jump) } else { accept() }
        case .taken(.escape): escape()
        case .taken(.undo): undoFix()
        case .taken(.command(let command)):
            switch command {
            case .jump: perform(.jump)
            case .practice: perform(.togglePractice)
            case .write: perform(.openWrite)
            case .vocab: perform(.saveSelectionToVocab)
            case .mask: perform(.mask)
            }
        case .typed(let characters, let isReturn): typed(characters, isReturn)
        case .moved: moved()
        }
    }

    private func typed(_ characters: String, _ isReturn: Bool) {
        edit += 1
        undo = nil
        guard canCheck else { return }
        if retype != nil { return followRetype() }
        hideHint(); popover.hide()
        lastKeyWasLetter = characters.last?.isLetter ?? false
        quickCheck?.cancel(); slowCheck?.cancel()
        if isReturn { return pressedReturn() }
        let ends = characters.last.map { ".!?".contains($0) } ?? false
        quickCheck = Task {
            // Read soon, so that a message is known before Return sends it.
            try? await Task.sleep(for: .milliseconds(40)); if Task.isCancelled { return }
            await read()
            try? await Task.sleep(for: .milliseconds(120)); if Task.isCancelled { return }
            await check(sentenceEnded: false, slow: false)
        }
        slowCheck = Task {
            try? await Task.sleep(for: .milliseconds(ends ? 260 : 1000)); if Task.isCancelled { return }
            await check(sentenceEnded: ends, slow: true)
        }
    }

    private func pressedReturn() {
        let before = snapshot, app = field?.bundleID ?? ""
        slowCheck = Task {
            try? await Task.sleep(for: .milliseconds(220)); if Task.isCancelled { return }
            await read()
            let old = before?.text.trimmingCharacters(in: .whitespacesAndNewlines) ?? "", now = snapshot?.text ?? ""
            if old.count > 2, !now.contains(old.suffix(20)) { clear(); await messageSent(old, in: app) } else { await check(sentenceEnded: true, slow: true) }
        }
    }

    /// A click or a scroll: the marks are in the wrong place now.
    private func moved() {
        guard retype == nil else { return }
        underlines.hide(); popover.hide()
        undo = nil
        hideHint()
        edit += 1
        quickCheck?.cancel()
        quickCheck = Task {
            try? await Task.sleep(for: .milliseconds(240)); if Task.isCancelled { return }
            lastKeyWasLetter = false
            await check(sentenceEnded: false, slow: false)
        }
    }

    private func switched(to app: NSRunningApplication?) {
        cancelRetype()
        stopWork()
        guard let app else { return }
        FocusedField.wakeUp(app)
        quiet()
    }

    /// Forgets the field. Nothing that was already planned can read it later.
    private func stopWork() {
        edit += 1
        undo = nil; field = nil; snapshot = nil
        quickCheck?.cancel(); slowCheck?.cancel()
        clear()
    }

    /// The apps that we can read at this moment.
    var isAllowed: @Sendable (String) -> Bool {
        let preferences = state.preferences, own = Bundle.main.bundleIdentifier, isOn = state.hasPermission && !state.isPaused
        return { id in isOn && id != own && preferences.rule(for: id) != .off }
    }

    var canCheck: Bool { state.preferences.checking && isAllowed(NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? Bundle.main.bundleIdentifier ?? "") }

    // MARK: Checking

    /// Accessibility calls can wait for the other app, so they never run on the main thread.
    nonisolated static func away<T: Sendable>(_ work: @escaping @Sendable () -> T) async -> T {
        await withCheckedContinuation { done in queue.async { done.resume(returning: work()) } }
    }
    private nonisolated static let queue = DispatchQueue(label: "Onceover.access", qos: .userInitiated)

    @discardableResult
    func read() async -> Bool {
        let now = edit, allowed = isAllowed
        let result = await Self.away { () -> (FocusedField, FocusedField.Snapshot, CGRect?)? in
            guard let field = try? FocusedField.focused(allowed: allowed), let snapshot = field.read() else { return nil }
            return (field, snapshot, field.frame.map(Screen.flip))
        }
        guard now == edit, !state.isPaused else { return false }
        guard let (new, text, frame) = result else { field = nil; snapshot = nil; return false }
        if field.map({ !CFEqual($0.element, new.element) }) ?? true { known = []; offered = [] }
        field = new; snapshot = text; fieldFrame = frame
        if let frame { notch.follow(.at(CGPoint(x: frame.midX, y: frame.midY))) }
        return true
    }

    private func check(sentenceEnded: Bool, slow: Bool) async {
        guard canCheck, await read(), let field, let snapshot, !snapshot.text.isEmpty else { if retype == nil { clear() }; return }
        let now = edit, dictionary = state.words.dictionary, text = snapshot.text
        let fast = await Task.detached { FastChecker.check(text, dictionary: dictionary) }.value
        guard now == edit else { return }

        var fresh: [Mistake] = []
        if slow {
            let range = TextScope.sentence(at: max(0, snapshot.caret - 1), in: text)
            if sentenceEnded { set(.thinking) }
            if state.preferences.grammar, let sentence = snapshot.string(in: range), !sentence.isEmpty {
                fromModel[sentence] = await model.check(sentence)
                guard now == edit else { return }
                if sentenceEnded { countWords(in: sentence) }
            }
        }
        let all = merge(fast, in: text)
        if slow {
            fresh = all.filter { !$0.isTypo && !known.contains($0.key) }
            known.formUnion(fresh.map(\.key))
        }
        let caret = snapshot.caret
        marks = all.filter { m in
            guard !ignored.contains(m.key) else { return false }
            if m.isTypo { return state.preferences.typos && !(lastKeyWasLetter && m.range.location < caret && caret <= NSMaxRange(m.range)) }
            return state.preferences.grammar && known.contains(m.key)
        }
        marks.forEach { record($0, in: text, app: field.bundleID) }

        let current = marks
        let places = await Self.away { field.rects(for: current.map(\.range), in: snapshot) }
        guard now == edit else { return }
        rects = Dictionary(zip(current.map(id), places), uniquingKeysWith: { a, _ in a })
        choose(from: fresh.filter { f in current.contains { $0.key == f.key } }, sentenceEnded: sentenceEnded, slow: slow, app: field.bundleID)
        draw()
    }

    /// Fast rules win over the model when both find something in the same place.
    private func merge(_ fast: [Mistake], in text: String) -> [Mistake] {
        var all = fast, position = 0
        let length = (text as NSString).length
        while position < length {
            let range = TextScope.sentence(at: position, in: text)
            if range.length > 0, let found = fromModel[(text as NSString).substring(with: range)] {
                for var m in found {
                    m.range.location += range.location
                    if !all.contains(where: { NSIntersectionRange($0.range, m.range).length > 0 }) { all.append(m) }
                }
            }
            position = max(NSMaxRange(range), position) + 1
        }
        return all.sorted { $0.range.location < $1.range.location }
    }

    /// Picks the one mistake to talk about, and tells it in the right way.
    private func choose(from fresh: [Mistake], sentenceEnded: Bool, slow: Bool, app: String) {
        let old = active.flatMap { a in marks.first { $0.key == a.key } }
        guard let newest = (slow ? fresh.last : nil) ?? marks.last(where: { $0.isTypo && !offered.contains($0.key) }) ?? (sentenceEnded ? marks.last { stops($0, app) && !offered.contains($0.key) } : nil) else {
            active = old
            if slow, sentenceEnded { quiet(); offerWord(in: app) }
            return
        }
        activate(newest)
        let moment = state.preferences.stopMoment
        let stop = marks.last { stops($0, app) && !offered.contains($0.key) }
        if newest.isTypo { offered.insert(newest.key); return tell(newest) { [self] in set(.found(marks.count), close: 6) } }
        if let stop, moment == .now || (moment == .sentenceEnd && sentenceEnded) {
            offered.insert(stop.key); activate(stop)
            tell(stop) { [self] in offer(stop) }
        } else {
            tell(newest) { [self] in set(.found(marks.count), close: 6) }
        }
    }

    /// Light leaves the mistake, and the notch answers when it arrives. A typo has no light: the chip is enough.
    private func tell(_ m: Mistake, then: @escaping () -> Void) {
        guard !m.isTypo, let rect = rects[id(m)]?.first else { return then() }
        let now = edit
        if state.notch == .thinking { set(.quiet) }
        Task {
            await drop.send(from: CGPoint(x: rect.midX, y: rect.midY), to: notch.markCenter)
            if now == edit { then() }
        }
    }

    func offer(_ m: Mistake) {
        set(.practice(PracticeCard(fix: m.fix, reason: m.reason, help: state.preferences.help)), close: 6)
    }

    func stops(_ m: Mistake, _ app: String) -> Bool { state.preferences.stops(for: m, in: app) }

    private func record(_ m: Mistake, in text: String, app: String) {
        let range = TextScope.sentence(at: m.range.location, in: text), sentence = (text as NSString).substring(with: range)
        guard state.preferences.keepHistory, recorded.insert(m.key + sentence.prefix(24)).inserted else { return }
        state.history.add(m, app: app, sentence: state.preferences.saveSentences ? sentence : nil)
    }

    func countWords(in sentence: String) {
        guard state.preferences.keepHistory, countedSentences.insert(sentence).inserted else { return }
        state.history.addWords(TextScope.wordCount(sentence))
        checkMissions()
    }

    // MARK: Hints on screen

    private func id(_ m: Mistake) -> String { "\(m.key)@\(m.range.location)" }

    private func activate(_ m: Mistake) {
        active = m
        hintEnds = .now + 5
        hintTimer?.cancel()
        hintTimer = Task { try? await Task.sleep(for: .seconds(5)); if !Task.isCancelled { hideHint() } }
    }

    private func hideHint() { hintEnds = .distantPast; chip.hide(); arm() }

    private func draw() {
        let app = field?.bundleID ?? "", dark = NSApp.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
        underlines.show(marks.compactMap { m in
            guard let lines = rects[id(m)], !lines.isEmpty else { return nil }
            return UnderlineMark(id: id(m), rects: lines, isTypo: m.isTypo, isActive: m.key == active?.key, isAboveTarget: state.preferences.practice && !m.isTypo && !stops(m, app))
        }, onDark: dark)
        if let active, hintEnds > .now, !stops(active, app) {
            let rect = rects[id(active)]?.last
            chip.show(fix: active.fix, wrong: rect == nil ? active.wrong : nil, at: rect ?? placeWithoutWord) { [weak self] in self?.accept() }
        } else { chip.hide() }
        arm()
    }

    /// Some fields, such as the address bar of Chrome, do not tell where a word is. Then the chip belongs to the field, or to the notch.
    private var placeWithoutWord: CGRect {
        guard let frame = fieldFrame, let screen = NSScreen.at(CGPoint(x: frame.midX, y: frame.midY)) else { return CGRect(origin: notch.markCenter, size: .zero).insetBy(dx: 0, dy: -16) }
        let shown = frame.intersection(screen.visibleFrame), seen = shown.isNull ? frame : shown
        // Below a small field, and inside the bottom edge of a large one.
        return seen.height < 80 ? seen : CGRect(x: seen.minX + 8, y: seen.minY + 50, width: 0, height: 0)
    }

    private func mouseMoved() {
        guard !marks.isEmpty, retype == nil else { return }
        let point = NSEvent.mouseLocation
        if popover.frame?.insetBy(dx: -12, dy: -14).contains(point) == true { return }
        let hit = marks.first { rects[id($0)]?.contains { $0.insetBy(dx: -2, dy: -4).contains(point) } == true }
        hover?.cancel()
        guard let hit, let rect = rects[id(hit)]?.first(where: { $0.insetBy(dx: -2, dy: -4).contains(point) }) else { popover.hide(); return }
        hover = Task {
            try? await Task.sleep(for: .milliseconds(420)); if Task.isCancelled { return }
            chip.hide()
            let must = stops(hit, field?.bundleID ?? "")
            popover.show(MistakeCard(title: must && state.preferences.help != .copy ? "Mistake" : hit.fix, reason: hit.reason, isTypo: hit.isTypo, mustRetype: must), at: rect) { [weak self] choice in
                guard let self else { return }
                popover.hide()
                activate(hit)
                switch choice {
                case .fix: accept()
                case .retype: startRetype(hit)
                case .addToDictionary: state.words.addToDictionary(hit.wrong)
                case .notAMistake: ignored.insert(hit.key); marks.removeAll { $0.key == hit.key }; active = nil; draw(); quiet()
                }
            }
        }
    }

    func clear() {
        marks = []; rects = [:]; active = nil; hintEnds = .distantPast
        underlines.hide(); chip.hide(); popover.hide()
        arm()
    }

    /// Tells the key tap which keys are ours at this moment. Everything else goes to the app.
    func arm() {
        let app = field?.bundleID ?? "", hint = active != nil && hintEnds > .now && !(active.map { stops($0, app) } ?? true)
        var armed = KeyTap.Armed()
        armed.tab = hint && retype == nil
        armed.undo = undo != nil
        armed.blockPaste = retype?.field != nil
        switch state.notch {
        case .practice: armed.escape = true; armed.tab = true   // Tab starts the retype while the card is open
        case .retype(let card): armed.escape = !card.inNotch
        case .write, .mask, .menu: armed.escape = false
        default: armed.escape = hint
        }
        // While Settings records new keys, every key belongs to it.
        if !ShortcutRecorder.isRecording { for (command, shortcut) in state.preferences.shortcuts { armed.commands[shortcut] = command } }
        let final = armed
        keys.armed.withLock { $0 = final }
    }

    // MARK: Fixing

    private func accept() {
        guard let m = active, let field, let snapshot, marks.contains(m) else { return }
        edit += 1
        let now = edit
        chip.hide(); hintEnds = .distantPast; arm()
        Task {
            let done = await Self.away { field.replace(m.range, expecting: m.wrong, with: m.fix, in: snapshot) }
            guard now == edit else { return }
            guard done else { set(.note("Fix it by hand", good: false), close: 2.5); return }
            undo = (NSRange(location: m.range.location, length: (m.fix as NSString).length), m.wrong, m.fix, m.key)
            set(.note("Fixed", good: true), close: 1.2)
            await check(sentenceEnded: false, slow: false)
            if let next = marks.last(where: { !stops($0, field.bundleID) }) { activate(next); draw() }
        }
    }

    /// Backspace right after a fix brings the old words back.
    private func undoFix() {
        guard let undo, let field else { return }
        self.undo = nil
        edit += 1
        offered.insert(undo.key)
        Task {
            guard await read(), let snapshot else { return }
            _ = await Self.away { field.replace(undo.range, expecting: undo.new, with: undo.old, in: snapshot) }
            await check(sentenceEnded: false, slow: false)
            quiet()
        }
    }

    private func escape() {
        if retype != nil { return cancelRetype(restore: true) }
        if case .practice = state.notch { sentMistake = nil; return quiet() }
        if let active, hintEnds > .now { offered.insert(active.key); marks.removeAll { $0.key == active.key }; known.remove(active.key); self.active = nil; hideHint(); draw() }
        quiet()
    }

    // MARK: Notch

    func set(_ new: NotchState, close seconds: Double? = nil) {
        closing?.cancel()
        state.notch = new
        arm()
        if let seconds { closing = Task { try? await Task.sleep(for: .seconds(seconds)); if !Task.isCancelled { quiet() } } }
    }

    func quiet() {
        state.offReason = offReason
        if let reason = state.offReason { return set(.off(reason)) }
        guard let card = milestone else { return set(.quiet) }
        milestone = nil
        set(.milestone(card), close: 7)
    }

    private var offReason: String? {
        guard state.hasPermission else { return "Allow access" }
        if state.isPaused { return "Paused" }
        guard state.preferences.checking else { return "Off" }
        let id = NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? ""
        return id != Bundle.main.bundleIdentifier && state.preferences.rule(for: id) == .off ? "Off here" : nil
    }

    private func settingsChanged() { cancelRetype(); arm(); quiet(); recheck() }

    private func recheck() {
        edit += 1
        guard canCheck else { return clear() }
        Task { await check(sentenceEnded: false, slow: false) }
    }

    func jump() {
        if sentMistake != nil { return retypeSent() }
        let app = field?.bundleID ?? ""
        guard let m = active.flatMap({ a in marks.first { $0.key == a.key } }) ?? marks.last(where: { stops($0, app) }) ?? marks.last else { return set(.note("Nothing to fix", good: false), close: 1.8) }
        if stops(m, app) { startRetype(m) } else { activate(m); draw() }
    }

    func pause() {
        state.pausedUntil = state.isPaused ? nil : .now + 3600
        if state.isPaused { stopWork(); Task { try? await Task.sleep(for: .seconds(3601)); if !state.isPaused { quiet() } } }
        quiet()
    }

    func forget(_ m: Mistake) { marks.removeAll { $0.key == m.key }; if active?.key == m.key { active = nil }; known.remove(m.key); draw() }
    func offerNoMore(_ m: Mistake) { offered.insert(m.key) }
    func checkAgain() { Task { await check(sentenceEnded: false, slow: false) } }
    func bump() -> Int { edit += 1; return edit }
    func isCurrent(_ number: Int) -> Bool { number == edit }
}
