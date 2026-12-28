import AppKit

/// Where the notch is, and how big the real one is. The real notch has no pixels.
struct NotchPlace: Equatable {
    /// The middle of the top edge, in screen coordinates.
    var top: CGPoint
    /// 0 on a screen without a notch.
    var notchWidth: CGFloat
    var height: CGFloat

    @MainActor static var screen: NSScreen? { NSScreen.screens.first { $0.safeAreaInsets.top > 0 } ?? NSScreen.screens.first }

    @MainActor static var current: NotchPlace {
        guard let screen else { return NotchPlace(top: .zero, notchWidth: 185, height: 32) }
        if let left = screen.auxiliaryTopLeftArea, let right = screen.auxiliaryTopRightArea, screen.safeAreaInsets.top > 0 {
            return NotchPlace(top: CGPoint(x: (left.maxX + right.minX) / 2, y: screen.frame.maxY), notchWidth: right.minX - left.maxX, height: screen.safeAreaInsets.top)
        }
        return NotchPlace(top: CGPoint(x: screen.frame.midX, y: screen.frame.maxY), notchWidth: 0, height: max(24, screen.frame.maxY - screen.visibleFrame.maxY))
    }
}
