import Foundation

@MainActor
public final class GuessShapeColorViewModel: ObservableObject {
    @Published private(set) var status: GuessStatus = .ready
    @Published private(set) var currentItem: GuessItem
    @Published private(set) var elapsed: TimeInterval = 0
    @Published private(set) var stats = GuessStats()
    @Published private(set) var message = "选择模式后开始一轮描述和猜测"
    @Published var mode: GuessMode = .parentDescribes
    @Published var showsAnswer = false

    private var timer: Timer?
    private var lastTick = Date()
    private var recentItemIDs: [String] = []
    private let statsKey = "GuessShapeColorPod.stats.v1"

    var isRunning: Bool {
        status == .playing
    }

    var progressText: String {
        switch status {
        case .ready: "准备开始"
        case .playing: "本轮计时中"
        case .paused: "已暂停"
        }
    }

    init() {
        currentItem = GuessShapeColorEngine.items[0]
        loadStats()
        startRound()
        pause()
        elapsed = 0
        message = "选择模式后开始一轮描述和猜测"
    }

    public func startRound() {
        timer?.invalidate()
        currentItem = GuessShapeColorEngine.nextItem(excluding: recentItemIDs)
        recentItemIDs.insert(currentItem.id, at: 0)
        recentItemIDs = Array(recentItemIDs.prefix(8))
        elapsed = 0
        showsAnswer = false
        status = .playing
        message = mode.prompt
        lastTick = Date()
        timer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    public func pauseOrResume() {
        switch status {
        case .playing:
            pause()
        case .paused, .ready:
            resume()
        }
    }

    func pause() {
        timer?.invalidate()
        timer = nil
        status = .paused
        message = "已暂停，可以继续或直接进入下一题"
    }

    func resume() {
        guard status != .playing else { return }
        status = .playing
        message = mode.prompt
        lastTick = Date()
        timer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    /// 离开前台（来电、切后台等）时的共享生命周期入口：立即暂停本轮计时。
    ///
    /// 游戏自带暂停 UI（底部操作栏“暂停/继续”按钮），因此回到前台保持
    /// 暂停，由玩家手动继续。进行中的轮次没有现成持久化 API（本 VM 只在
    /// 记录/清空成绩时通过 saveStats 落盘统计数据），故此处仅暂停。
    public func pauseForInterruption() {
        guard status == .playing else { return }
        pause()
    }

    func recordCorrect() {
        record(.correct)
    }

    func recordMissed() {
        record(.missed)
    }

    func skipRound() {
        record(.skipped)
    }

    func resetStats() {
        stats.reset()
        saveStats()
        message = "成绩已清空"
    }

    private func tick() {
        guard status == .playing else { return }
        let now = Date()
        elapsed += min(1, now.timeIntervalSince(lastTick))
        lastTick = now
    }

    private func record(_ outcome: GuessOutcome) {
        timer?.invalidate()
        timer = nil

        let answeredItem = currentItem
        let record = GuessRoundRecord(
            id: UUID(),
            itemID: answeredItem.id,
            itemName: answeredItem.name,
            mode: mode,
            outcome: outcome,
            duration: elapsed,
            date: Date(),
            keywords: answeredItem.keywords
        )
        stats.append(record)
        saveStats()

        // 先开下一题，再写反馈文案：startRound() 会把 message 重置为模式提示，
        // 顺序反了会让“已记录答对/不会/跳过”的提示一闪而过，用户根本看不到。
        startRound()

        switch outcome {
        case .correct:
            message = "已记录答对：\(answeredItem.name)"
        case .missed:
            message = "已记录不会：\(answeredItem.name)"
        case .skipped:
            message = "已跳过：\(answeredItem.name)"
        }
    }

    private func loadStats() {
        guard let data = UserDefaults.standard.data(forKey: statsKey) else { return }
        do {
            stats = try JSONDecoder().decode(GuessStats.self, from: data)
        } catch {
            stats = GuessStats()
        }
    }

    private func saveStats() {
        guard let data = try? JSONEncoder().encode(stats) else { return }
        UserDefaults.standard.set(data, forKey: statsKey)
    }
}
