import OnceoverCore
import SwiftUI

struct NotchView: View {
    let model: NotchModel

    var body: some View {
        let shape = NotchShape(width: model.size.width, height: model.size.height), mark = model.markOffset
        let isOpen = model.shown.openWidth != nil
        ZStack(alignment: .top) {
            shape.fill(.white.opacity(isOpen ? 0.08 : 0)).offset(y: 1)
            shape.fill(.black)
            ear
            content.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top).mask(shape)
            Button(action: openMenu) {
                MarkView(state: model.mark, lineWidth: 8)
                    .frame(width: isOpen && model.shown != .menu ? 40 : 22, height: isOpen && model.shown != .menu ? 40 : 22)
                    .frame(width: 44, height: 44)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .focusEffectDisabled()
            .accessibilityLabel("Open Onceover menu")
            .offset(x: mark.x, y: mark.y - 22)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
        .environment(\.lessMotion, model.state.lessMotion)
        .environment(\.colorScheme, .dark)
    }

    private var ear: some View {
        ZStack(alignment: .leading) {
            if !model.ear.isEmpty {
                Text(model.ear)
                    .font(.system(size: 13, weight: .medium)).foregroundStyle(NotchTone.ear).lineLimit(1).fixedSize()
                    .id(model.ear)
                    .transition(.asymmetric(insertion: .opacity.animation(.easeOut(duration: 0.25).delay(0.12)), removal: .opacity.animation(.easeOut(duration: 0.1))))
            }
        }
        .padding(.leading, model.shown == .menu ? 20 : 14)
        .frame(width: model.size.width, height: model.place.height, alignment: .leading)
    }

    @ViewBuilder private var content: some View {
        let key = model.shown.contentKey, isMenu = model.shown == .menu, top = model.place.height
        if let width = model.shown.openWidth {
            card
                .padding(isMenu ? EdgeInsets(top: top + 6, leading: 8, bottom: 10, trailing: 8) : EdgeInsets(top: top + 8, leading: 78, bottom: 18, trailing: 18))
                .frame(width: width, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { model.measured($0, for: key) }
                .id(key)
                .transition(.focusOut)
        }
    }

    @ViewBuilder private var card: some View {
        switch model.shown {
        case .quiet, .off, .thinking, .found, .note: EmptyView()
        case .practice(let card): PracticeView(card: card, state: model.state).focusIn()
        case .retype(let card): RetypeView(card: card, model: model).focusIn()
        case .correct(let card): CorrectView(card: card, state: model.state).focusIn()
        case .milestone(let card): MilestoneView(card: card, state: model.state).focusIn()
        case .tip(let word, let example): TipView(word: word, example: example)
        case .write(let card): WriteView(card: card, model: model)
        case .mask(let items): MaskView(items: items, model: model)
        case .menu: MenuView(state: model.state).focusIn()
        }
    }

    private func openMenu() {
        switch model.shown {
        case .menu: model.state.perform(.close)
        case .retype: break
        default: model.state.notch = .menu
        }
    }
}

/// The soft shadow under an open notch. It has its own window, which lets clicks through.
struct NotchShadow: View {
    let model: NotchModel

    var body: some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(.black.opacity(model.shown.openWidth == nil ? 0 : 0.8))
            .frame(width: max(0, model.size.width - 36), height: max(0, model.size.height - 36))
            .offset(y: 48)
            .blur(radius: 30)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea()
    }
}
