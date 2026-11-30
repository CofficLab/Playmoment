import Foundation

@MainActor
final class SnakeKidsViewModel: ObservableObject {
    @Published private(set) var status: SnakeGameStatus = .ready
    @Published private(set) var gameMode: SnakeGameMode = .classic
    @Published private(set) var snake: [GridPoint] = SnakeKidsEngine.startingSnake
    @Published private(set) var snack: Snack?
    @Published private(set) var direction: SnakeDirection = .right
    @Published private(set) var pendingDirection: SnakeDirection = .right
    @Published private(set) var score = 0
    @Published private(set) var snacksEaten = 0
    @Published private(set) var elapsed: TimeInterval = 0
    @Published private(set) var message = "沿着星光小路，慢慢出发"
    @Published private(set) var stats = SnakeStats()
    @Published private(set) var progress = SnakeProgress()
    @Published private(set) var settings = SnakeSettings()
    @Published private(set) var currentLevelIndex = 0
    @Published private(set) var routeCheckpointIndex = 1
    @Published var difficulty: SnakeDifficulty = .cozy {
        didSet {
            if oldValue != difficulty {
                newGame()
            }
        }
    }

    private var moveTimer: Timer?
    private var clockTimer: Timer?
    private var lastSessionSaveAt = Date.distantPast
    private var pendingSessionSaveTask: Task<Void, Never>?
    private let soundPlayer = SnakeKidsSoundPlayer()
    private let statsKey = "SnakeKidsPod.stats.v1"
    private let progressKey = "SnakeKidsPod.progress.v1"
    private let settingsKey = "SnakeKidsPod.settings.v1"
    private let sessionKey = "SnakeKidsPod.session.v1"

    var levels: [SnakeRouteLevel] { SnakeKidsEngine.routeLevels }
    var stickers: [SnakeSticker] { SnakeKidsEngine.stickers }
    var stickerSets: [SnakeStickerSet] { SnakeKidsEngine.stickerSets }
    var orchardAreas: [SnakeOrchardArea] { SnakeKidsEngine.orchardAreas }
    var unlockedAreas: [SnakeOrchardArea] {
        orchardAreas.filter { progress.unlockedAreaIDs.contains($0.id) }
    }
    var isRunning: Bool { status == .playing }
    var length: Int { snake.count }
    var isBoardComplete: Bool { snake.count >= SnakeKidsEngine.totalCells }
    var currentLevel: SnakeRouteLevel { levels[currentLevelIndex] }
    var currentRoute: [GridPoint] { gameMode == .starlightRoute ? currentLevel.route : [] }
    var currentObstacles: [SnakeObstacle] { gameMode == .starlightRoute ? currentLevel.obstacles : [] }
    var collectedStickers: [SnakeSticker] {
        stickers.filter { progress.collectedStickerIDs.contains($0.id) }
    }
    var routeProgressText: String {
        guard gameMode == .starlightRoute else { return "自由练习" }
        let totalSteps = max(currentLevel.route.count - 1, 1)
        let completedSteps = min(routeCheckpointIndex - 1, totalSteps)
        return "\(completedSteps)/\(totalSteps)"
    }

    var progressText: String {
        switch status {
        case .ready: gameMode == .classic ? "准备练习" : currentLevel.title
        case .playing: gameMode == .classic ? "正在移动" : "沿路前进"
        case .paused: "已暂停"
        case .gameOver: gameMode == .classic ? "本轮结束" : "路线完成"
        }
    }

    init() {
        loadStats()
        loadProgress()
        loadSettings()
        soundPlayer.updateSystemMuteBehavior(settings.followsSystemMute)
        refreshUnlockedAreas()
        refreshStickerSetRewards()
        saveProgress()
        if !restoreSavedSession() {
            resetBoard()
        }
    }

    func setMode(_ mode: SnakeGameMode) {
        guard gameMode != mode else { return }
        playSound(.button)
        stopTimers()
        gameMode = mode
        resetBoard()
        saveSession(isImmediate: true)
    }

    func selectLevel(_ level: SnakeRouteLevel) {
        guard let index = levels.firstIndex(where: { $0.id == level.id }) else { return }
        guard isLevelUnlocked(level) else {
            message = "先完成前面的星光小路，再来这里"
            playSound(.bump)
            return
        }
        playSound(.button)
        stopTimers()
        currentLevelIndex = index
        gameMode = .starlightRoute
        resetBoard()
        saveSession(isImmediate: true)
    }

    func newGame() {
        playSound(.button)
        stopTimers()
        resetBoard()
        status = .playing
        message = gameMode == .classic ? "自由吃点心，慢慢长大" : "跟着星光小路走到终点"
        saveSession(isImmediate: true)
        startTimers()
    }

    func pauseOrResume() {
        switch status {
        case .playing:
            playSound(.button)
            status = .paused
            message = "已暂停"
            saveSession(isImmediate: true)
            stopTimers()
        case .ready, .paused:
            playSound(.button)
            status = .playing
            message = gameMode == .classic ? "继续找点心" : "继续沿着星光走"
            saveSession(isImmediate: true)
            startTimers()
        case .gameOver:
            newGame()
        }
    }

    func pauseForInterruption() {
        guard status == .playing else { return }
        status = .paused
        message = "已暂停，回来后继续玩"
        saveSession(isImmediate: true)
        stopTimers()
    }

    func turn(_ newDirection: SnakeDirection) {
        guard newDirection != direction.opposite else { return }
        playSound(.button)
        pendingDirection = newDirection
        saveSession()
    }

    func resetStats() {
        playSound(.button)
        stats.reset()
        saveStats()
        message = "成绩已清空"
    }

    func resetProgress() {
        playSound(.button)
        progress.reset()
        refreshUnlockedAreas()
        refreshStickerSetRewards()
        saveProgress()
        message = "贴纸图鉴已清空"
    }

    func isAreaUnlocked(_ area: SnakeOrchardArea) -> Bool {
        progress.unlockedAreaIDs.contains(area.id)
    }

    func isAreaComplete(_ area: SnakeOrchardArea) -> Bool {
        let areaLevels = levels.filter { $0.area == area.id }
        return !areaLevels.isEmpty && areaLevels.allSatisfy { progress.completedLevelIDs.contains($0.id) }
    }

    func areaProgressText(for area: SnakeOrchardArea) -> String {
        let areaLevels = levels.filter { $0.area == area.id }
        let completed = areaLevels.filter { progress.completedLevelIDs.contains($0.id) }.count
        return "\(completed)/\(areaLevels.count)"
    }

    func stickerSetProgressText(for set: SnakeStickerSet) -> String {
        let collected = set.stickerIDs.filter { progress.collectedStickerIDs.contains($0) }.count
        return "\(collected)/\(set.stickerIDs.count)"
    }

    func isStickerSetComplete(_ set: SnakeStickerSet) -> Bool {
        set.stickerIDs.allSatisfy { progress.collectedStickerIDs.contains($0) }
    }

    func isLevelUnlocked(_ level: SnakeRouteLevel) -> Bool {
        progress.unlockedAreaIDs.contains(level.area)
    }

    func setSoundEnabled(_ isEnabled: Bool) {
        settings.soundEnabled = isEnabled
        saveSettings()
        message = isEnabled ? "音效已打开" : "音效已关闭"
        if isEnabled {
            playSound(.button)
        }
    }

    func setFollowsSystemMute(_ isEnabled: Bool) {
        settings.followsSystemMute = isEnabled
        soundPlayer.updateSystemMuteBehavior(isEnabled)
        saveSettings()
        message = isEnabled ? "会跟随系统静音" : "会单独播放游戏音效"
        playSound(.button)
    }

    func setReduceMotion(_ isEnabled: Bool) {
        settings.reduceMotion = isEnabled
        saveSettings()
        message = isEnabled ? "动效会更轻柔" : "动效恢复正常"
        playSound(.button)
    }

    func setLowReadingMode(_ isEnabled: Bool) {
        settings.lowReadingMode = isEnabled
        saveSettings()
        message = isEnabled ? "已切换为短文案" : "已恢复完整提示"
        playSound(.button)
    }

    #if DEBUG
    func prepareRouteStepForTesting(level: SnakeRouteLevel, snake: [GridPoint], direction: SnakeDirection) {
        guard let index = levels.firstIndex(where: { $0.id == level.id }) else { return }
        stopTimers()
        gameMode = .starlightRoute
        currentLevelIndex = index
        self.snake = snake
        self.direction = direction
        pendingDirection = direction
        score = 0
        snacksEaten = 0
        elapsed = 0
        routeCheckpointIndex = 1
        snack = nextSnack()
        status = .playing
        message = currentLevel.lesson
    }

    func advanceOneStepForTesting() {
        step()
    }
    #endif

    private func resetBoard() {
        snake = gameMode == .classic ? SnakeKidsEngine.startingSnake : SnakeKidsEngine.startingSnake(for: currentLevel)
        direction = .right
        pendingDirection = .right
        score = 0
        snacksEaten = 0
        elapsed = 0
        routeCheckpointIndex = 1
        snack = nextSnack()
        status = .ready
        message = gameMode == .classic ? "吃到点心，让彩虹小蛇慢慢长大" : currentLevel.lesson
    }

    private func startTimers() {
        stopTimers()
        moveTimer = Timer.scheduledTimer(withTimeInterval: difficulty.tickInterval, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.step()
            }
        }
        clockTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self, self.status == .playing else { return }
                self.elapsed += 1
                self.saveSession()
            }
        }
    }

    private func stopTimers() {
        moveTimer?.invalidate()
        clockTimer?.invalidate()
        moveTimer = nil
        clockTimer = nil
    }

    private func step() {
        guard status == .playing, let head = snake.first else { return }
        direction = pendingDirection

        guard let nextHead = SnakeKidsEngine.nextHead(
            from: head,
            direction: direction,
            wraps: gameMode == .classic && difficulty.wrapsAroundWalls
        ) else {
            softBump("边边到啦，换个方向试试")
            return
        }

        if Set(currentObstacles.map(\.point)).contains(nextHead) {
            softBump("这里有\(obstacleTitle(at: nextHead))，换条小路吧")
            return
        }

        var nextSnake = snake
        let ateSnack = nextHead == snack?.point
        if !ateSnack {
            nextSnake.removeLast()
        }

        if nextSnake.contains(nextHead) {
            softBump("彩虹小蛇绕到自己啦，慢慢转弯")
            return
        }

        nextSnake.insert(nextHead, at: 0)
        snake = nextSnake
        saveSession()

        guard ateSnack else { return }

        snacksEaten += 1
        score += snack?.kind.points ?? 0
        playSound(.snack)

        if gameMode == .starlightRoute {
            advanceRoute()
        } else {
            message = "吃到了\(snack?.kind.title ?? "点心")"
            snack = nextSnack()
            saveSession()

            if snack == nil {
                endGame("星光果园全部收集完成")
            }
        }
    }

    private func advanceRoute() {
        routeCheckpointIndex += 1

        guard routeCheckpointIndex < currentLevel.route.count else {
            completeCurrentLevel()
            return
        }

        message = "很好，继续沿着亮亮的小路"
        snack = nextSnack()
        saveSession()
    }

    private func completeCurrentLevel() {
        stopTimers()
        status = .gameOver
        let alreadyCompleted = progress.completedLevelIDs.contains(currentLevel.id)
        let alreadyCollectedSticker = progress.collectedStickerIDs.contains(currentLevel.sticker.id)
        progress.complete(level: currentLevel)
        if alreadyCompleted || alreadyCollectedSticker {
            progress.addStarlightShard()
        }
        let unlockedAreaCount = progress.unlockedAreaIDs.count
        refreshUnlockedAreas()
        let newRewardTitles = refreshStickerSetRewards()
        let didUnlockArea = progress.unlockedAreaIDs.count > unlockedAreaCount
        saveProgress()
        if let rewardTitle = newRewardTitles.first {
            message = "套组完成，解锁\(rewardTitle)"
        } else if alreadyCompleted || alreadyCollectedSticker {
            message = "贴纸已收集，得到星光碎片"
        } else {
            message = "收集到\(currentLevel.sticker.title)贴纸"
        }
        if !alreadyCollectedSticker {
            playSound(.sticker)
        }
        playSound(didUnlockArea ? .areaUnlock : .levelComplete)
        clearSavedSession()
        appendRecord()
    }

    private func endGame(_ reason: String) {
        stopTimers()
        status = .gameOver
        message = reason
        playSound(.levelComplete)
        clearSavedSession()
        appendRecord()
    }

    private func appendRecord() {
        let record = SnakeRoundRecord(
            id: UUID(),
            score: score,
            length: snake.count,
            snacks: snacksEaten,
            difficulty: difficulty,
            duration: elapsed,
            date: Date()
        )
        stats.append(record)
        saveStats()
    }

    private func softBump(_ text: String) {
        message = text
        playSound(.bump)
    }

    private func obstacleTitle(at point: GridPoint) -> String {
        currentObstacles.first { $0.point == point }?.kind.title ?? "小障碍"
    }

    private func nextSnack() -> Snack? {
        switch gameMode {
        case .classic:
            return SnakeKidsEngine.randomSnack(excluding: Set(snake))
        case .starlightRoute:
            guard routeCheckpointIndex < currentLevel.route.count else { return nil }
            return Snack(point: currentLevel.route[routeCheckpointIndex], kind: .star)
        }
    }

    private func loadStats() {
        guard let data = UserDefaults.standard.data(forKey: statsKey) else { return }
        do {
            stats = try JSONDecoder().decode(SnakeStats.self, from: data)
        } catch {
            stats = SnakeStats()
        }
    }

    private func saveStats() {
        guard let data = try? JSONEncoder().encode(stats) else { return }
        UserDefaults.standard.set(data, forKey: statsKey)
    }

    private func loadProgress() {
        guard let data = UserDefaults.standard.data(forKey: progressKey) else { return }
        do {
            progress = try JSONDecoder().decode(SnakeProgress.self, from: data)
        } catch {
            progress = SnakeProgress()
        }
    }

    private func refreshUnlockedAreas() {
        guard let firstArea = orchardAreas.first else { return }
        progress.unlockArea(firstArea.id)

        var didUnlockArea = true
        while didUnlockArea {
            didUnlockArea = false
            for index in orchardAreas.indices.dropLast() {
                let area = orchardAreas[index]
                let nextArea = orchardAreas[index + 1]
                guard progress.unlockedAreaIDs.contains(area.id),
                      !progress.unlockedAreaIDs.contains(nextArea.id),
                      isAreaComplete(area)
                else { continue }

                progress.unlockArea(nextArea.id)
                didUnlockArea = true
            }
        }
    }

    @discardableResult
    private func refreshStickerSetRewards() -> [String] {
        var newRewardTitles: [String] = []

        for set in stickerSets where isStickerSetComplete(set) && !progress.unlockedRewardIDs.contains(set.id) {
            progress.unlockReward(set.id)
            newRewardTitles.append(set.rewardTitle)
        }

        return newRewardTitles
    }

    private func saveProgress() {
        guard let data = try? JSONEncoder().encode(progress) else { return }
        UserDefaults.standard.set(data, forKey: progressKey)
    }

    private func loadSettings() {
        guard let data = UserDefaults.standard.data(forKey: settingsKey) else { return }
        do {
            settings = try JSONDecoder().decode(SnakeSettings.self, from: data)
        } catch {
            settings = SnakeSettings()
        }
    }

    private func saveSettings() {
        guard let data = try? JSONEncoder().encode(settings) else { return }
        UserDefaults.standard.set(data, forKey: settingsKey)
    }

    private func restoreSavedSession() -> Bool {
        guard let data = UserDefaults.standard.data(forKey: sessionKey),
              let snapshot = try? JSONDecoder().decode(SnakeSessionSnapshot.self, from: data)
        else { return false }

        switch snapshot.gameMode {
        case .classic:
            guard snapshot.isClassicPracticeRestorable else {
                clearSavedSession()
                return false
            }

            gameMode = .classic
            snake = snapshot.snake
            snack = snapshot.snack
            direction = snapshot.direction
            pendingDirection = snapshot.pendingDirection
            score = snapshot.score
            snacksEaten = snapshot.snacksEaten
            elapsed = snapshot.elapsed
            routeCheckpointIndex = 1
            status = .paused
            message = "已恢复上次练习，点开始继续"
            return true
        case .starlightRoute:
            guard let levelID = snapshot.levelID,
                  let index = levels.firstIndex(where: { $0.id == levelID }),
                  isLevelUnlocked(levels[index])
            else {
                clearSavedSession()
                return false
            }

            gameMode = .starlightRoute
            currentLevelIndex = index
            resetBoard()
            status = .ready
            message = "已回到\(currentLevel.title)入口"
            saveSession(isImmediate: true)
            return true
        }
    }

    /// 会话落盘间隔：高频写入（每步移动、每秒计时）合并为最多约 2 秒一次。
    private static let sessionSaveInterval: TimeInterval = 2

    /// 高频调用走合并写；关键节点（暂停、切换关卡、恢复存档等）
    /// 传 `isImmediate: true` 取消挂起的合并写并立即落盘。
    private func saveSession(isImmediate: Bool = false) {
        guard status == .playing || status == .paused || status == .ready else { return }
        pendingSessionSaveTask?.cancel()
        pendingSessionSaveTask = nil

        let now = Date()
        let sinceLastSave = now.timeIntervalSince(lastSessionSaveAt)
        guard !isImmediate, sinceLastSave < Self.sessionSaveInterval else {
            lastSessionSaveAt = now
            writeSessionSnapshot()
            return
        }
        scheduleDeferredSessionSave(after: Self.sessionSaveInterval - sinceLastSave)
    }

    private func scheduleDeferredSessionSave(after delay: TimeInterval) {
        guard pendingSessionSaveTask == nil else { return }
        pendingSessionSaveTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(delay))
            guard let self, !Task.isCancelled else { return }
            self.pendingSessionSaveTask = nil
            self.saveSession(isImmediate: true)
        }
    }

    private func writeSessionSnapshot() {
        let snapshot = SnakeSessionSnapshot(
            gameMode: gameMode,
            levelID: gameMode == .starlightRoute ? currentLevel.id : nil,
            snake: snake,
            snack: snack,
            direction: direction,
            pendingDirection: pendingDirection,
            score: score,
            snacksEaten: snacksEaten,
            elapsed: elapsed
        )
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        UserDefaults.standard.set(data, forKey: sessionKey)
    }

    private func clearSavedSession() {
        UserDefaults.standard.removeObject(forKey: sessionKey)
    }

    private func playSound(_ cue: SnakeSoundCue) {
        soundPlayer.play(cue, settings: settings)
    }
}
