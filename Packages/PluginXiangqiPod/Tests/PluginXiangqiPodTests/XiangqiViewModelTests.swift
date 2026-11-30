import Foundation
import Testing

@testable import PluginXiangqiPod

/// 对局视图模型：关键交互与状态机。
///
/// 覆盖儿童端真实路径：点棋 → 落子 → 悔棋 → 复盘 → 新局确认 → 残局奖励，
/// 以及低阅读文案与音频设置的持久化。全部使用独立 UserDefaults，
/// 避免污染本机存档；仅观战用例显式等待后台 AI，其余用例保持同步断言。
@Suite("XiangqiViewModel / 对局交互")
@MainActor
struct XiangqiViewModelTests {
    /// 记录音频指令的假实现，避免测试中真的播放声音。
    final class RecordingAudio: XiangqiAudioPerforming {
        var events: [XiangqiAudioEvent] = []
        var loops: [XiangqiAudioLoop] = []
        var lastSettings: XiangqiAudioSettings?

        func play(_ event: XiangqiAudioEvent, settings: XiangqiAudioSettings) {
            events.append(event)
            lastSettings = settings
        }

        func setLoops(_ loops: [XiangqiAudioLoop], settings: XiangqiAudioSettings) {
            self.loops = loops
            lastSettings = settings
        }
    }

    struct SilentFeedback: XiangqiFeedbackPerforming {
        func perform(_ event: XiangqiFeedbackEvent) {}
    }

    /// 独立存档 + 假音频，测试结束清理。
    func makeViewModel() -> (XiangqiViewModel, UserDefaults, RecordingAudio) {
        let suiteName = "XiangqiViewModelTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        let audio = RecordingAudio()
        let viewModel = XiangqiViewModel(defaults: defaults, feedback: SilentFeedback(), audio: audio)
        return (viewModel, defaults, audio)
    }

    func clean(_ defaults: UserDefaults) {
        if let domain = defaults.volatileDomainNames.first(where: { $0.hasPrefix("XiangqiViewModelTests") }) {
            defaults.removePersistentDomain(forName: domain)
        }
    }

    @Test("空存档启动：红方先走、无历史、可悔棋为假")
    func freshStart() {
        let (viewModel, defaults, _) = makeViewModel()
        defer { clean(defaults) }

        #expect(viewModel.history.isEmpty)
        #expect(viewModel.sideToMove == .red)
        #expect(viewModel.status == .playing)
        #expect(!viewModel.canUndo)
        #expect(!viewModel.canReview)
        #expect(viewModel.pendingChildConfirmation == nil)
        #expect(viewModel.selectedEndgamePuzzleID == nil)
    }

    @Test("观战模式由后台 AI 自动完成真实回合")
    func aiVsAIPlaysAutomatically() async throws {
        let (viewModel, defaults, _) = makeViewModel()
        defer {
            viewModel.mode = .humanVsHuman
            clean(defaults)
        }

        viewModel.mode = .aiVsAI
        for _ in 0..<150 where viewModel.history.isEmpty {
            try await Task.sleep(for: .milliseconds(20))
        }

        let moves = viewModel.history
        let followingSide = viewModel.sideToMove
        viewModel.mode = .humanVsHuman
        #expect(moves.count == 1)
        #expect(moves.first?.piece.side == .red)
        #expect(followingSide == .black)
    }

    @Test("点自己的棋子会点亮可走位置；点空位无选中时给出规则提醒")
    func tappingPieces() {
        let (viewModel, defaults, _) = makeViewModel()
        defer { clean(defaults) }

        viewModel.tap(row: 6, col: 0)
        #expect(viewModel.selected == XiangqiPoint(row: 6, col: 0))
        #expect(viewModel.legalTargets.contains(XiangqiPoint(row: 5, col: 0)))
        #expect(viewModel.hasRuleWarning == false)

        viewModel.newGame()
        viewModel.tap(row: 5, col: 0)
        #expect(viewModel.selected == nil)
        #expect(viewModel.hasRuleWarning)
        #expect(viewModel.ruleWarningText == "轮到小红队啦，先点自己的棋子。")
        #expect(viewModel.history.isEmpty)
    }

    @Test("落子后换边、记录历史；悔棋回到红方并可再次走子")
    func moveAndUndo() {
        let (viewModel, defaults, _) = makeViewModel()
        defer { clean(defaults) }

        viewModel.tap(row: 6, col: 0)
        viewModel.tap(row: 5, col: 0)
        #expect(viewModel.history.count == 1)
        #expect(viewModel.sideToMove == .black)
        #expect(viewModel.canUndo)
        #expect(viewModel.canReview)
        #expect(viewModel.status == .playing)

        viewModel.undo()
        #expect(viewModel.history.isEmpty)
        #expect(viewModel.sideToMove == .red)
        #expect(!viewModel.canUndo)
        #expect(viewModel.canShowHint)
    }

    @Test("有走子记录时请求新局会先要儿童确认，确认后才清空")
    func newGameNeedsChildConfirmation() {
        let (viewModel, defaults, _) = makeViewModel()
        defer { clean(defaults) }

        viewModel.tap(row: 6, col: 0)
        viewModel.tap(row: 5, col: 0)
        viewModel.requestNewGame()

        #expect(viewModel.pendingChildConfirmation?.kind == .resetGame)
        #expect(viewModel.history.count == 1)

        viewModel.confirmChildConfirmation()
        #expect(viewModel.history.isEmpty)
        #expect(viewModel.pendingChildConfirmation == nil)
    }

    @Test("低阅读模式把状态与提示映射为儿童短句")
    func lowReadingMode() {
        let (viewModel, defaults, _) = makeViewModel()
        defer { clean(defaults) }

        viewModel.lowReadingMode = false
        #expect(viewModel.displayStatusText == "小红队走棋")

        viewModel.lowReadingMode = true
        #expect(viewModel.displayStatusText == "红方走")
        #expect(viewModel.displayGuidanceText == "点棋子，看星星")
    }

    @Test("提示会选中一步推荐走法并给出文案")
    func hintSelectsRecommendedMove() {
        let (viewModel, defaults, _) = makeViewModel()
        defer { clean(defaults) }

        viewModel.showHint()
        #expect(viewModel.hasRuleWarning == false)
        #expect(viewModel.selected != nil)
        #expect(viewModel.legalTargets.count == 1)
        #expect(!viewModel.guidanceText.isEmpty)
    }

    @Test("残局台：错误首步被拦下，正确解法则点亮并发放星星")
    func endgamePuzzleCompletion() throws {
        let (viewModel, defaults, _) = makeViewModel()
        defer { clean(defaults) }

        let puzzle = try #require(XiangqiEndgamePuzzleEngine.puzzles.first)
        viewModel.startEndgamePuzzle(puzzle)
        #expect(viewModel.selectedEndgamePuzzleID == puzzle.id)
        #expect(viewModel.mode == .humanVsHuman)

        // 故意走一步非解法：应保留题目且给出引导
        let wrongPoint = puzzle.solution.to.row == 0
            ? XiangqiPoint(row: puzzle.solution.to.row + 1, col: puzzle.solution.to.col)
            : XiangqiPoint(row: puzzle.solution.to.row - 1, col: puzzle.solution.to.col)
        if viewModel.board[wrongPoint.row][wrongPoint.col]?.side != puzzle.sideToMove {
            viewModel.tap(row: wrongPoint.row, col: wrongPoint.col)
        }
        #expect(viewModel.history.isEmpty)
        #expect(viewModel.hasRuleWarning)

        viewModel.tap(row: puzzle.solution.from.row, col: puzzle.solution.from.col)
        viewModel.tap(row: puzzle.solution.to.row, col: puzzle.solution.to.col)

        #expect(viewModel.academyProgress.completedPuzzleIDs.contains(puzzle.id))
        #expect(viewModel.academyProgress.starCount > 0)
        #expect(viewModel.guidanceText.contains("收到"))
    }

    @Test("音量越界被夹取并持久化，重建模型后仍生效")
    func audioSettingsClampAndPersist() {
        let (viewModel, defaults, _) = makeViewModel()
        defer { clean(defaults) }

        viewModel.setAudioVolume(2.5)
        viewModel.setAudioMuted(true)
        #expect(viewModel.audioSettings.volume == 1)
        #expect(viewModel.audioSettings.isMuted)

        let restored = XiangqiViewModel(defaults: defaults, feedback: SilentFeedback(), audio: RecordingAudio())
        #expect(restored.audioSettings.volume == 1)
        #expect(restored.audioSettings.isMuted)
    }
}
