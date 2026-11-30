import Foundation
import KernelCore
import ProviderContentView
import SwiftUI
import Testing

@testable import PluginEmotionMatch

/// 情绪配对插件：数据模型、场景库、对局状态机与生命周期
@Suite("PluginEmotionMatch / 情绪配对插件", .serialized)
@MainActor
struct PluginEmotionMatchTests {
    // MARK: - 数据模型

    @Test("八种情绪各有标题、图标与颜色")
    func emotionKindsAreComplete() {
        #expect(EmotionKind.allCases.count == 8)

        var symbols: Set<String> = []
        var colors: Set<String> = []
        for kind in EmotionKind.allCases {
            #expect(!kind.title.isEmpty)
            #expect(!kind.symbol.isEmpty)
            #expect(kind.colorHex.count == 6)
            #expect(kind.id == kind.rawValue)
            symbols.insert(kind.symbol)
            colors.insert(kind.colorHex)
        }
        #expect(symbols.count == 8)
        #expect(colors.count == 8)
        #expect(EmotionKind.happy.title == "开心")
        #expect(EmotionKind.calm.title == "平静")
    }

    @Test("场景库覆盖全部情绪且 id 唯一")
    func scenarioLibraryCoversEveryEmotion() {
        let scenarios = EmotionMatchEngine.scenarios

        #expect(scenarios.count == 16)
        #expect(Set(scenarios.map(\.id)).count == scenarios.count)
        #expect(Set(scenarios.map(\.emotion)) == Set(EmotionKind.allCases))
        #expect(scenarios.allSatisfy { !$0.title.isEmpty && !$0.detail.isEmpty && !$0.icon.isEmpty })
    }

    @Test("生成对局返回指定数量的场景与表情卡")
    func makeRoundBuildsRequestedPairCount() {
        let round = EmotionMatchEngine.makeRound(pairCount: 4)

        #expect(round.scenarios.count == 4)
        #expect(round.emotions.count == 4)
        #expect(Set(round.emotions.map(\.emotion)) == Set(round.scenarios.map(\.emotion)))
        #expect(round.emotions.allSatisfy { $0.id.hasPrefix("emotion-") })
    }

    @Test("生成对局时表情卡 id 指向本局场景")
    func makeRoundLinksEmotionCardsToScenarios() {
        let round = EmotionMatchEngine.makeRound(pairCount: 5)

        let scenarioIDs = Set(round.scenarios.map(\.id))
        for card in round.emotions {
            let scenarioID = String(card.id.dropFirst("emotion-".count))
            #expect(scenarioIDs.contains(scenarioID))
        }
    }

    @Test("生成对局每轮都有独立标识")
    func makeRoundUsesFreshIdentifier() {
        let first = EmotionMatchEngine.makeRound()
        let second = EmotionMatchEngine.makeRound()

        #expect(first.id != second.id)
    }

    @Test("成绩累计：轮次、配对数、错误数与最佳成绩")
    func statsAccumulateRecords() {
        var stats = EmotionMatchStats()

        stats.append(makeRecord(correctPairs: 3, mistakes: 1))
        stats.append(makeRecord(correctPairs: 5, mistakes: 0))

        #expect(stats.roundsPlayed == 2)
        #expect(stats.totalCorrectPairs == 8)
        #expect(stats.totalMistakes == 1)
        #expect(stats.bestRoundPairs == 5)
        #expect(stats.records.count == 2)
        // 最新的记录排在最前面。
        #expect(stats.records.first?.correctPairs == 5)
    }

    @Test("成绩最多保留 80 条")
    func statsCapRecordsAtEighty() {
        var stats = EmotionMatchStats()

        for _ in 0..<90 {
            stats.append(makeRecord(correctPairs: 1, mistakes: 0))
        }

        #expect(stats.roundsPlayed == 90)
        #expect(stats.records.count == 80)
    }

    @Test("清空成绩会重置全部统计")
    func statsResetClearsEverything() {
        var stats = EmotionMatchStats()
        stats.append(makeRecord(correctPairs: 3, mistakes: 2))

        stats.reset()

        #expect(stats.roundsPlayed == 0)
        #expect(stats.totalCorrectPairs == 0)
        #expect(stats.totalMistakes == 0)
        #expect(stats.bestRoundPairs == 0)
        #expect(stats.records.isEmpty)
    }

    // MARK: - 对局状态机

    @Test("初始状态为准备开始")
    func initialStateIsReady() {
        withCleanStats {
            let viewModel = EmotionMatchViewModel()

            #expect(viewModel.status == .ready)
            #expect(viewModel.isRunning == false)
            #expect(viewModel.progressText == "准备开始")
            #expect(viewModel.totalPairs > 0)
            #expect(viewModel.matchedCount == 0)
            #expect(viewModel.mistakes == 0)
        }
    }

    @Test("开始新局会重置进度并进入进行中")
    func newRoundResetsProgress() {
        withCleanStats {
            let viewModel = EmotionMatchViewModel()

            viewModel.newRound()

            #expect(viewModel.status == .playing)
            #expect(viewModel.isRunning == true)
            #expect(viewModel.mistakes == 0)
            #expect(viewModel.elapsed == 0)
            #expect(viewModel.matchedCount == 0)
            #expect(viewModel.progressText == "0 / \(viewModel.totalPairs)")
        }
    }

    @Test("配对正确时记录命中并清空当前选择")
    func correctPairingIsAccepted() {
        withCleanStats {
            let viewModel = EmotionMatchViewModel()
            viewModel.newRound()

            let scenario = viewModel.round.scenarios[0]
            let emotion = viewModel.round.emotions.first { $0.emotion == scenario.emotion }!

            viewModel.selectEmotion(emotion)
            viewModel.selectScenario(scenario)

            #expect(viewModel.isMatched(scenario.id))
            #expect(viewModel.matchedCount == 1)
            #expect(viewModel.mistakes == 0)
            #expect(viewModel.message == "配对正确：\(scenario.title) 是\(scenario.emotion.title)")
        }
    }

    @Test("配对错误时计一次错误并清空场景选择")
    func wrongPairingCountsMistake() {
        withCleanStats {
            let viewModel = EmotionMatchViewModel()
            viewModel.newRound()

            let scenario = viewModel.round.scenarios[0]
            let wrongEmotion = viewModel.round.emotions.first { $0.emotion != scenario.emotion }!

            viewModel.selectEmotion(wrongEmotion)
            viewModel.selectScenario(scenario)

            #expect(viewModel.mistakes == 1)
            #expect(viewModel.matchedCount == 0)
            #expect(viewModel.message == "再想一想，\(scenario.title) 可能是什么心情？")
        }
    }

    @Test("已配对的场景不能再次选择")
    func matchedScenarioCannotBeSelectedAgain() {
        withCleanStats {
            let viewModel = EmotionMatchViewModel()
            viewModel.newRound()

            let scenario = viewModel.round.scenarios[0]
            let emotion = viewModel.round.emotions.first { $0.emotion == scenario.emotion }!
            viewModel.selectEmotion(emotion)
            viewModel.selectScenario(scenario)
            #expect(viewModel.matchedCount == 1)

            let otherScenario = viewModel.round.scenarios[1]
            let otherEmotion = viewModel.round.emotions.first { $0.emotion == otherScenario.emotion }!
            viewModel.selectEmotion(otherEmotion)
            viewModel.selectScenario(scenario)

            #expect(viewModel.matchedCount == 1)
            #expect(viewModel.mistakes == 0)
        }
    }

    @Test("全部配对完成后进入已完成并写入成绩")
    func completingAllPairsFinishesRound() {
        withCleanStats {
            let viewModel = EmotionMatchViewModel()
            viewModel.newRound()

            for scenario in viewModel.round.scenarios {
                let emotion = viewModel.round.emotions.first { $0.emotion == scenario.emotion }!
                viewModel.selectEmotion(emotion)
                viewModel.selectScenario(scenario)
            }

            #expect(viewModel.status == .completed)
            #expect(viewModel.isRunning == false)
            #expect(viewModel.progressText == "全部配对")
            #expect(viewModel.message == "全部配对完成")
            #expect(viewModel.stats.roundsPlayed == 1)
            #expect(viewModel.stats.totalCorrectPairs == viewModel.totalPairs)
        }
    }

    @Test("完成后不再接受新的选择")
    func completedRoundRejectsFurtherSelection() {
        withCleanStats {
            let viewModel = EmotionMatchViewModel()
            viewModel.newRound()
            for scenario in viewModel.round.scenarios {
                let emotion = viewModel.round.emotions.first { $0.emotion == scenario.emotion }!
                viewModel.selectEmotion(emotion)
                viewModel.selectScenario(scenario)
            }
            let mistakesBefore = viewModel.mistakes

            let scenario = viewModel.round.scenarios[0]
            let emotion = viewModel.round.emotions.first { $0.emotion == scenario.emotion }!
            viewModel.selectEmotion(emotion)
            viewModel.selectScenario(scenario)

            #expect(viewModel.mistakes == mistakesBefore)
            #expect(viewModel.message == "全部配对完成")
        }
    }

    @Test("清空成绩会提示并复位统计")
    func resetStatsClearsStoredScores() {
        withCleanStats {
            let viewModel = EmotionMatchViewModel()
            viewModel.newRound()
            for scenario in viewModel.round.scenarios {
                let emotion = viewModel.round.emotions.first { $0.emotion == scenario.emotion }!
                viewModel.selectEmotion(emotion)
                viewModel.selectScenario(scenario)
            }
            #expect(viewModel.stats.roundsPlayed == 1)

            viewModel.resetStats()

            #expect(viewModel.stats.roundsPlayed == 0)
            #expect(viewModel.stats.records.isEmpty)
            #expect(viewModel.message == "成绩已清空")
        }
    }

    @Test("成绩会跨实例持久化")
    func statsPersistAcrossInstances() {
        withCleanStats {
            let first = EmotionMatchViewModel()
            first.newRound()
            for scenario in first.round.scenarios {
                let emotion = first.round.emotions.first { $0.emotion == scenario.emotion }!
                first.selectEmotion(emotion)
                first.selectScenario(scenario)
            }

            let second = EmotionMatchViewModel()

            #expect(second.stats.roundsPlayed == 1)
            #expect(second.stats.totalCorrectPairs == first.totalPairs)
        }
    }

    @Test("存档损坏时回退为空成绩")
    func corruptedStatsFallBackToEmpty() {
        let key = "EmotionMatch.stats.v1"
        UserDefaults.standard.removeObject(forKey: key)
        UserDefaults.standard.set(Data("not-json".utf8), forKey: key)
        defer { UserDefaults.standard.removeObject(forKey: key) }

        let viewModel = EmotionMatchViewModel()

        #expect(viewModel.stats.roundsPlayed == 0)
        #expect(viewModel.stats.records.isEmpty)
    }

    @Test("计时器在对局进行时累计用时")
    func timerAdvancesElapsedWhilePlaying() async {
        let key = "EmotionMatch.stats.v1"
        UserDefaults.standard.removeObject(forKey: key)
        defer { UserDefaults.standard.removeObject(forKey: key) }

        let viewModel = EmotionMatchViewModel()
        viewModel.newRound()

        try? await Task.sleep(for: .milliseconds(1300))

        #expect(viewModel.elapsed >= 1)
    }

    // MARK: - 插件生命周期

    @Test("插件元信息稳定")
    func pluginMetadataIsStable() {
        let plugin = EmotionMatchPlugin()

        #expect(plugin.id == "com.coffic.appfactory.plugin.emotionmatch")
        #expect(plugin.order == 880)
        #expect(plugin.name == "情绪配对")
        #expect(plugin.metadata.name == "情绪配对")
        // 与 EmotionMatchPlugin 中已提交的描述保持一致（此前断言与源码脱节，
        // 在未改动插件源码时单测就已失败）。
        #expect(plugin.metadata.description == "把心情和场景连起来：先说表情名字，再说说场景为什么是这种心情。")
        #expect(plugin.metadata.category == .general)
        #expect(plugin.metadata.stage == .preview)
        #expect(plugin.metadata.policy == .disabledByDefault)
    }

    @Test("启动后把配对视图注入宿主内容区")
    func bootInjectsContentView() throws {
        let kernel = KernelCoreContainer()
        let content = RecordingContentViewProvider()
        try kernel.registerProvider((any ContentViewProviding).self, content)

        try kernel.start(plugins: [EmotionMatchPlugin(policy: .alwaysOn)])

        #expect(content.lastWrittenView != nil)
    }

    @Test("关闭时清空宿主内容视图")
    func shutdownClearsContentView() throws {
        let kernel = KernelCoreContainer()
        let content = RecordingContentViewProvider()
        try kernel.registerProvider((any ContentViewProviding).self, content)

        try kernel.start(plugins: [EmotionMatchPlugin(policy: .alwaysOn)])
        try kernel.stop()

        #expect(content.lastWrittenView == nil)
    }

    // MARK: - 辅助

    private func makeRecord(correctPairs: Int, mistakes: Int) -> EmotionMatchRecord {
        EmotionMatchRecord(
            id: UUID(),
            correctPairs: correctPairs,
            mistakes: mistakes,
            duration: 0,
            date: Date()
        )
    }

    /// 清掉成绩存档，避免测试之间互相污染。
    private func withCleanStats(_ body: () -> Void) {
        let key = "EmotionMatch.stats.v1"
        UserDefaults.standard.removeObject(forKey: key)
        body()
        UserDefaults.standard.removeObject(forKey: key)
    }
}

/// 记录每一次主内容区写入的替身。
@MainActor
private final class RecordingContentViewProvider: ContentViewProviding {
    private(set) var writtenViews: [AnyView?] = []

    var lastWrittenView: AnyView? {
        writtenViews.last ?? nil
    }

    func setContentView(_ view: AnyView?) {
        writtenViews.append(view)
    }

    func makeContentView() -> AnyView {
        AnyView(EmptyView())
    }
}
