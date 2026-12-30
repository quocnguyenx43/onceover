import AppKit
import Observation
import OnceoverCore
import SwiftUI

/// What the notch draws at this moment: the state, its size, and the choices that only the notch knows.
@MainActor @Observable
final class NotchModel {
    let state: AppState
    var place: NotchPlace { didSet { if place != oldValue { resize() } } }
    private(set) var shown = NotchState.quiet
    /// The mark thinks while the text of the notch stays.
    private(set) var isWorking = false
    private(set) var size = CGSize.zero
    var chosen: Set<PrivateItem> = []
    var pasteBlocked = false
    @ObservationIgnored private var contentHeight: CGFloat = 0

    init(state: AppState, place: NotchPlace) {
        self.state = state; self.place = place
        size = CGSize(width: closedWidth, height: place.height)
    }

    func show(_ next: NotchState) {
        animate { change(to: next) }
    }

    /// The content reports its height when it is laid out.
    func measured(_ height: CGFloat, for key: String) {
        guard key == shown.contentKey, height != contentHeight else { return }
        contentHeight = height
        animate { resize() }
    }

    private func animate(_ change: () -> Void) {
        var transaction = Transaction(animation: state.lessMotion ? nil : .notch)
        transaction.disablesAnimations = state.lessMotion
        withTransaction(transaction, change)
    }

    private func change(to next: NotchState) {
        if case .write(.working) = next, case .write(.result) = shown { isWorking = true; return }
        if case .write(.working) = next { isWorking = true } else { isWorking = false }
        if case .mask(let items) = next, shown != next { chosen = Set(items) }
        if shown != next { pasteBlocked = false }
        shown = next
        resize()
    }

    private func resize() {
        if let width = shown.openWidth {
            size = CGSize(width: width, height: max(place.height, contentHeight))
        } else {
            contentHeight = 0
            size = CGSize(width: closedWidth, height: place.height)
        }
    }

    /// Small ears beside the real notch. The text decides how wide they are, so that a quiet notch covers little of the menu bar.
    private var closedWidth: CGFloat {
        let text = shown.ear.isEmpty ? 0 : ceil((shown.ear as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: 13)]).width)
        if place.notchWidth == 0 { return text == 0 ? 56 : text + 64 }
        return place.notchWidth + 2 * (text == 0 ? 40 : max(72, text + 26))
    }

    /// The text beside the notch. The menu shows if the app works at this moment.
    var ear: String { shown == .menu ? state.hasPermission ? state.offReason ?? "Ready" : "Off" : shown.ear }

    /// The middle of the mark, from the top center of the notch.
    var markOffset: CGPoint {
        if shown.openWidth != nil, shown != .menu { return CGPoint(x: 40 - size.width / 2, y: place.height + 32) }
        let isAlone = place.notchWidth == 0 && shown.ear.isEmpty && shown != .menu
        return CGPoint(x: isAlone ? 0 : size.width / 2 - (shown == .menu ? 31 : shown.ear.isEmpty ? 20 : 25), y: place.height / 2)
    }

    var mark: MarkState {
        if isWorking { return .think }
        return switch shown {
        case .quiet, .tip, .write, .mask, .menu: .rest
        case .off: .off
        case .thinking: .think
        case .found, .practice: .found
        case .note(_, let good): good ? .right : .rest
        case .retype(let card): card.wrong ? .found : .write(card.progress)
        case .correct, .milestone: .right
        }
    }
}

extension NotchState {
    /// The width of an open notch. Nil if it is closed.
    var openWidth: CGFloat? {
        switch self {
        case .quiet, .off, .thinking, .found, .note: nil
        case .practice, .retype, .mask: 570
        case .correct(let card): card.nextLevel == nil ? 400 : 570
        case .tip: 440
        case .milestone: 480
        case .write(.ask), .write(.working): 570
        case .write(.result): 540
        case .write(.failed): 500
        case .menu: 330
        }
    }

    /// The text beside a closed notch.
    var ear: String {
        switch self {
        case .off(let text), .note(let text, _): text
        case .thinking: "Checking"
        case .found(let count): "\(count) to fix"
        default: ""
        }
    }

    /// The same key means the same card: only its details change, and it does not come in again.
    var contentKey: String {
        switch self {
        case .quiet, .off, .thinking, .found, .note: ""
        case .practice(let card): "practice \(card.sent) \(card.fix)"
        case .retype(let card): "retype \(card.target)"
        case .correct(let card): "correct \(card.text)"
        case .tip(let word, _): "tip \(word)"
        case .milestone(let card): "milestone \(card.title)"
        case .write(.ask), .write(.working): "ask"
        case .write(.result(let text)): "result \(text)"
        case .write(.failed(let text)): "failed \(text)"
        case .mask(let items): "mask \(items.map(\.tag).joined())"
        case .menu: "menu"
        }
    }

    var closesOnOutsideClick: Bool { self == .menu || needsKeyboard }

    var needsKeyboard: Bool {
        switch self {
        case .write, .mask: true
        case .retype(let card): card.inNotch
        default: false
        }
    }
}
