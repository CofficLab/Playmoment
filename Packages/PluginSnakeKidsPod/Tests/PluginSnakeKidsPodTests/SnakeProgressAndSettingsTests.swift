import Foundation
import Testing

@testable import PluginSnakeKidsPod

/// 统计记录：只增不减与上限裁剪
@Suite("SnakeStats / 对局统计")
struct SnakeStatsTests {
    private func record(
        score: Int,
        length: Int,
        snacks: Int,
        difficulty: SnakeDifficulty = .steady,
        date: Date = Date()
    ) -> SnakeRoundRecord {
        SnakeRoundRecord(
            id: UUID(),
            score: score,
            length: length,
            snacks: snacks,
            difficulty: difficulty,
            duration: 30,
            date: date
        )
    }

    @Test("初始统计全为零且无记录")
    func initialStatsAreEmpty() {
        let stats = SnakeStats()

        #expect(stats.gamesPlayed == 0)
        #expect(stats.bestScore == 0)
        #expect(stats.bestLength == 0)
        #expect(stats.totalSnacks == 0)
        #expect(stats.records.isEmpty)
    }

    @Test("追加记录后计数与最佳值更新")
    func appendUpdatesCountersAndBests() {
        var stats = SnakeStats()
        stats.append(record(score: 100, length: 5, snacks: 3))

        #expect(stats.gamesPlayed == 1)
        #expect(stats.bestScore == 100)
        #expect(stats.bestLength == 5)
        #expect(stats.totalSnacks == 3)
        #expect(stats.records.count == 1)
    }

    @Test("最佳值只升不降")
    func bestValuesNeverDecrease() {
        var stats = SnakeStats()
        stats.append(record(score: 300, length: 10, snacks: 5))
        stats.append(record(score: 100, length: 4, snacks: 1))

        #expect(stats.bestScore == 300)
        #expect(stats.bestLength == 10)
        // 累计值仍然累加
        #expect(stats.gamesPlayed == 2)
        #expect(stats.totalSnacks == 6)
    }

    @Test("最新记录排在最前")
    func newestRecordComesFirst() {
        var stats = SnakeStats()
        let older = record(score: 100, length: 5, snacks: 1, date: Date(timeIntervalSince1970: 1_000))
        let newer = record(score: 200, length: 8, snacks: 2, date: Date(timeIntervalSince1970: 2_000))
        stats.append(older)
        stats.append(newer)

        #expect(stats.records.first?.id == newer.id)
        #expect(stats.records.last?.id == older.id)
    }

    @Test("记录上限为 80 条，超出后丢弃最旧的")
    func recordsAreCappedAtEighty() {
        var stats = SnakeStats()
        for index in 0..<100 {
            stats.append(record(score: index, length: index, snacks: 1))
        }

        #expect(stats.records.count == 80)
        // 保留的是最近 80 局，最新的是第 99 局
        #expect(stats.records.first?.score == 99)
        #expect(stats.records.last?.score == 20)
        // 但累计计数仍反映全部 100 局
        #expect(stats.gamesPlayed == 100)
        #expect(stats.bestScore == 99)
    }

    @Test("恰好 80 条时不裁剪")
    func exactlyEightyRecordsAreKept() {
        var stats = SnakeStats()
        for index in 0..<80 {
            stats.append(record(score: index, length: 1, snacks: 1))
        }

        #expect(stats.records.count == 80)
        #expect(stats.records.first?.score == 79)
        #expect(stats.records.last?.score == 0)
    }

    @Test("重置后回到初始状态")
    func resetRestoresDefaults() {
        var stats = SnakeStats()
        stats.append(record(score: 500, length: 20, snacks: 10))
        stats.reset()

        #expect(stats.gamesPlayed == 0)
        #expect(stats.bestScore == 0)
        #expect(stats.bestLength == 0)
        #expect(stats.totalSnacks == 0)
        #expect(stats.records.isEmpty)
    }

    @Test("统计往返编解码保持一致")
    func codableRoundTrip() throws {
        var stats = SnakeStats()
        stats.append(record(score: 250, length: 9, snacks: 4, difficulty: .brave))

        let data = try JSONEncoder().encode(stats)
        let decoded = try JSONDecoder().decode(SnakeStats.self, from: data)

        #expect(decoded.gamesPlayed == 1)
        #expect(decoded.bestScore == 250)
        #expect(decoded.bestLength == 9)
        #expect(decoded.totalSnacks == 4)
        #expect(decoded.records.count == 1)
        #expect(decoded.records.first?.difficulty == .brave)
    }

    @Test("字段齐全的存档可解码，空 JSON 会失败")
    func emptyArchiveFailsToDecode() throws {
        // SnakeStats 使用合成 Codable（无自定义 init(from:)），
        // 属性默认值不参与解码，因此缺字段直接报错——与 Progress/Settings 不同。
        #expect(throws: (any Error).self) {
            try JSONDecoder().decode(SnakeStats.self, from: Data("{}".utf8))
        }

        let zero = SnakeStats()
        let data = try JSONEncoder().encode(zero)
        #expect(try JSONDecoder().decode(SnakeStats.self, from: data) == zero)
    }
}

/// 学习进度：关卡完成、贴纸收集与区域解锁
@Suite("SnakeProgress / 学习进度")
struct SnakeProgressTests {
    private func level(id: String = "level-1", stickerID: String = "hulu-star") -> SnakeRouteLevel {
        let sticker = SnakeSticker(
            id: stickerID,
            title: "测试贴纸",
            subtitle: "测试副标题",
            systemImage: "star.fill"
        )
        return SnakeRouteLevel(
            id: id,
            title: "测试关卡",
            area: "果园入口",
            lesson: "测试课程",
            route: [GridPoint(row: 1, col: 1)],
            obstacles: [],
            sticker: sticker
        )
    }

    @Test("初始进度为空且版本为 1")
    func initialProgressIsEmpty() {
        let progress = SnakeProgress()

        #expect(progress.schemaVersion == 1)
        #expect(progress.completedLevelIDs.isEmpty)
        #expect(progress.collectedStickerIDs.isEmpty)
        #expect(progress.unlockedAreaIDs.isEmpty)
        #expect(progress.unlockedRewardIDs.isEmpty)
        #expect(progress.starlightShards == 0)
    }

    @Test("完成关卡同时记录关卡与贴纸")
    func completeLevelCollectsSticker() {
        var progress = SnakeProgress()
        let target = level()
        progress.complete(level: target)

        #expect(progress.completedLevelIDs == [target.id])
        #expect(progress.collectedStickerIDs == [target.sticker.id])
    }

    @Test("重复完成同一关卡不重复计入")
    func completingTwiceIsIdempotent() {
        var progress = SnakeProgress()
        let target = level()
        progress.complete(level: target)
        progress.complete(level: target)

        #expect(progress.completedLevelIDs.count == 1)
        #expect(progress.collectedStickerIDs.count == 1)
    }

    @Test("不同关卡的贴纸分别收集")
    func differentLevelsCollectDifferentStickers() {
        var progress = SnakeProgress()
        progress.complete(level: level(id: "a", stickerID: "sticker-a"))
        progress.complete(level: level(id: "b", stickerID: "sticker-b"))

        #expect(progress.completedLevelIDs == ["a", "b"])
        #expect(progress.collectedStickerIDs == ["sticker-a", "sticker-b"])
    }

    @Test("解锁区域与奖励互不影响")
    func unlockAreaAndRewardAreIndependent() {
        var progress = SnakeProgress()
        progress.unlockArea("果园入口")
        progress.unlockReward("贴纸册")

        #expect(progress.unlockedAreaIDs == ["果园入口"])
        #expect(progress.unlockedRewardIDs == ["贴纸册"])
        #expect(progress.unlockedAreaIDs.contains("贴纸册") == false)
    }

    @Test("重复解锁幂等")
    func unlocksAreIdempotent() {
        var progress = SnakeProgress()
        progress.unlockArea("区域")
        progress.unlockArea("区域")
        progress.unlockReward("奖励")
        progress.unlockReward("奖励")

        #expect(progress.unlockedAreaIDs.count == 1)
        #expect(progress.unlockedRewardIDs.count == 1)
    }

    @Test("星光碎片逐次累加")
    func starlightShardsAccumulate() {
        var progress = SnakeProgress()
        for _ in 0..<5 {
            progress.addStarlightShard()
        }

        #expect(progress.starlightShards == 5)
    }

    @Test("重置后回到初始状态")
    func resetRestoresDefaults() {
        var progress = SnakeProgress()
        progress.complete(level: level())
        progress.unlockArea("区域")
        progress.unlockReward("奖励")
        progress.addStarlightShard()

        progress.reset()

        #expect(progress.completedLevelIDs.isEmpty)
        #expect(progress.collectedStickerIDs.isEmpty)
        #expect(progress.unlockedAreaIDs.isEmpty)
        #expect(progress.unlockedRewardIDs.isEmpty)
        #expect(progress.starlightShards == 0)
    }

    @Test("进度往返编解码保持一致")
    func codableRoundTrip() throws {
        var progress = SnakeProgress()
        progress.complete(level: level())
        progress.unlockArea("果园入口")
        progress.addStarlightShard()
        progress.addStarlightShard()

        let data = try JSONEncoder().encode(progress)
        let decoded = try JSONDecoder().decode(SnakeProgress.self, from: data)

        #expect(decoded.completedLevelIDs == progress.completedLevelIDs)
        #expect(decoded.collectedStickerIDs == progress.collectedStickerIDs)
        #expect(decoded.unlockedAreaIDs == progress.unlockedAreaIDs)
        #expect(decoded.starlightShards == 2)
    }

    @Test("缺字段的旧存档回落到默认值")
    func legacyArchiveFallsBackToDefaults() throws {
        let decoded = try JSONDecoder().decode(SnakeProgress.self, from: Data("{}".utf8))

        #expect(decoded.schemaVersion == 1)
        #expect(decoded.completedLevelIDs.isEmpty)
        #expect(decoded.starlightShards == 0)
    }

    @Test("部分字段缺失时保留已有值")
    func partialArchiveKeepsPresentFields() throws {
        let json = #"{"completedLevelIDs": ["level-1"], "starlightShards": 3}"#

        let decoded = try JSONDecoder().decode(SnakeProgress.self, from: Data(json.utf8))

        #expect(decoded.completedLevelIDs == ["level-1"])
        #expect(decoded.starlightShards == 3)
        #expect(decoded.unlockedAreaIDs.isEmpty)
    }
}

/// 游戏设置
@Suite("SnakeSettings / 游戏设置")
struct SnakeSettingsTests {
    @Test("默认开启声音并跟随系统静音")
    func defaultSettings() {
        let settings = SnakeSettings()

        #expect(settings.schemaVersion == 1)
        #expect(settings.soundEnabled)
        #expect(settings.followsSystemMute)
        #expect(settings.reduceMotion == false)
        #expect(settings.lowReadingMode == false)
    }

    @Test("重置恢复默认开关")
    func resetRestoresDefaults() {
        var settings = SnakeSettings()
        settings.soundEnabled = false
        settings.reduceMotion = true
        settings.lowReadingMode = true

        settings.reset()

        #expect(settings.soundEnabled)
        #expect(settings.followsSystemMute)
        #expect(settings.reduceMotion == false)
        #expect(settings.lowReadingMode == false)
    }

    @Test("设置往返编解码保持一致")
    func codableRoundTrip() throws {
        var settings = SnakeSettings()
        settings.soundEnabled = false
        settings.reduceMotion = true

        let data = try JSONEncoder().encode(settings)
        let decoded = try JSONDecoder().decode(SnakeSettings.self, from: data)

        #expect(decoded.soundEnabled == false)
        #expect(decoded.reduceMotion)
        #expect(decoded.followsSystemMute)
    }

    @Test("缺字段的旧存档回落默认值")
    func legacyArchiveFallsBackToDefaults() throws {
        let decoded = try JSONDecoder().decode(SnakeSettings.self, from: Data("{}".utf8))

        #expect(decoded.soundEnabled)
        #expect(decoded.reduceMotion == false)
    }
}

/// 会话快照与恢复判定
@Suite("SnakeSessionSnapshot / 会话快照")
struct SnakeSessionSnapshotTests {
    @Test("默认快照为练习模式且蛇身与食物为空")
    func defaultSnapshot() {
        let snapshot = SnakeSessionSnapshot()

        #expect(snapshot.gameMode == .classic)
        #expect(snapshot.levelID == nil)
        #expect(snapshot.snake.isEmpty)
        #expect(snapshot.snack == nil)
        #expect(snapshot.direction == .right)
        #expect(snapshot.score == 0)
        #expect(snapshot.snacksEaten == 0)
    }

    @Test("练习模式在蛇身与食物齐备时可恢复")
    func classicSnapshotIsRestorable() {
        var snapshot = SnakeSessionSnapshot()
        snapshot.snake = [GridPoint(row: 6, col: 6), GridPoint(row: 6, col: 5)]
        snapshot.snack = Snack(point: GridPoint(row: 1, col: 1), kind: .apple)

        #expect(snapshot.isClassicPracticeRestorable)
    }

    @Test("缺少蛇身或食物时不可恢复")
    func incompleteClassicSnapshotIsNotRestorable() {
        var noSnake = SnakeSessionSnapshot()
        noSnake.snack = Snack(point: GridPoint(row: 1, col: 1), kind: .apple)
        #expect(noSnake.isClassicPracticeRestorable == false)

        var noSnack = SnakeSessionSnapshot()
        noSnack.snake = [GridPoint(row: 6, col: 6)]
        #expect(noSnack.isClassicPracticeRestorable == false)
    }

    @Test("星光路线模式不走练习恢复判定")
    func starlightRouteIsNotClassicPractice() {
        var snapshot = SnakeSessionSnapshot()
        snapshot.gameMode = .starlightRoute
        snapshot.levelID = "level-1"
        snapshot.snake = [GridPoint(row: 6, col: 6)]
        snapshot.snack = Snack(point: GridPoint(row: 1, col: 1), kind: .star)

        #expect(snapshot.isClassicPracticeRestorable == false)
    }

    @Test("缺少 pendingDirection 时回落为当前方向")
    func pendingDirectionFallsBackToDirection() throws {
        let json = """
        {
          "direction": "up",
          "score": 40,
          "snacksEaten": 2
        }
        """

        let decoded = try JSONDecoder().decode(SnakeSessionSnapshot.self, from: Data(json.utf8))

        #expect(decoded.direction == .up)
        #expect(decoded.pendingDirection == .up, "缺省时应与当前方向一致")
        #expect(decoded.score == 40)
        #expect(decoded.snacksEaten == 2)
        #expect(decoded.gameMode == .classic)
    }

    @Test("显式提供的 pendingDirection 优先保留")
    func explicitPendingDirectionIsPreserved() throws {
        var snapshot = SnakeSessionSnapshot()
        snapshot.direction = .left
        snapshot.pendingDirection = .right

        let data = try JSONEncoder().encode(snapshot)
        let decoded = try JSONDecoder().decode(SnakeSessionSnapshot.self, from: data)

        #expect(decoded.direction == .left)
        #expect(decoded.pendingDirection == .right)
    }

    @Test("完整快照往返编解码保持一致")
    func codableRoundTrip() throws {
        let snapshot = SnakeSessionSnapshot(
            gameMode: .starlightRoute,
            levelID: "level-3",
            snake: [GridPoint(row: 5, col: 5), GridPoint(row: 5, col: 4)],
            snack: Snack(point: GridPoint(row: 2, col: 2), kind: .berry),
            direction: .down,
            pendingDirection: .left,
            score: 120,
            snacksEaten: 7,
            elapsed: 42.5
        )

        let data = try JSONEncoder().encode(snapshot)
        let decoded = try JSONDecoder().decode(SnakeSessionSnapshot.self, from: data)

        #expect(decoded.gameMode == .starlightRoute)
        #expect(decoded.levelID == "level-3")
        #expect(decoded.snake == snapshot.snake)
        #expect(decoded.snack == snapshot.snack)
        #expect(decoded.direction == .down)
        #expect(decoded.pendingDirection == .left)
        #expect(decoded.score == 120)
        #expect(decoded.snacksEaten == 7)
        #expect(decoded.elapsed == 42.5)
    }

    @Test("恢复的蛇身与食物均在棋盘内")
    func restoredSnapshotStaysOnBoard() throws {
        let snapshot = SnakeSessionSnapshot(
            gameMode: .classic,
            levelID: nil,
            snake: SnakeKidsEngine.startingSnake,
            snack: Snack(point: GridPoint(row: 3, col: 3), kind: .banana),
            direction: .right,
            pendingDirection: .right,
            score: 0,
            snacksEaten: 0,
            elapsed: 0
        )

        let data = try JSONEncoder().encode(snapshot)
        let decoded = try JSONDecoder().decode(SnakeSessionSnapshot.self, from: data)

        for point in decoded.snake {
            #expect((0..<SnakeKidsEngine.rows).contains(point.row))
            #expect((0..<SnakeKidsEngine.columns).contains(point.col))
        }
        let snack = try #require(decoded.snack)
        #expect((0..<SnakeKidsEngine.rows).contains(snack.point.row))
        #expect((0..<SnakeKidsEngine.columns).contains(snack.point.col))
    }
}

/// 枚举与展示模型
@Suite("SnakeModels / 枚举与展示")
struct SnakeModelsTests {
    @Test("难度步长随难度递减，宽松模式可穿墙")
    func difficultyTicksAndWallRule() {
        let ticks = SnakeDifficulty.allCases.map(\.tickInterval)

        // allCases 顺序为 cozy → steady → brave，步长应逐级变小（游戏更快）
        #expect(ticks == ticks.sorted(by: >), "步长应随难度递减：\(ticks)")
        #expect(SnakeDifficulty.cozy.wrapsAroundWalls)
        #expect(SnakeDifficulty.steady.wrapsAroundWalls == false)
        #expect(SnakeDifficulty.brave.wrapsAroundWalls == false)
    }

    @Test("方向互为相反")
    func directionsAreOpposites() {
        for direction in SnakeDirection.allCases {
            #expect(direction.opposite.opposite == direction, "\(direction) 的相反方向不对称")
        }
        #expect(SnakeDirection.up.opposite == .down)
        #expect(SnakeDirection.left.opposite == .right)
        #expect(SnakeDirection.allCases.count == 4)
    }

    @Test("食物分值递增")
    func snackPointsAreOrdered() {
        #expect(SnackKind.apple.points < SnackKind.berry.points)
        #expect(SnackKind.berry.points < SnackKind.banana.points)
        #expect(SnackKind.banana.points < SnackKind.star.points)
        for kind in SnackKind.allCases {
            #expect(kind.points > 0)
            #expect(!kind.icon.isEmpty)
            #expect(!kind.title.isEmpty)
        }
    }

    @Test("障碍物 ID 由种类与坐标组成且唯一")
    func obstacleIDIsComposite() {
        let a = SnakeObstacle(point: GridPoint(row: 1, col: 2), kind: .pebble)
        let b = SnakeObstacle(point: GridPoint(row: 1, col: 2), kind: .stump)
        let c = SnakeObstacle(point: GridPoint(row: 2, col: 1), kind: .pebble)

        #expect(a.id != b.id, "不同种类应有不同 ID")
        #expect(a.id != c.id, "不同坐标应有不同 ID")
        #expect(Set([a.id, b.id, c.id]).count == 3)
    }

    @Test("障碍物类型文案与图标齐备")
    func obstacleKindsAreComplete() {
        for kind in SnakeObstacleKind.allCases {
            #expect(!kind.title.isEmpty)
            #expect(!kind.icon.isEmpty)
        }
        #expect(Set(SnakeObstacleKind.allCases.map(\.title)).count == 3)
    }

    @Test("游戏状态四种取值齐备")
    func gameStatusesAreComplete() {
        #expect(Set([SnakeGameStatus.ready, .playing, .paused, .gameOver].map(\.rawValue)).count == 4)
    }

    @Test("模式与难度均有互不相同的标题")
    func modesAndDifficultiesHaveDistinctTitles() {
        #expect(Set(SnakeGameMode.allCases.map(\.title)).count == SnakeGameMode.allCases.count)
        #expect(Set(SnakeDifficulty.allCases.map(\.title)).count == SnakeDifficulty.allCases.count)
    }

    @Test("坐标遵循值语义且可作集合元素")
    func gridPointIsHashable() {
        let a = GridPoint(row: 1, col: 2)
        let b = GridPoint(row: 1, col: 2)

        #expect(a == b)
        #expect(Set([a, b]).count == 1)
    }

    @Test("关卡缺失时长字段时使用儿童友好默认值")
    func levelDecodesWithDefaultDurations() throws {
        let json = """
        {
          "id": "legacy",
          "title": "旧关卡",
          "area": "区域",
          "lesson": "课程",
          "route": [{"row": 1, "col": 1}],
          "obstacles": [],
          "sticker": {"id": "s1", "title": "贴纸", "subtitle": "副标题", "systemImage": "star.fill"}
        }
        """

        let decoded = try JSONDecoder().decode(SnakeRouteLevel.self, from: Data(json.utf8))

        #expect(decoded.targetMinSeconds == 30)
        #expect(decoded.targetMaxSeconds == 120)
        #expect(decoded.isReplayable)
        #expect(decoded.contentPackID == SnakeKidsEngine.coreContentPackID)
        #expect(decoded.hasChildFriendlyTargetDuration)
    }

    @Test("内容包 ID 唯一且文案齐备")
    func contentPacksAreWellFormed() {
        let packs = SnakeKidsEngine.contentPacks

        #expect(Set(packs.map(\.id)).count == packs.count)
        for pack in packs {
            #expect(!pack.title.isEmpty, "内容包 \(pack.id) 缺少标题")
            #expect(!pack.releaseNote.isEmpty, "内容包 \(pack.id) 缺少更新说明")
            #expect(!pack.huluPlanetVersionTag.isEmpty, "内容包 \(pack.id) 缺少联动版本")
        }
    }

    @Test("内容包包含核心包与节日模板两类")
    func contentPackKindsCoverCoreAndSeasonal() {
        let kinds = Set(SnakeKidsEngine.contentPacks.map(\.kind))

        #expect(kinds.contains(.core))
        #expect(kinds.contains(.seasonal))
    }
}
