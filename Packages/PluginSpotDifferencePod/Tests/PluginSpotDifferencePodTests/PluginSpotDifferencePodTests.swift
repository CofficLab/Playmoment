import Foundation
import KernelCore
import ProviderContentView
import SwiftUI
import Testing

@testable import PluginSpotDifferencePod

/// 找不同插件：数据模型、关卡引擎、对局状态机与插件生命周期
@Suite("PluginSpotDifferencePod / 找不同插件", .serialized)
@MainActor
struct PluginSpotDifferencePodTests {
    private let statsKey = "SpotDifferencePod.stats.v1"

    // MARK: - 数据模型

    @Test("三种难度各有标题且 id 与 rawValue 一致")
    func difficultyTitlesAndIdentifiers() {
        #expect(SpotDifficulty.allCases.count == 3)
        #expect(SpotDifficulty.easy.title == "轻松")
        #expect(SpotDifficulty.normal.title == "标准")
        #expect(SpotDifficulty.hard.title == "挑战")

        for difficulty in SpotDifficulty.allCases {
            #expect(difficulty.id == difficulty.rawValue)
        }
    }

    @Test("五种差异类型各有标题")
    func differenceKindTitles() {
        #expect(DifferenceKind.missing.title == "缺失")
        #expect(DifferenceKind.color.title == "颜色")
        #expect(DifferenceKind.size.title == "大小")
        #expect(DifferenceKind.position.title == "位置")
        #expect(DifferenceKind.shape.title == "形状")
    }

    @Test("成绩统计累计并把最新记录置顶")
    func statsAccumulateAndPrependRecords() {
        var stats = SpotStats()

        stats.append(makeRecord(levelID: "garden", duration: 30, mistakes: 1, hints: 0))
        stats.append(makeRecord(levelID: "kitchen", duration: 10, mistakes: 0, hints: 2))

        #expect(stats.completedRounds == 2)
        #expect(stats.totalDuration == 40)
        #expect(stats.totalMistakes == 1)
        #expect(stats.totalHints == 2)
        #expect(stats.bestDuration == 10)
        #expect(stats.averageDuration == 20)
        #expect(stats.records.count == 2)
        #expect(stats.records.first?.levelID == "kitchen")
    }

    @Test("没有完成回合时平均用时为零")
    func statsAverageIsZeroWithoutRounds() {
        let stats = SpotStats()

        #expect(stats.completedRounds == 0)
        #expect(stats.totalDuration == 0)
        #expect(stats.bestDuration == nil)
        #expect(stats.averageDuration == 0)
        #expect(stats.records.isEmpty)
    }

    @Test("最佳用时只保留更短的一次")
    func statsBestDurationKeepsShorterRound() {
        var stats = SpotStats()

        stats.append(makeRecord(levelID: "garden", duration: 42, mistakes: 0, hints: 0))
        stats.append(makeRecord(levelID: "garden", duration: 90, mistakes: 0, hints: 0))

        #expect(stats.bestDuration == 42)
        #expect(stats.totalDuration == 132)
        #expect(stats.averageDuration == 66)
    }

    @Test("成绩记录最多保留 80 条")
    func statsRecordsAreCappedAt80() {
        var stats = SpotStats()

        for index in 0..<85 {
            stats.append(makeRecord(levelID: "garden", duration: TimeInterval(index), mistakes: 0, hints: 0))
        }

        #expect(stats.completedRounds == 85)
        #expect(stats.records.count == 80)
        // 最新一条排在最前。
        #expect(stats.records.first?.duration == 84)
    }

    @Test("清空成绩会复位全部字段")
    func statsReset() {
        var stats = SpotStats()
        stats.append(makeRecord(levelID: "garden", duration: 12, mistakes: 3, hints: 1))

        stats.reset()

        #expect(stats.completedRounds == 0)
        #expect(stats.totalDuration == 0)
        #expect(stats.bestDuration == nil)
        #expect(stats.totalMistakes == 0)
        #expect(stats.totalHints == 0)
        #expect(stats.records.isEmpty)
    }

    @Test("关卡与成绩记录可以编码解码往返")
    func modelsRoundTripThroughCodable() throws {
        let level = SpotDifferenceEngine.levels[0]
        let encodedLevel = try JSONEncoder().encode(level)
        let decodedLevel = try JSONDecoder().decode(SpotLevel.self, from: encodedLevel)
        #expect(decodedLevel == level)

        let record = makeRecord(levelID: "garden", duration: 12.5, mistakes: 2, hints: 1)
        let encodedRecord = try JSONEncoder().encode(record)
        let decodedRecord = try JSONDecoder().decode(SpotRoundRecord.self, from: encodedRecord)
        #expect(decodedRecord.id == record.id)
        #expect(decodedRecord.levelID == "garden")
        #expect(decodedRecord.levelTitle == record.levelTitle)
        #expect(decodedRecord.difficulty == record.difficulty)
        #expect(decodedRecord.duration == 12.5)
        #expect(decodedRecord.mistakes == 2)
        #expect(decodedRecord.hintsUsed == 1)
        let decodedDate = decodedRecord.date.timeIntervalSince(record.date)
        #expect(abs(decodedDate) < 0.001)
    }

    // MARK: - 关卡引擎

    @Test("关卡表提供 4 个难度分布明确的关卡")
    func engineLevelsAreWellFormed() {
        let levels = SpotDifferenceEngine.levels
        #expect(levels.count == 4)

        var ids = Set<String>()
        for level in levels {
            ids.insert(level.id)
            #expect(!level.title.isEmpty)
            #expect(!level.theme.isEmpty)
            #expect(!level.leftElements.isEmpty)
            #expect(!level.rightElements.isEmpty)
            #expect(!level.differences.isEmpty)
        }
        #expect(ids.count == 4)

        #expect(levels.filter { $0.difficulty == .easy }.count == 1)
        #expect(levels.filter { $0.difficulty == .normal }.count == 2)
        #expect(levels.filter { $0.difficulty == .hard }.count == 1)
    }

    @Test("按难度抽取关卡时只会抽到同难度的关卡")
    func nextLevelRespectsDifficulty() {
        let easy = SpotDifferenceEngine.nextLevel(difficulty: .easy, excluding: [])
        #expect(easy.difficulty == .easy)
        #expect(easy.id == "garden")

        let hard = SpotDifferenceEngine.nextLevel(difficulty: .hard, excluding: [])
        #expect(hard.difficulty == .hard)
        #expect(hard.id == "street")

        let normal = SpotDifferenceEngine.nextLevel(difficulty: .normal, excluding: [])
        #expect(normal.difficulty == .normal)
    }

    @Test("排除最近玩过的关卡后不会再抽中它")
    func nextLevelExcludesRecentLevels() {
        let next = SpotDifferenceEngine.nextLevel(difficulty: .normal, excluding: ["playroom"])
        #expect(next.id == "kitchen")

        // 同难度的关卡被全部排除时回退到同难度池。
        let fallback = SpotDifferenceEngine.nextLevel(difficulty: .normal, excluding: ["playroom", "kitchen"])
        #expect(fallback.difficulty == .normal)
    }

    @Test("候选被全部排除时回退到同难度关卡")
    func nextLevelFallsBackWhenEverythingExcluded() {
        let level = SpotDifferenceEngine.nextLevel(difficulty: .easy, excluding: ["garden"])
        #expect(level.id == "garden")
    }

    @Test("差异数据自洽：缺失类都在左图且坐标落在画布内")
    func differenceDataIsConsistent() {
        for level in SpotDifferenceEngine.levels {
            var ids = Set<String>()
            for difference in level.differences {
                ids.insert(difference.id)
                #expect(!difference.title.isEmpty)
                #expect((0...1).contains(difference.x))
                #expect((0...1).contains(difference.y))
                #expect(difference.radius > 0)
                if difference.kind == .missing {
                    // 实现里缺失类差异只在自身一侧才算命中，数据都挂在左图。
                    #expect(difference.side == .left)
                }
            }
            #expect(ids.count == level.differences.count)
        }
    }

    @Test("左右两图的元素数量按关卡固定")
    func sceneElementCountsAreStable() {
        let garden = level(id: "garden")
        let playroom = level(id: "playroom")
        let kitchen = level(id: "kitchen")
        let street = level(id: "street")

        #expect(garden.leftElements.count == 6)
        #expect(garden.rightElements.count == 6)
        // 星星在右图被拿掉。
        #expect(playroom.leftElements.count == 6)
        #expect(playroom.rightElements.count == 5)
        // 红色小果在右图被拿掉。
        #expect(kitchen.leftElements.count == 6)
        #expect(kitchen.rightElements.count == 5)
        #expect(street.leftElements.count == 7)
        #expect(street.rightElements.count == 7)
    }

    // MARK: - 对局状态机

    @Test("初始状态为暂停且没有找到任何差异")
    func initialStateIsPaused() {
        withCleanStats {
            let viewModel = SpotDifferenceViewModel()

            #expect(viewModel.status == .paused)
            #expect(viewModel.isRunning == false)
            #expect(viewModel.foundCount == 0)
            #expect(viewModel.mistakes == 0)
            #expect(viewModel.hintsUsed == 0)
            #expect(viewModel.elapsed == 0)
            #expect(viewModel.highlightedDifferenceID == nil)
            #expect(viewModel.currentLevel.id == "garden")
            #expect(viewModel.totalDifferences == viewModel.currentLevel.differences.count)
            #expect(viewModel.message == "找到两幅图中不一样的地方")
            #expect(viewModel.progressText == "已暂停")
        }
    }

    @Test("开始新关卡会清零计数并进入游戏中")
    func startLevelResetsCounters() {
        withCleanStats {
            let viewModel = SpotDifferenceViewModel()

            viewModel.startLevel()

            #expect(viewModel.status == .playing)
            #expect(viewModel.isRunning == true)
            #expect(viewModel.foundCount == 0)
            #expect(viewModel.mistakes == 0)
            #expect(viewModel.hintsUsed == 0)
            #expect(viewModel.elapsed == 0)
            #expect(viewModel.highlightedDifferenceID == nil)
            #expect(viewModel.message == "观察左右两幅图，点击不同之处")
            #expect(viewModel.progressText == "0 / \(viewModel.totalDifferences)")
            viewModel.pause()
        }
    }

    @Test("点中差异会记录命中并给出提示文案")
    func tapOnDifferenceRecordsHit() {
        withCleanStats {
            let viewModel = SpotDifferenceViewModel()
            viewModel.startLevel()
            let difference = viewModel.currentLevel.differences[0]

            viewModel.handleTap(side: difference.side, x: difference.x, y: difference.y)

            #expect(viewModel.foundCount == 1)
            #expect(viewModel.isFound(difference.id))
            #expect(viewModel.highlightedDifferenceID == difference.id)
            #expect(viewModel.mistakes == 0)
            #expect(viewModel.message == "找到了：\(difference.title)")
            #expect(viewModel.progressText == "1 / \(viewModel.totalDifferences)")
            viewModel.pause()
        }
    }

    @Test("非缺失类差异左右两侧都能命中")
    func nonMissingDifferenceCanBeHitFromEitherSide() {
        withCleanStats {
            let viewModel = SpotDifferenceViewModel()
            viewModel.startLevel()
            let difference = viewModel.currentLevel.differences[0]
            #expect(difference.kind != .missing)

            viewModel.handleTap(side: .left, x: difference.x, y: difference.y)

            #expect(viewModel.foundCount == 1)
            #expect(viewModel.isFound(difference.id))
            #expect(viewModel.mistakes == 0)
            viewModel.pause()
        }
    }

    @Test("点空白处记为误点")
    func tapOnEmptyAreaCountsMistake() {
        withCleanStats {
            let viewModel = SpotDifferenceViewModel()
            viewModel.startLevel()
            let empty = emptySpot(in: viewModel.currentLevel)

            viewModel.handleTap(side: .right, x: empty.x, y: empty.y)

            #expect(viewModel.foundCount == 0)
            #expect(viewModel.mistakes == 1)
            #expect(viewModel.message == "这里看起来一样，再仔细观察")
            viewModel.pause()
        }
    }

    @Test("未开始时点击只提示不计入误点")
    func tapBeforePlayingIsRejected() {
        withCleanStats {
            let viewModel = SpotDifferenceViewModel()
            let difference = viewModel.currentLevel.differences[0]

            viewModel.handleTap(side: difference.side, x: difference.x, y: difference.y)

            #expect(viewModel.foundCount == 0)
            #expect(viewModel.mistakes == 0)
            #expect(viewModel.message == "先开始关卡")
        }
    }

    @Test("缺失类差异只能在缺失所在的左图上命中")
    func missingDifferenceRequiresMatchingSide() throws {
        try withCleanStats {
            let viewModel = SpotDifferenceViewModel()
            viewModel.difficulty = .normal
            let missing = try #require(viewModel.currentLevel.differences.first { $0.kind == .missing })
            #expect(missing.side == .left)

            // 点在右图：缺失类差异不算命中，只记一次误点。
            viewModel.handleTap(side: .right, x: missing.x, y: missing.y)
            #expect(viewModel.foundCount == 0)
            #expect(viewModel.mistakes == 1)
            #expect(viewModel.isFound(missing.id) == false)

            // 点在左图：命中。
            viewModel.handleTap(side: .left, x: missing.x, y: missing.y)
            #expect(viewModel.foundCount == 1)
            #expect(viewModel.isFound(missing.id))
            viewModel.pause()
        }
    }

    @Test("提示会高亮下一个未找到的差异并累加次数")
    func useHintHighlightsNextDifference() {
        withCleanStats {
            let viewModel = SpotDifferenceViewModel()
            viewModel.startLevel()
            let next = viewModel.currentLevel.differences[0]

            viewModel.useHint()

            #expect(viewModel.hintsUsed == 1)
            #expect(viewModel.highlightedDifferenceID == next.id)
            #expect(viewModel.message == "提示：看看\(next.kind.title)相关的地方")
            #expect(viewModel.foundCount == 0)
            viewModel.pause()
        }
    }

    @Test("非游戏中使用提示不生效")
    func useHintIsIgnoredWhenNotPlaying() {
        withCleanStats {
            let viewModel = SpotDifferenceViewModel()

            viewModel.useHint()

            #expect(viewModel.hintsUsed == 0)
            #expect(viewModel.highlightedDifferenceID == nil)
            #expect(viewModel.message == "找到两幅图中不一样的地方")
        }
    }

    @Test("找齐所有差异后关卡完成并写入成绩")
    func completingAllDifferencesFinishesRound() {
        withCleanStats {
            let viewModel = SpotDifferenceViewModel()
            viewModel.startLevel()
            let current = viewModel.currentLevel

            for difference in current.differences {
                viewModel.handleTap(side: difference.side, x: difference.x, y: difference.y)
            }

            #expect(viewModel.foundCount == current.differences.count)
            #expect(viewModel.status == .completed)
            #expect(viewModel.isRunning == false)
            #expect(viewModel.message == "全部找到了")
            #expect(viewModel.progressText == "完成")
            #expect(viewModel.stats.completedRounds == 1)
            #expect(viewModel.stats.records.count == 1)

            let record = viewModel.stats.records.first
            #expect(record?.levelID == current.id)
            #expect(record?.levelTitle == current.title)
            #expect(record?.difficulty == current.difficulty)
            #expect(record?.mistakes == 0)
            #expect(record?.hintsUsed == 0)
            // 单元测试里计时器不会推进，所以本局用时为 0。
            let duration = record?.duration ?? -1
            #expect(duration == 0)
        }
    }

    @Test("暂停与继续可以来回切换")
    func pauseAndResumeToggleStatus() {
        withCleanStats {
            let viewModel = SpotDifferenceViewModel()
            viewModel.startLevel()

            viewModel.pauseOrResume()
            #expect(viewModel.status == .paused)
            #expect(viewModel.message == "已暂停")

            viewModel.pauseOrResume()
            #expect(viewModel.status == .playing)
            #expect(viewModel.message == "继续找不同")

            // 已经在游戏中时 resume 直接返回，不会改动提示文案。
            viewModel.resume()
            #expect(viewModel.status == .playing)
            #expect(viewModel.message == "继续找不同")
            viewModel.pause()
        }
    }

    @Test("完成后再触发开始会开一局新关卡")
    func pauseOrResumeAfterCompletionStartsNewRound() {
        withCleanStats {
            let viewModel = SpotDifferenceViewModel()
            viewModel.startLevel()
            for difference in viewModel.currentLevel.differences {
                viewModel.handleTap(side: difference.side, x: difference.x, y: difference.y)
            }
            #expect(viewModel.status == .completed)

            viewModel.pauseOrResume()

            #expect(viewModel.status == .playing)
            #expect(viewModel.foundCount == 0)
            #expect(viewModel.message == "观察左右两幅图，点击不同之处")
            viewModel.pause()
        }
    }

    @Test("切换难度会重开一局并清空进度")
    func changingDifficultyRestartsLevel() {
        withCleanStats {
            let viewModel = SpotDifferenceViewModel()
            viewModel.startLevel()
            let first = viewModel.currentLevel.differences[0]
            viewModel.handleTap(side: first.side, x: first.x, y: first.y)
            #expect(viewModel.foundCount == 1)

            viewModel.difficulty = .hard

            #expect(viewModel.currentLevel.difficulty == .hard)
            #expect(viewModel.currentLevel.id == "street")
            #expect(viewModel.foundCount == 0)
            #expect(viewModel.mistakes == 0)
            #expect(viewModel.hintsUsed == 0)
            #expect(viewModel.status == .playing)
            viewModel.pause()
        }
    }

    @Test("按 id 查询差异可以拿到未命中项")
    func differenceLookupWorks() {
        withCleanStats {
            let viewModel = SpotDifferenceViewModel()
            viewModel.startLevel()
            let difference = viewModel.currentLevel.differences[0]

            let looked = viewModel.difference(for: difference.id)
            #expect(looked?.id == difference.id)
            #expect(looked?.kind == difference.kind)
            #expect(looked?.side == difference.side)
            #expect(viewModel.difference(for: "not-exist") == nil)
            viewModel.pause()
        }
    }

    @Test("成绩会跨实例持久化")
    func statsPersistAcrossInstances() {
        withCleanStats {
            let first = SpotDifferenceViewModel()
            first.startLevel()
            for difference in first.currentLevel.differences {
                first.handleTap(side: difference.side, x: difference.x, y: difference.y)
            }
            #expect(first.stats.completedRounds == 1)

            let second = SpotDifferenceViewModel()

            #expect(second.stats.completedRounds == 1)
            #expect(second.stats.records.count == 1)
        }
    }

    @Test("清空成绩会复位统计并提示")
    func resetStatsClearsRecords() {
        withCleanStats {
            let viewModel = SpotDifferenceViewModel()
            viewModel.startLevel()
            for difference in viewModel.currentLevel.differences {
                viewModel.handleTap(side: difference.side, x: difference.x, y: difference.y)
            }
            #expect(viewModel.stats.completedRounds == 1)

            viewModel.resetStats()

            #expect(viewModel.stats.completedRounds == 0)
            #expect(viewModel.stats.records.isEmpty)
            #expect(viewModel.message == "成绩已清空")
        }
    }

    @Test("成绩存档损坏时回退为空成绩")
    func corruptedStatsFallBackToEmpty() {
        UserDefaults.standard.removeObject(forKey: statsKey)
        UserDefaults.standard.set(Data("not-json".utf8), forKey: statsKey)

        let viewModel = SpotDifferenceViewModel()

        #expect(viewModel.stats.completedRounds == 0)
        #expect(viewModel.stats.records.isEmpty)
        #expect(viewModel.stats.bestDuration == nil)
        UserDefaults.standard.removeObject(forKey: statsKey)
    }

    @Test("游戏中计时器会推进用时")
    func timerAdvancesElapsedWhilePlaying() async {
        await withCleanStatsAsync {
            let viewModel = SpotDifferenceViewModel()
            viewModel.startLevel()

            try? await Task.sleep(for: .milliseconds(700))

            let elapsed = viewModel.elapsed
            #expect(elapsed > 0)

            // 暂停后再继续，恢复出来的计时器同样会推进用时。
            viewModel.pause()
            let pausedElapsed = viewModel.elapsed
            viewModel.resume()
            try? await Task.sleep(for: .milliseconds(700))
            let resumedElapsed = viewModel.elapsed
            #expect(resumedElapsed > pausedElapsed)
            viewModel.pause()
        }
    }

    // MARK: - 插件生命周期

    @Test("插件元信息稳定")
    func pluginMetadataIsStable() {
        let plugin = SpotDifferencePodPlugin()

        #expect(plugin.id == "com.coffic.appfactory.plugin.spotdifferencepod")
        #expect(plugin.order == 880)
        #expect(plugin.name == "找不同")
        #expect(plugin.metadata.id == "com.coffic.appfactory.plugin.spotdifferencepod")
        #expect(plugin.metadata.name == "找不同")
        #expect(plugin.metadata.category == .general)
        #expect(plugin.metadata.stage == .preview)
        #expect(plugin.metadata.policy == .disabledByDefault)
    }

    @Test("启动后把找不同视图注入宿主内容区")
    func bootInjectsContentView() throws {
        let kernel = KernelCoreContainer()
        let content = RecordingContentViewProvider()
        try kernel.registerProvider((any ContentViewProviding).self, content)

        try kernel.start(plugins: [SpotDifferencePodPlugin(policy: .alwaysOn)])

        #expect(content.lastWrittenView != nil)
    }

    @Test("关闭时清空宿主内容视图")
    func shutdownClearsContentView() throws {
        let kernel = KernelCoreContainer()
        let content = RecordingContentViewProvider()
        try kernel.registerProvider((any ContentViewProviding).self, content)

        try kernel.start(plugins: [SpotDifferencePodPlugin(policy: .alwaysOn)])
        try kernel.stop()

        #expect(content.lastWrittenView == nil)
    }

    @Test("默认策略下插件不会注入内容视图")
    func disabledByDefaultPluginDoesNotBoot() throws {
        let kernel = KernelCoreContainer()
        let content = RecordingContentViewProvider()
        try kernel.registerProvider((any ContentViewProviding).self, content)

        try kernel.start(plugins: [SpotDifferencePodPlugin()])

        #expect(content.lastWrittenView == nil)
        #expect(kernel.isPluginRegistered(id: SpotDifferencePodPlugin.pluginID))
    }

    // MARK: - 辅助

    private func makeRecord(
        levelID: String,
        duration: TimeInterval,
        mistakes: Int,
        hints: Int
    ) -> SpotRoundRecord {
        SpotRoundRecord(
            id: UUID(),
            levelID: levelID,
            levelTitle: "花园下午",
            difficulty: .easy,
            duration: duration,
            mistakes: mistakes,
            hintsUsed: hints,
            date: Date()
        )
    }

    /// 取指定 id 的关卡。
    private func level(id: String) -> SpotLevel {
        let levels = SpotDifferenceEngine.levels
        return levels.first { $0.id == id } ?? levels[0]
    }

    /// 找一个离所有差异都足够远的空白坐标。
    private func emptySpot(in level: SpotLevel) -> (x: Double, y: Double) {
        let candidates = [(0.02, 0.02), (0.98, 0.98), (0.5, 0.02), (0.02, 0.5)]
        for candidate in candidates {
            let clear = level.differences.allSatisfy { difference in
                let dx = candidate.0 - difference.x
                let dy = candidate.1 - difference.y
                return sqrt(dx * dx + dy * dy) > difference.radius
            }
            if clear {
                return (candidate.0, candidate.1)
            }
        }
        return (0.02, 0.02)
    }

    /// 清掉成绩存档，避免测试之间互相污染。
    private func withCleanStats(_ body: () throws -> Void) rethrows {
        UserDefaults.standard.removeObject(forKey: statsKey)
        try body()
        UserDefaults.standard.removeObject(forKey: statsKey)
    }

    /// 清掉成绩存档的异步版本。
    private func withCleanStatsAsync(_ body: () async throws -> Void) async rethrows {
        UserDefaults.standard.removeObject(forKey: statsKey)
        try await body()
        UserDefaults.standard.removeObject(forKey: statsKey)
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
