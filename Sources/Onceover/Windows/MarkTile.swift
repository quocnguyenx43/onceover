import SwiftUI

/// The mark on its dark tile. The color mark has a white middle, so it needs a dark ground in both looks.
struct MarkTile: View {
    let state: MarkState
    var size: CGFloat = 92

    var body: some View {
        MarkView(state: state, lineWidth: 6)
            .frame(width: size * 0.65, height: size * 0.65)
            .frame(width: size, height: size)
            .background(Tone.night, in: .rect(cornerRadius: size * 0.26, style: .continuous))
            .accessibilityHidden(true)
    }
}
