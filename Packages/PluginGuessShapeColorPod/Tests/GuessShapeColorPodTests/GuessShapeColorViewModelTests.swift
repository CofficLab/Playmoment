import Foundation
import Testing

@testable import PluginGuessShapeColorPod

/// 对局状态机：开始 / 暂停 / 继续 / 记录结果 / 成绩持久化
@Suite("GuessShapeColorViewModel / 对局状态机", .serialized)
@MainActor
struct GuessShapeColorViewModelTests {
    private static let statsKey = "GuessShapeColorPod.stats.v1"

    /// 新建 VM 前先清掉持久化成绩，避免用例之间互相污染。
    private func makeCleanViewModel() -> GuessShapeColorViewModel {
        UserDefaults.standard.removeObject(forKey: Self.statsKey)
        return GuessShapeColorViewModel()
    }

    @Test("初始为暂停态且未开始计时")
    func initialStateIsPaused() {
        let vm = makeCleanViewModel()

        #expect(vm.status == .paused)
        #expect(vm.isRunning == false)
        #expect(vm.elapsed == 0)
        #expect(vm.showsAnswer == false)
        #expect(vm.stats.totalRounds == 0)
        #expect(vm.message == "选择模式后开始一轮描述和猜测")
    }

    @Test("开始新一轮会切换为进行中并重置计时")
    func startRoundEntersPlayingState() {
        let vm = makeCleanViewModel()
        vm.startRound()

        #expect(vm.status == .playing)
        #expect(vm.isRunning)
        #expect(vm.elapsed == 0)
        #expect(vm.showsAnswer == false)
        #expect(vm.message == vm.mode.prompt)
    }

    @Test("连续开题不会重复同一道题")
    func consecutiveRoundsUseDifferentItems() {
        let vm = makeCleanViewModel()
        var seen = Set<String>()

        for _ in 0..<5 {
            vm.startRound()
            seen.insert(vm.currentItem.id)
        }

        #expect(seen.count == 5, "连续 5 轮出现了重复题目：\(seen)")
    }

    @Test("暂停与继续在进行态之间来回切换")
    func pauseOrResumeTogglesState() {
        let vm = makeCleanViewModel()
        vm.startRound()

        vm.pauseOrResume()
        #expect(vm.status == .paused)
        #expect(vm.isRunning == false)
        #expect(vm.message == "已暂停，可以继续或直接进入下一题")

        vm.pauseOrResume()
        #expect(vm.status == .playing)
        #expect(vm.isRunning)
        #expect(vm.message == vm.mode.prompt)
    }

    @Test("暂停态下调用继续也是恢复为进行中")
    func resumeFromPausedStartsPlaying() {
        let vm = makeCleanViewModel()
        #expect(vm.status == .paused)

        vm.pauseOrResume()
        #expect(vm.status == .playing)
    }

    @Test("记录答对会写入成绩并自动进入下一题")
    func recordingCorrectUpdatesStats() {
        let vm = makeCleanViewModel()
        vm.startRound()
        let answeredItem = vm.currentItem

        vm.recordCorrect()

        #expect(vm.stats.totalRounds == 1)
        #expect(vm.stats.correctRounds == 1)
        #expect(vm.stats.currentStreak == 1)
        #expect(vm.message == "已记录答对：\(answeredItem.name)")
        #expect(vm.status == .playing, "记录后应自动开始下一题")
    }

    @Test("记录不会与跳过分别累加对应计数")
    func recordingMissedAndSkipped() {
        let vm = makeCleanViewModel()

        vm.startRound()
        let missedItem = vm.currentItem
        vm.recordMissed()
        #expect(vm.stats.missedRounds == 1)
        #expect(vm.stats.currentStreak == 0)
        #expect(vm.message == "已记录不会：\(missedItem.name)")

        vm.startRound()
        let skippedItem = vm.currentItem
        vm.skipRound()
        #expect(vm.stats.skippedRounds == 1)
        #expect(vm.message == "已跳过：\(skippedItem.name)")
        #expect(vm.stats.totalRounds == 2)
    }

    @Test("清空成绩后统计归零并提示已清空")
    func resetStatsClearsEverything() {
        let vm = makeCleanViewModel()
        vm.startRound()
        vm.recordCorrect()
        #expect(vm.stats.totalRounds == 1)

        vm.resetStats()

        #expect(vm.stats.totalRounds == 0)
        #expect(vm.stats.correctRounds == 0)
        #expect(vm.message == "成绩已清空")
    }

    @Test("成绩会持久化，新实例可以恢复")
    func statsPersistAcrossInstances() {
        let first = makeCleanViewModel()
        first.startRound()
        first.recordCorrect()
        let expectedTotal = first.stats.totalRounds

        let second = GuessShapeColorViewModel()
        #expect(second.stats.totalRounds == expectedTotal)
        #expect(second.stats.correctRounds == 1)

        UserDefaults.standard.removeObject(forKey: Self.statsKey)
    }

    @Test("持久化内容损坏时回退为空成绩")
    func corruptedPersistedStatsFallBackToEmpty() {
        UserDefaults.standard.set(Data("not-json".utf8), forKey: Self.statsKey)
        defer { UserDefaults.standard.removeObject(forKey: Self.statsKey) }

        let vm = GuessShapeColorViewModel()

        #expect(vm.stats.totalRounds == 0)
        #expect(vm.stats.records.isEmpty)
    }

    @Test("模式切换会改变提示文案")
    func modeDrivesPromptText() {
        let vm = makeCleanViewModel()
        vm.mode = .childDescribes
        vm.startRound()

        #expect(vm.message == GuessMode.childDescribes.prompt)
        #expect(GuessMode.parentDescribes.prompt != GuessMode.childDescribes.prompt)
    }

    @Test("状态文案随状态切换")
    func progressTextReflectsStatus() {
        let vm = makeCleanViewModel()
        #expect(vm.progressText == "已暂停")

        vm.startRound()
        #expect(vm.progressText == "本轮计时中")
    }
}
