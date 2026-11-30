import Foundation

@MainActor
final class SpotDifferenceViewModel: ObservableObject {
    @Published private(set) var status: SpotGameStatus = .ready
    @Published private(set) var currentLevel: SpotLevel
    @Published private(set) var found: [FoundDifference] = []
    @Published private(set) var elapsed: TimeInterval = 0
    @Published private(set) var mistakes = 0
    @Published private(set) var hintsUsed = 0
    @Published private(set) var highlightedDifferenceID: String?
    @Published private(set) var stats = SpotStats()
    @Published private(set) var message = "找到两幅图中不一样的地方"
    @Published var difficulty: SpotDifficulty = .easy {
        didSet {
            if oldValue != difficulty {
                startLevel()
            }
        }
    }

    private var timer: Timer?
    private var lastTick = Date()
    private var recentLevelIDs: [String] = []
    private let statsKey = "SpotDifferencePod.stats.v1"

    var foundCount: Int { found.count }
    var totalDifferences: Int { currentLevel.differences.count }
    var isRunning: Bool { status == .playing }

    var progressText: String {
        switch status {
        case .ready: "准备开始"
        case .playing: "\(foundCount) / \(totalDifferences)"
        case .paused: "已暂停"
        case .completed: "完成"
        }
    }

    init() {
        currentLevel = SpotDifferenceEngine.levels[0]
        loadStats()
        startLevel()
        pause()
        elapsed = 0
        message = "找到两幅图中不一样的地方"
    }

    func startLevel() {
        timer?.invalidate()
        currentLevel = SpotDifferenceEngine.nextLevel(difficulty: difficulty, excluding: recentLevelIDs)
        recentLevelIDs.insert(currentLevel.id, at: 0)
        recentLevelIDs = Array(recentLevelIDs.prefix(4))
        found = []
        elapsed = 0
        mistakes = 0
        hintsUsed = 0
        highlightedDifferenceID = nil
        status = .playing
        message = "观察左右两幅图，点击不同之处"
        lastTick = Date()
        timer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    func pauseOrResume() {
        switch status {
        case .playing:
            pause()
        case .ready, .paused:
            resume()
        case .completed:
            startLevel()
        }
    }

    func pause() {
        timer?.invalidate()
        timer = nil
        status = .paused
        message = "已暂停"
    }

    /// 离开前台（来电、切后台等）时的共享生命周期入口：立即暂停计时。
    ///
    /// 游戏自带暂停 UI（侧栏“暂停/继续”按钮），因此回到前台保持暂停，
    /// 由玩家手动恢复。进行中的关卡状态没有现成持久化 API（本 VM 只在
    /// 完成/清空成绩时通过 saveStats 落盘统计数据），故此处仅暂停。
    func pauseForInterruption() {
        guard status == .playing else { return }
        pause()
    }

    func resume() {
        guard status != .playing else { return }
        status = .playing
        message = "继续找不同"
        lastTick = Date()
        timer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    func handleTap(side: SceneSide, x: Double, y: Double) {
        guard status == .playing else {
            message = "先开始关卡"
            return
        }

        if let difference = currentLevel.differences.first(where: { difference in
            !isFound(difference.id)
                && (difference.side == side || difference.kind != .missing)
                && distance(fromX: x, y: y, to: difference) <= difference.radius
        }) {
            found.append(FoundDifference(id: difference.id, foundAt: elapsed))
            highlightedDifferenceID = difference.id
            message = "找到了：\(difference.title)"
            evaluateCompletion()
        } else {
            mistakes += 1
            message = "这里看起来一样，再仔细观察"
        }
    }

    func useHint() {
        guard status == .playing else { return }
        guard let next = currentLevel.differences.first(where: { !isFound($0.id) }) else { return }
        highlightedDifferenceID = next.id
        hintsUsed += 1
        message = "提示：看看\(next.kind.title)相关的地方"
    }

    func resetStats() {
        stats.reset()
        saveStats()
        message = "成绩已清空"
    }

    func isFound(_ differenceID: String) -> Bool {
        found.contains { $0.id == differenceID }
    }

    func difference(for id: String) -> DifferencePoint? {
        currentLevel.differences.first { $0.id == id }
    }

    private func tick() {
        guard status == .playing else { return }
        let now = Date()
        elapsed += min(1, now.timeIntervalSince(lastTick))
        lastTick = now
    }

    private func evaluateCompletion() {
        guard found.count == currentLevel.differences.count else { return }
        timer?.invalidate()
        timer = nil
        status = .completed
        let record = SpotRoundRecord(
            id: UUID(),
            levelID: currentLevel.id,
            levelTitle: currentLevel.title,
            difficulty: currentLevel.difficulty,
            duration: elapsed,
            mistakes: mistakes,
            hintsUsed: hintsUsed,
            date: Date()
        )
        stats.append(record)
        saveStats()
        message = "全部找到了"
    }

    private func distance(fromX x: Double, y: Double, to difference: DifferencePoint) -> Double {
        let dx = x - difference.x
        let dy = y - difference.y
        return sqrt(dx * dx + dy * dy)
    }

    private func loadStats() {
        guard let data = UserDefaults.standard.data(forKey: statsKey) else { return }
        do {
            stats = try JSONDecoder().decode(SpotStats.self, from: data)
        } catch {
            stats = SpotStats()
        }
    }

    private func saveStats() {
        guard let data = try? JSONEncoder().encode(stats) else { return }
        UserDefaults.standard.set(data, forKey: statsKey)
    }
}
