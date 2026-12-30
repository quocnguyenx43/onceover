import OnceoverCore

extension Mission {
    var title: String {
        switch kind {
        case .words: "Words checked"
        case .rightFirstTime: "Right the first time"
        case .days: "Days of writing"
        case .leftBehind: "Mistakes left behind"
        }
    }

    var explanation: String {
        switch kind {
        case .words: "Words in the sentences that Onceover checked"
        case .rightFirstTime: "Retypes without a wrong letter"
        case .days: "Days with at least one checked sentence"
        case .leftBehind: "You made it 3 times or more, and then not again for 2 weeks and 500 words"
        }
    }

    var milestone: MilestoneCard {
        let number = reached.formatted(), isOne = reached == 1
        let title = switch kind {
        case .words: "\(number) words checked"
        case .rightFirstTime: isOne ? "First retype without a slip" : "\(number) retypes right the first time"
        case .days: "\(number) days of writing"
        case .leftBehind: isOne ? "One mistake left behind" : "\(number) mistakes left behind"
        }
        return MilestoneCard(title: title, note: "Congratulations. " + (next.map { "Next: \($0.formatted())" } ?? "That was the last step."))
    }
}

extension Coordinator {
    /// Looks for a new step after something was counted.
    func checkMissions() {
        let history = state.history
        Task {
            let missions = await Task.detached(priority: .utility) { history.missions() }.value
            let known = state.missionSteps, news = Mission.news(in: missions, known: known ?? [:])
            guard known == nil || !news.isEmpty else { return }
            state.missionSteps = (known ?? [:]).merging(missions.map { ($0.kind.rawValue, $0.reached) }, uniquingKeysWith: max)
            // The first time, older writing already has steps. They are not news.
            guard known != nil, let best = news.last else { return }
            milestone = best.milestone
            if state.notch == .quiet { quiet() }
        }
    }
}
