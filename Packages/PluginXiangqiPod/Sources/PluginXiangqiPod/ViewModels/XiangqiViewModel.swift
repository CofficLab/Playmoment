import Foundation

@MainActor
public final class XiangqiViewModel: ObservableObject {
    @Published private(set) var board = XiangqiEngine.initialBoard()
    @Published private(set) var sideToMove: XiangqiSide = .red
    @Published private(set) var selected: XiangqiPoint?
    @Published private(set) var legalTargets = Set<XiangqiPoint>()
    @Published private(set) var status: XiangqiStatus = .playing
    @Published private(set) var history: [XiangqiMove] = []
    @Published private(set) var isThinking = false
    @Published private(set) var guidanceText = "点一颗棋子，星星会照亮能走的位置。"
    @Published private(set) var ruleWarningText: String?
    @Published private(set) var reviewTargets = Set<XiangqiPoint>()
    @Published private(set) var academyProgress = XiangqiAcademyProgress()
    @Published private(set) var pendingChildConfirmation: XiangqiChildConfirmation?
    @Published private(set) var audioSettings: XiangqiAudioSettings
    @Published private(set) var selectedEndgamePuzzleID: String?
    @Published var showLegalTargets = true
    @Published var lowReadingMode = false
    @Published var mode: XiangqiMode = .humanVsAI {
        didSet {
            guard oldValue != mode, !isRestoring else { return }
            if mode == .humanVsAI {
                aiLevel = .casual
            }
            newGame()
        }
    }
    @Published var aiLevel: XiangqiAILevel = .casual {
        didSet {
            guard oldValue != aiLevel, !isRestoring else { return }
            persist()
            scheduleAIIfNeeded()
        }
    }

    private let defaults: UserDefaults
    private let saveKey: String
    private let academyProgressKey: String
    private let audioSettingsKey: String
    private let feedback: XiangqiFeedbackPerforming
    private let audio: XiangqiAudioPerforming
    private var aiTask: Task<Void, Never>?
    private var endAlertDismissed = false
    private var isRestoring = false

    var academyLessons: [XiangqiAcademyLesson] { XiangqiAcademyEngine.lessons }
    var endgamePuzzles: [XiangqiEndgamePuzzle] { XiangqiEndgamePuzzleEngine.puzzles }
    var selectedLesson: XiangqiAcademyLesson? {
        academyProgress.selectedLessonID.flatMap(XiangqiAcademyEngine.lesson(id:))
    }
    var selectedEndgamePuzzle: XiangqiEndgamePuzzle? {
        selectedEndgamePuzzleID.flatMap(XiangqiEndgamePuzzleEngine.puzzle(id:))
    }
    var academyProgressText: String {
        "\(academyProgress.completedLessonIDs.count)/\(academyLessons.count) 关 · \(academyProgress.starCount) 颗星"
    }
    var endgameProgressText: String {
        "\(academyProgress.completedPuzzleIDs.count)/\(endgamePuzzles.count) 题 · 本地"
    }
    var chapterProgress: [XiangqiChapterProgress] {
        XiangqiAcademyProgressStore.chapterProgress(in: academyProgress, lessons: academyLessons)
    }
    var academyMapNodes: [XiangqiAcademyMapNode] {
        XiangqiAcademyVisualSpec.areas.sorted { $0.mapOrder < $1.mapOrder }.map { visual in
            let progress = chapterProgress.first { $0.area == visual.area }
            return XiangqiAcademyMapNode(
                visual: visual,
                completedCount: progress?.completedCount ?? 0,
                totalCount: progress?.totalCount ?? 0,
                isSelected: selectedLesson?.area == visual.area
            )
        }
    }
    var progressSummaryItems: [XiangqiProgressSummaryItem] {
        [
            XiangqiProgressSummaryItem(
                id: "local-stats",
                title: "本地战绩",
                value: "\(academyProgress.localStats.gamesWon)/\(academyProgress.localStats.gamesPlayed)",
                detail: "胜局/对局",
                systemImage: "flag.checkered"
            ),
            XiangqiProgressSummaryItem(
                id: "stars",
                title: "星星",
                value: "\(academyProgress.starCount)",
                detail: "挑战奖励",
                systemImage: "star.fill"
            ),
            XiangqiProgressSummaryItem(
                id: "badges",
                title: "徽章",
                value: "\(academyProgress.earnedBadgeIDs.count)",
                detail: "棋馆收藏",
                systemImage: "seal.fill"
            ),
            XiangqiProgressSummaryItem(
                id: "themes",
                title: "主题",
                value: "\(academyProgress.unlockedThemeIDs.count)",
                detail: "已解锁",
                systemImage: "paintpalette.fill"
            )
        ]
    }
    var selectedChapterProgress: XiangqiChapterProgress? {
        guard let selectedLesson else { return nil }
        return chapterProgress.first { $0.area == selectedLesson.area }
    }
    public var canUndo: Bool { !history.isEmpty && !isThinking }
    var canShowHint: Bool { status == .playing && !isAITurn && !isThinking }
    var canReview: Bool { !history.isEmpty && !isThinking }
    var hasRuleWarning: Bool { ruleWarningText != nil }
    var displayStatusText: String {
        lowReadingMode ? XiangqiAccessibilitySpec.lowReadingStatus(from: statusText) : statusText
    }
    var displayGuidanceText: String {
        lowReadingMode ? XiangqiAccessibilitySpec.lowReadingGuidance(from: guidanceText) : guidanceText
    }
    var displayRuleWarningText: String? {
        guard let ruleWarningText else { return nil }
        return lowReadingMode ? XiangqiAccessibilitySpec.lowReadingGuidance(from: ruleWarningText) : ruleWarningText
    }
    var shouldShowEndAlert: Bool { status != .playing && !endAlertDismissed }
    var endTitle: String {
        if mode == .aiVsAI { return "观察完成" }
        return status == .won ? "\(sideToMove.opponent.kidTitle)完成啦" : "一起复盘啦"
    }
    var endMessage: String {
        if mode == .aiVsAI {
            return "这局演示结束了，可以复盘看看最后一步。"
        }
        return status == .won ? "来复盘最后一步是怎么形成威胁的。" : "棋盘走成平局，可以一起复盘最后一步。"
    }
    var isAITurn: Bool {
        guard status == .playing else { return false }
        if mode == .aiVsAI { return true }
        return mode == .humanVsAI && sideToMove == .black
    }
    var statusText: String {
        switch status {
        case .playing:
            if mode == .aiVsAI {
                return isThinking ? "电脑演示中" : "观察\(sideToMove.kidTitle)走棋"
            }
            return isThinking ? "电脑想一想" : "\(sideToMove.kidTitle)走棋"
        case .won:
            return mode == .aiVsAI ? "观察到关键一步" : "\(sideToMove.opponent.kidTitle)完成关键一步"
        case .stalemate:
            return mode == .aiVsAI ? "观察到平局" : "一起复盘平局"
        }
    }
    init(
        defaults: UserDefaults = .standard,
        saveKey: String = "XiangqiPod.savedGame",
        academyProgressKey: String = XiangqiAcademyProgressStore.defaultKey,
        audioSettingsKey: String = "XiangqiPod.audioSettings",
        feedback: XiangqiFeedbackPerforming = XiangqiFeedbackController(),
        audio: XiangqiAudioPerforming = XiangqiAudioController()
    ) {
        self.defaults = defaults
        self.saveKey = saveKey
        self.academyProgressKey = academyProgressKey
        self.audioSettingsKey = audioSettingsKey
        self.feedback = feedback
        self.audio = audio
        if let data = defaults.data(forKey: audioSettingsKey),
           let settings = try? JSONDecoder().decode(XiangqiAudioSettings.self, from: data) {
            audioSettings = settings
        } else {
            if defaults.data(forKey: audioSettingsKey) != nil { defaults.removeObject(forKey: audioSettingsKey) }
            audioSettings = XiangqiAudioSettings()
        }
        academyProgress = XiangqiAcademyProgressStore.load(defaults: defaults, key: academyProgressKey)
        restore()
        configureContinuousAudio()
        scheduleAIIfNeeded()
    }

    public func newGame() {
        aiTask?.cancel()
        board = XiangqiEngine.initialBoard()
        sideToMove = .red
        selected = nil
        legalTargets = []
        status = .playing
        history = []
        isThinking = false
        guidanceText = "点一颗棋子，星星会照亮能走的位置。"
        ruleWarningText = nil
        reviewTargets = []
        selectedEndgamePuzzleID = nil
        endAlertDismissed = false
        persist()
        scheduleAIIfNeeded()
    }
    func requestNewGame() {
        playAudio(.buttonTap)
        if history.isEmpty && selected == nil && status == .playing {
            newGame()
            return
        }
        pendingChildConfirmation = XiangqiChildConfirmation(kind: .resetGame, targetLessonID: nil)
    }
    func dismissEndAlert() {
        endAlertDismissed = true
    }

    func reviewLastMove() {
        playAudio(.buttonTap)
        guard let move = history.last else {
            guidanceText = "还没有可以复盘的脚印。"
            return
        }
        clearRuleWarning()
        endAlertDismissed = true
        selected = move.from
        legalTargets = [move.to]
        reviewTargets = reviewTargets(after: move)
        guidanceText = reviewText(after: move)
    }

    func startLesson(_ lesson: XiangqiAcademyLesson) {
        academyProgress.selectedLessonID = lesson.id
        selectedEndgamePuzzleID = nil
        saveAcademyProgress()
        selected = nil
        legalTargets = []
        reviewTargets = []
        clearRuleWarning()
        guidanceText = XiangqiAcademyEngine.lessonStartText(for: lesson)
    }

    func startEndgamePuzzle(_ puzzle: XiangqiEndgamePuzzle) {
        aiTask?.cancel()
        isRestoring = true
        mode = .humanVsHuman
        isRestoring = false
        board = puzzle.board
        sideToMove = puzzle.sideToMove
        selected = nil
        legalTargets = []
        status = XiangqiEngine.status(on: board, sideToMove: sideToMove, history: [])
        history = []
        isThinking = false
        reviewTargets = []
        clearRuleWarning()
        endAlertDismissed = false
        selectedEndgamePuzzleID = puzzle.id
        guidanceText = XiangqiEndgamePuzzleEngine.startText(for: puzzle)
        persist()
    }

    func requestStartLesson(_ lesson: XiangqiAcademyLesson) {
        playAudio(.buttonTap)
        guard let selectedLesson, selectedLesson.id != lesson.id else {
            startLesson(lesson)
            return
        }
        pendingChildConfirmation = XiangqiChildConfirmation(kind: .leaveLesson, targetLessonID: lesson.id)
    }

    func cancelChildConfirmation() {
        playAudio(.buttonTap)
        pendingChildConfirmation = nil
    }

    func confirmChildConfirmation() {
        guard let confirmation = pendingChildConfirmation else { return }
        pendingChildConfirmation = nil
        switch confirmation.kind {
        case .resetGame:
            newGame()
        case .leaveLesson:
            if let lessonID = confirmation.targetLessonID,
               let lesson = XiangqiAcademyEngine.lesson(id: lessonID) {
                startLesson(lesson)
            }
        }
    }

    func completeSelectedLesson() {
        playAudio(.buttonTap)
        guard let lesson = selectedLesson else {
            showRuleWarning("先从棋馆课堂选一关。")
            return
        }
        clearRuleWarning()
        let wasCompleted = isLessonCompleted(lesson)
        let badgeTitle = XiangqiAcademyEngine.badge(id: lesson.rewardBadgeID)?.title ?? "棋馆徽章"
        XiangqiAcademyProgressStore.complete(lesson, in: &academyProgress, stars: 1)
        saveAcademyProgress()
        guidanceText = XiangqiAcademyEngine.lessonCompletionText(
            for: lesson,
            badgeTitle: badgeTitle,
            starCount: academyProgress.starCount,
            alreadyCompleted: wasCompleted
        )
        playAudio(.lessonComplete)
    }

    func isLessonCompleted(_ lesson: XiangqiAcademyLesson) -> Bool {
        academyProgress.completedLessonIDs.contains(lesson.id)
    }

    func isEndgamePuzzleCompleted(_ puzzle: XiangqiEndgamePuzzle) -> Bool {
        academyProgress.completedPuzzleIDs.contains(puzzle.id)
    }

    func showHint() {
        playAudio(.buttonTap)
        guard canShowHint,
              let move = XiangqiEngine.chooseMove(on: board, side: sideToMove, level: .balanced, history: history) else {
            showRuleWarning("现在没有安全提示，先观察小将军是不是有危险。")
            return
        }
        clearRuleWarning()
        selected = move.from
        legalTargets = [move.to]
        reviewTargets = []
        guidanceText = hintText(for: move)
    }

    func tap(row: Int, col: Int) {
        guard status == .playing, !isAITurn, (0..<10).contains(row), (0..<9).contains(col) else { return }
        let point = XiangqiPoint(row: row, col: col)
        if let selected, legalTargets.contains(point),
           let move = XiangqiEngine.legalMoves(from: selected, on: board, side: sideToMove, history: history).first(where: { $0.to == point }) {
            make(move)
            return
        }
        reviewTargets = []
        if board[row][col]?.side == sideToMove {
            clearRuleWarning()
            selected = point
            legalTargets = Set(XiangqiEngine.legalMoves(from: point, on: board, side: sideToMove, history: history).map(\.to))
            feedback.perform(.selection)
            playAudio(.pieceSelected)
            guidanceText = legalTargets.isEmpty ? "这颗棋现在没有安全路线，换一颗看看。" : "星星点亮的地方可以走。"
        } else {
            showRuleWarning(selected == nil ? "轮到\(sideToMove.kidTitle)啦，先点自己的棋子。" : "这一步还不安全，看看星星点亮的位置。")
            selected = nil
            legalTargets = []
        }
    }

    public func undo() {
        guard canUndo else { return }
        aiTask?.cancel()
        let count = mode == .humanVsAI && history.count > 1 ? 2 : 1
        history = Array(history.dropLast(min(count, history.count)))
        rebuild()
        persist()
        playAudio(.undo)
        scheduleAIIfNeeded()
    }

    func setAudioMuted(_ isMuted: Bool) {
        audioSettings.isMuted = isMuted
        saveAudioSettings()
        configureContinuousAudio()
    }

    func setAudioVolume(_ volume: Double) {
        audioSettings.volume = XiangqiAudioSettings.clampedVolume(volume)
        saveAudioSettings()
        configureContinuousAudio()
    }

    func setRespectsSystemSilence(_ respectsSystemSilence: Bool) {
        audioSettings.respectsSystemSilence = respectsSystemSilence
        saveAudioSettings()
        configureContinuousAudio()
    }

    // swiftlint:disable:next cyclomatic_complexity
    func configureForReleaseScreenshot(_ scenario: XiangqiReleaseScreenshotScenario) {
        aiTask?.cancel()
        setAudioMuted(true)
        showLegalTargets = true; lowReadingMode = scenario.platform == .iPhone
        clearRuleWarning()
        reviewTargets = []; selected = nil; legalTargets = []
        endAlertDismissed = true

        switch scenario.scene {
        case .mainBoard:
            configureHumanScreenshotGame(); tap(row: 6, col: 4)
            guidanceText = "星星已经点亮，小红将军正在找安全路线。"
        case .endgame:
            guard let puzzle = endgamePuzzles.first else { return }
            startEndgamePuzzle(puzzle); showHint()
            guidanceText = "星河残局台已打开，先观察第一步星光。"
        case .lessonReward:
            guard let lesson = academyLessons.first else { return }
            startLesson(lesson); completeSelectedLesson()
        case .parentChild:
            configureHumanScreenshotGame()
            [(6, 0), (5, 0), (3, 0), (4, 0)].forEach { tap(row: $0.0, col: $0.1) }
            guidanceText = "亲子轮流走棋，棋盘会留下小脚印。"
        case .lessonFlow:
            if let lesson = academyLessons.dropFirst().first ?? academyLessons.first { startLesson(lesson) }
            guidanceText = "卡拉克带路，先完成一小步，再拿星星奖励。"
        case .growthRecord:
            academyLessons.prefix(3).forEach { XiangqiAcademyProgressStore.complete($0, in: &academyProgress, stars: 1) }
            if let puzzle = endgamePuzzles.first { _ = XiangqiAcademyProgressStore.complete(puzzle, in: &academyProgress) }
            academyProgress.localStats = XiangqiLocalStats(gamesPlayed: 4, gamesWon: 2)
            saveAcademyProgress()
            guidanceText = "星星、徽章和主题都保存在本机成长记录里。"
        }
    }

    func piece(row: Int, col: Int) -> XiangqiPiece? { board[row][col] }
    func isSelected(row: Int, col: Int) -> Bool { selected == XiangqiPoint(row: row, col: col) }
    func isTarget(row: Int, col: Int) -> Bool { showLegalTargets && legalTargets.contains(XiangqiPoint(row: row, col: col)) }
    func isReviewTarget(row: Int, col: Int) -> Bool { reviewTargets.contains(XiangqiPoint(row: row, col: col)) }
    func isLastMoveEndpoint(row: Int, col: Int) -> Bool {
        guard let move = history.last else { return false }
        let point = XiangqiPoint(row: row, col: col)
        return move.from == point || move.to == point
    }
    func accessibilityLabel(row: Int, col: Int) -> String {
        let point = XiangqiPoint(row: row, col: col)
        guard let piece = board[row][col] else { return "\(point.accessibilityTitle)，空位" }
        return "\(point.accessibilityTitle)，\(piece.side.title)\(piece.kind.kidName)"
    }

    private func make(_ move: XiangqiMove) {
        let puzzleToComplete = selectedEndgamePuzzle
        if let puzzleToComplete, history.isEmpty, move != puzzleToComplete.solution {
            selected = nil
            legalTargets = []
            showRuleWarning("这题先找第一步星光，再观察一次。")
            return
        }
        if let violation = XiangqiEngine.repetitionViolation(for: move, on: board, history: history) {
            selected = nil
            legalTargets = []
            showRuleWarning(violation.childMessage)
            return
        }
        board = XiangqiEngine.apply(move, on: board)
        history.append(move)
        feedback.perform(.movePlaced)
        playAudio(.piecePlaced)
        sideToMove = sideToMove.opponent
        selected = nil
        legalTargets = []
        status = XiangqiEngine.status(on: board, sideToMove: sideToMove, history: history)
        playStatusAudio()
        reviewTargets = []
        clearRuleWarning()
        if status != .playing { endAlertDismissed = false }
        guidanceText = guidance(after: move)
        if let puzzleToComplete, history.count == 1 {
            let wasCompleted = isEndgamePuzzleCompleted(puzzleToComplete)
            _ = XiangqiAcademyProgressStore.complete(puzzleToComplete, in: &academyProgress)
            saveAcademyProgress()
            guidanceText = XiangqiEndgamePuzzleEngine.completionText(for: puzzleToComplete, alreadyCompleted: wasCompleted)
            playAudio(.lessonComplete)
        }
        persist()
        scheduleAIIfNeeded()
    }

    private func scheduleAIIfNeeded() {
        guard isAITurn, !isThinking else { return }
        aiTask?.cancel()
        let budget = XiangqiAIBudget.budget(for: aiLevel, mode: mode)
        aiTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(budget.visibleDelayMilliseconds))
            await self?.playAI(budget: budget)
        }
    }

    private func playAI(budget: XiangqiAIBudget) async {
        guard isAITurn, !Task.isCancelled else { return }
        let snapshotBoard = board
        let snapshotSide = sideToMove
        let snapshotHistory = history
        let snapshotLevel = aiLevel
        isThinking = true
        let move = await XiangqiEngine.chooseMoveAsync(
            on: snapshotBoard,
            side: snapshotSide,
            level: snapshotLevel,
            history: snapshotHistory,
            maxDecisionMilliseconds: budget.maxDecisionMilliseconds
        )
        guard !Task.isCancelled,
              isAITurn,
              board == snapshotBoard,
              sideToMove == snapshotSide,
              history == snapshotHistory else {
            isThinking = false
            return
        }
        isThinking = false
        if let move {
            make(move)
        } else {
            status = XiangqiEngine.status(on: board, sideToMove: sideToMove, history: history)
            persist()
        }
    }

    private func rebuild() {
        board = selectedEndgamePuzzle?.board ?? XiangqiEngine.initialBoard()
        sideToMove = selectedEndgamePuzzle?.sideToMove ?? .red
        let moves = history
        history = []
        for move in moves {
            board = XiangqiEngine.apply(move, on: board)
            history.append(move)
            sideToMove = sideToMove.opponent
        }
        selected = nil
        legalTargets = []
        status = XiangqiEngine.status(on: board, sideToMove: sideToMove, history: history)
        isThinking = false
        reviewTargets = []
        ruleWarningText = nil
        endAlertDismissed = status == .playing
        guidanceText = history.last.map(guidance(after:)) ?? "点一颗棋子，星星会照亮能走的位置。"
    }

    private func persist() {
        let state = XiangqiSavedState(board: board, sideToMove: sideToMove, status: status, history: history, mode: mode, aiLevel: aiLevel, selectedEndgamePuzzleID: selectedEndgamePuzzleID)
        guard let data = try? JSONEncoder().encode(state) else { return }
        defaults.set(data, forKey: saveKey)
    }
    private func saveAcademyProgress() {
        XiangqiAcademyProgressStore.save(academyProgress, defaults: defaults, key: academyProgressKey)
    }
    private func saveAudioSettings() {
        guard let data = try? JSONEncoder().encode(audioSettings) else { return }
        defaults.set(data, forKey: audioSettingsKey)
    }

    private func restore() {
        guard let data = defaults.data(forKey: saveKey) else { return }
        guard let state = try? JSONDecoder().decode(XiangqiSavedState.self, from: data) else {
            defaults.removeObject(forKey: saveKey); return
        }
        guard state.isRestorable else {
            defaults.removeObject(forKey: saveKey)
            return
        }
        isRestoring = true
        defer { isRestoring = false }
        board = state.board
        sideToMove = state.sideToMove
        status = state.status
        history = state.history
        mode = state.mode
        aiLevel = state.aiLevel
        selectedEndgamePuzzleID = state.selectedEndgamePuzzleID.flatMap { XiangqiEndgamePuzzleEngine.puzzle(id: $0)?.id }
        reviewTargets = []
        ruleWarningText = nil
        endAlertDismissed = status == .playing
        guidanceText = history.last.map(guidance(after:)) ?? "点一颗棋子，星星会照亮能走的位置。"
    }

    private func clearRuleWarning() {
        ruleWarningText = nil
    }

    private func showRuleWarning(_ message: String) {
        feedback.perform(.invalidMove)
        playAudio(.illegalMove)
        ruleWarningText = message
        guidanceText = message
    }

    private func playAudio(_ event: XiangqiAudioEvent) {
        audio.play(event, settings: audioSettings)
    }

    private func configureContinuousAudio() {
        audio.setLoops(XiangqiAudioLoop.allCases, settings: audioSettings)
    }

    private func playStatusAudio() {
        switch status {
        case .playing:
            if XiangqiEngine.isGeneralInCheck(sideToMove, on: board) {
                playAudio(.check)
            }
        case .won:
            playAudio(.victory)
        case .stalemate:
            playAudio(.draw)
        }
    }

    private func configureHumanScreenshotGame() {
        isRestoring = true
        mode = .humanVsHuman
        aiLevel = .casual
        isRestoring = false
        newGame()
    }

    private func guidance(after move: XiangqiMove) -> String {
        if mode == .aiVsAI {
            if status == .won {
                return "\(move.piece.side.kidTitle)走出关键一步，来观察最后的威胁。"
            }
            if status == .stalemate {
                return "演示走成平局，适合一起看看还有哪些路线。"
            }
            if move.captured != nil {
                return "观察到一次吃子，也看看小将军是否安全。"
            }
            return "观察\(sideToMove.kidTitle)下一步会怎么走。"
        }
        if status == .won {
            return "\(move.piece.side.kidTitle)完成将军，来复盘看看关键一步。"
        }
        if status == .stalemate {
            return "棋盘走成平局啦，一起看看哪里可以换个办法。"
        }
        if move.captured != nil {
            return "吃到棋子了，也要看看小将军是不是安全。"
        }
        return "好棋，轮到\(sideToMove.kidTitle)观察棋盘。"
    }

    private func hintText(for move: XiangqiMove) -> String {
        let next = XiangqiEngine.apply(move, on: board)
        let route = "\(move.piece.symbol)可以从\(move.from.notation)走到\(move.to.notation)"
        if XiangqiEngine.isGeneralInCheck(sideToMove, on: board) {
            return "\(route)，保护小将军。"
        }
        if XiangqiEngine.isGeneralInCheck(sideToMove.opponent, on: next) {
            return "\(route)，这样能将军。"
        }
        if let captured = move.captured {
            return "\(route)，可以吃到\(captured.symbol)。"
        }
        return "\(route)，先占一个更安全的位置。"
    }

    private func reviewText(after move: XiangqiMove) -> String {
        if status == .won {
            return "\(move.piece.symbol)走到\(move.to.notation)形成关键威胁，星星标出可以观察的应将位置。"
        }
        if XiangqiEngine.isGeneralInCheck(sideToMove, on: board) {
            return "\(move.piece.symbol)走到\(move.to.notation)正在将军，先找能保护小将军的位置。"
        }
        if let captured = move.captured {
            return "\(move.piece.symbol)从\(move.from.notation)走到\(move.to.notation)，吃到了\(captured.symbol)。"
        }
        return "\(move.piece.symbol)从\(move.from.notation)走到\(move.to.notation)，这是刚才的脚印。"
    }

    private func reviewTargets(after move: XiangqiMove) -> Set<XiangqiPoint> {
        if XiangqiEngine.isGeneralInCheck(sideToMove, on: board) || status == .won {
            return Set(XiangqiEngine.legalMoves(on: board, side: sideToMove, history: history).map(\.to))
        }
        return [move.from, move.to]
    }
}
