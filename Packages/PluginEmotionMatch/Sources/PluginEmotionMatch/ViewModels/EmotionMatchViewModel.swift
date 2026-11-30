import Foundation

@MainActor
final class EmotionMatchViewModel: ObservableObject {
    @Published private(set) var status: EmotionGameStatus = .ready
    @Published private(set) var round = EmotionMatchEngine.makeRound()
    @Published private(set) var selectedEmotionID: String?
    @Published private(set) var selectedScenarioID: String?
    @Published private(set) var matchedScenarioIDs: Set<String> = []
    @Published private(set) var mistakes = 0
    @Published private(set) var elapsed: TimeInterval = 0
    @Published private(set) var message = "选择一个表情，再选择合适的场景"
    @Published private(set) var stats = EmotionMatchStats()

    private var timer: Timer?
    private let statsKey = "EmotionMatch.stats.v1"

    var isRunning: Bool { status == .playing }
    var totalPairs: Int { round.scenarios.count }
    var matchedCount: Int { matchedScenarioIDs.count }

    var progressText: String {
        switch status {
        case .ready: "准备开始"
        case .playing: "\(matchedCount) / \(totalPairs)"
        case .completed: "全部配对"
        }
    }

    init() {
        loadStats()
    }

    func newRound() {
        timer?.invalidate()
        round = EmotionMatchEngine.makeRound()
        selectedEmotionID = nil
        selectedScenarioID = nil
        matchedScenarioIDs = []
        mistakes = 0
        elapsed = 0
        status = .playing
        message = "选择一个表情，再选择合适的场景"
        startElapsedTimer()
    }

    /// 离开前台（来电、切后台等）时的共享生命周期入口：停掉计时。
    ///
    /// 游戏没有任何暂停 UI（EmotionGameStatus 无 paused 态，纯点击配对 +
    /// 被动秒表），因此选择“自动恢复”：回到前台且有进行中的对局时直接续走
    /// 计时，不把孩子丢在一个需要手动解除的暂停态。计时按整秒递增、不追
    /// 补后台时长，停表期间 elapsed 不会跳变。
    func pauseForInterruption() {
        timer?.invalidate()
        timer = nil
    }

    /// 回到前台：仅在仍有进行中的对局时自动恢复计时。
    func resumeAfterInterruption() {
        guard status == .playing, timer == nil else { return }
        startElapsedTimer()
    }

    private func startElapsedTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self, self.status == .playing else { return }
                self.elapsed += 1
            }
        }
    }

    func selectEmotion(_ card: EmotionCard) {
        guard status != .completed else { return }
        if status == .ready { newRound() }
        selectedEmotionID = card.id
        tryMatch()
    }

    func selectScenario(_ card: ScenarioCard) {
        guard status != .completed, !matchedScenarioIDs.contains(card.id) else { return }
        if status == .ready { newRound() }
        selectedScenarioID = card.id
        tryMatch()
    }

    func resetStats() {
        stats.reset()
        saveStats()
        message = "成绩已清空"
    }

    func isMatched(_ scenarioID: String) -> Bool {
        matchedScenarioIDs.contains(scenarioID)
    }

    private func tryMatch() {
        guard
            let selectedEmotionID,
            let selectedScenarioID,
            let emotion = round.emotions.first(where: { $0.id == selectedEmotionID }),
            let scenario = round.scenarios.first(where: { $0.id == selectedScenarioID })
        else { return }

        if emotion.emotion == scenario.emotion {
            matchedScenarioIDs.insert(scenario.id)
            message = "配对正确：\(scenario.title) 是\(emotion.emotion.title)"
            self.selectedEmotionID = nil
            self.selectedScenarioID = nil
            evaluateCompletion()
        } else {
            mistakes += 1
            message = "再想一想，\(scenario.title) 可能是什么心情？"
            self.selectedScenarioID = nil
        }
    }

    private func evaluateCompletion() {
        guard matchedScenarioIDs.count == round.scenarios.count else { return }
        timer?.invalidate()
        timer = nil
        status = .completed
        message = "全部配对完成"
        let record = EmotionMatchRecord(
            id: UUID(),
            correctPairs: matchedScenarioIDs.count,
            mistakes: mistakes,
            duration: elapsed,
            date: Date()
        )
        stats.append(record)
        saveStats()
    }

    private func loadStats() {
        guard let data = UserDefaults.standard.data(forKey: statsKey) else { return }
        do {
            stats = try JSONDecoder().decode(EmotionMatchStats.self, from: data)
        } catch {
            stats = EmotionMatchStats()
        }
    }

    private func saveStats() {
        guard let data = try? JSONEncoder().encode(stats) else { return }
        UserDefaults.standard.set(data, forKey: statsKey)
    }
}
