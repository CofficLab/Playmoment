import Foundation
import Testing

@testable import PluginDotMine

/// 难度配置：尺寸、地雷数与安全泡泡额度必须自洽
@Suite("Difficulty / 难度配置")
struct DifficultyTests {
    @Test("全部难度在预设列表中且按难度递进")
    func allCasesAreOrderedAndComplete() {
        #expect(Difficulty.allCases == [.littleSprout, .sprout, .rainbow, .star, .trailblazer])
        #expect(Set(Difficulty.allCases.map(\.rawValue)).count == Difficulty.allCases.count)
    }

    @Test("地雷数严格少于格子总数，且随难度递增")
    func mineCountIsPlayableAndIncreasing() {
        for difficulty in Difficulty.allCases {
            let config = difficulty.config
            #expect(config.mines < config.rows * config.cols, "\(difficulty) 的地雷数超过格子数")
            #expect(config.mines > 0, "\(difficulty) 没有地雷")
        }

        let mineCounts = Difficulty.allCases.map { $0.config.mines }
        #expect(mineCounts == mineCounts.sorted())
        #expect(Set(mineCounts).count == mineCounts.count, "各难度地雷数不应重复")
    }

    @Test("棋盘尺寸随难度不减")
    func boardSizeNeverShrinks() {
        let sizes = Difficulty.allCases.map { $0.config.rows * $0.config.cols }
        #expect(sizes == sizes.sorted())
    }

    @Test("进阶推理无安全泡泡，其余难度至少一个")
    func safetyBubbleAllowanceMatchesDifficulty() {
        #expect(Difficulty.littleSprout.safetyBubbleAllowance == 2)
        #expect(Difficulty.sprout.safetyBubbleAllowance == 1)
        #expect(Difficulty.rainbow.safetyBubbleAllowance == 1)
        #expect(Difficulty.star.safetyBubbleAllowance == 1)
        #expect(Difficulty.trailblazer.safetyBubbleAllowance == 0)
    }

    @Test("安全泡泡额度不超过地雷数")
    func safetyBubblesDoNotExceedMines() {
        for difficulty in Difficulty.allCases {
            #expect(
                difficulty.safetyBubbleAllowance <= difficulty.config.mines,
                "\(difficulty) 的泡泡额度超过地雷数"
            )
        }
    }

    @Test("标题与副标题非空且互不重复")
    func titlesAreDistinct() {
        #expect(Set(Difficulty.allCases.map(\.title)).count == Difficulty.allCases.count)
        for difficulty in Difficulty.allCases {
            #expect(!difficulty.title.isEmpty)
            #expect(!difficulty.subtitle.isEmpty)
        }
    }

    @Test("最小难度仍有足够的非雷格供首步展开")
    func smallestBoardHasRoomForFirstMove() {
        let config = Difficulty.littleSprout.config

        // 首步排除 3x3 区域，需要剩余候选格 >= 地雷数
        let excluded = 9
        let candidates = config.rows * config.cols - excluded
        #expect(candidates >= config.mines)
    }
}

/// 单元格与提示模型
@Suite("Cell / 单元格模型")
struct CellTests {
    @Test("默认单元格为隐藏、无雷、零邻雷")
    func defaultCellIsHiddenAndEmpty() {
        let cell = Cell(row: 2, col: 3)

        #expect(cell.isMine == false)
        #expect(cell.state == .hidden)
        #expect(cell.adjacentMines == 0)
        #expect(cell.isExploded == false)
    }

    @Test("单元格 ID 由行列组成且唯一")
    func cellIDIsRowColBased() {
        #expect(Cell(row: 0, col: 0).id == "0-0")
        #expect(Cell(row: 3, col: 7).id == "3-7")
        #expect(Cell(row: 0, col: 1).id != Cell(row: 1, col: 0).id)
    }

    @Test("单元格遵循值语义，副本互不影响")
    func cellIsValueType() {
        let original = Cell(row: 1, col: 1)
        var copy = original
        copy.state = .revealed
        copy.isMine = true

        #expect(original.state == .hidden)
        #expect(original.isMine == false)
    }

    @Test("三种单元格状态可往返编解码")
    func cellStatesRoundTrip() throws {
        for state in [CellState.hidden, .revealed, .flagged] {
            let cell = Cell(row: 0, col: 0, isMine: true, state: state, adjacentMines: 3, isExploded: true)
            let data = try JSONEncoder().encode(cell)
            let decoded = try JSONDecoder().decode(Cell.self, from: data)

            #expect(decoded == cell)
        }
    }

    @Test("缺少可选字段的格子存档解码失败")
    func cellRequiresAllCodingKeys() {
        // Cell 使用合成 Codable：属性默认值不参与解码，缺字段即失败。
        // 这是存档校验能捕获「半截存档」的原因。
        let json = #"{"row": 1, "col": 2}"#

        #expect(throws: (any Error).self) {
            try JSONDecoder().decode(Cell.self, from: Data(json.utf8))
        }
    }

    @Test("字段齐全的格子存档可解码")
    func fullyPopulatedCellDecodes() throws {
        let original = Cell(row: 2, col: 5, isMine: true, state: .flagged, adjacentMines: 4, isExploded: false)
        let data = try JSONEncoder().encode(original)

        #expect(try JSONDecoder().decode(Cell.self, from: data) == original)
    }

    @Test("游戏状态四种取值齐备")
    func gameStatesAreComplete() {
        #expect(Set([GameState.notStarted, .playing, .won, .lost].map(\.rawValue)).count == 4)
    }

    @Test("音效与环境音资产名互不重复")
    func audioCuesAreDistinct() {
        let audio = MinesweeperAudioCue.allCases.map(\.assetName)
        let ambient = MinesweeperAmbientCue.allCases.map(\.assetName)

        #expect(Set(audio).count == audio.count)
        #expect(Set(ambient).count == ambient.count)
        #expect(Set(audio).count == MinesweeperAudioCue.allCases.count)
        #expect(Set(ambient).count == MinesweeperAmbientCue.allCases.count)
        #expect(audio.allSatisfy { !$0.isEmpty })
        #expect(ambient.allSatisfy { !$0.isEmpty })
    }

    @Test("音效与环境音命名空间不冲突")
    func audioAndAmbientNamesDoNotCollide() {
        let audio = Set(MinesweeperAudioCue.allCases.map(\.assetName))
        let ambient = Set(MinesweeperAmbientCue.allCases.map(\.assetName))

        #expect(audio.isDisjoint(with: ambient))
    }

    @Test("提示携带动作、可选坐标、文案与解释步骤")
    func hintCarriesActionAndExplanation() {
        let hint = MinesweeperHint(
            action: .openSafeTile,
            row: 2,
            col: 3,
            message: "可以打开",
            explanationSteps: ["第一步", "第二步"]
        )

        #expect(hint.action == .openSafeTile)
        #expect(hint.row == 2)
        #expect(hint.col == 3)
        #expect(hint.explanationSteps.count == 2)
        #expect(!hint.message.isEmpty)
    }

    @Test("无坐标提示的行列均为 nil")
    func hintWithoutCoordinates() {
        let hint = MinesweeperHint(
            action: .observeMore,
            row: nil,
            col: nil,
            message: "继续观察",
            explanationSteps: []
        )

        #expect(hint.row == nil)
        #expect(hint.col == nil)
        #expect(hint.explanationSteps.isEmpty)
    }

    @Test("提示的相等性仅取决于全部字段")
    func hintEquality() {
        let a = MinesweeperHint(action: .startGame, row: nil, col: nil, message: "开始", explanationSteps: [])
        let b = MinesweeperHint(action: .startGame, row: nil, col: nil, message: "开始", explanationSteps: [])
        let c = MinesweeperHint(action: .startGame, row: nil, col: nil, message: "另一个", explanationSteps: [])

        #expect(a == b)
        #expect(a != c)
    }
}

/// 关卡目录：定义自洽性与关卡方案可离线性
@Suite("MinesweeperLevelCatalog / 关卡目录")
struct MinesweeperLevelCatalogTests {
    @Test("关卡 ID 唯一，首章关卡均属于首章")
    func levelIDsAreUnique() {
        let levels = MinesweeperLevelCatalog.allLevels

        #expect(!levels.isEmpty)
        #expect(Set(levels.map(\.id)).count == levels.count)
        #expect(MinesweeperLevelCatalog.firstChapter.allSatisfy { $0.chapterID == MinesweeperLevelCatalog.firstChapterID })
    }

    @Test("每关的地雷数少于格子总数")
    func everyLevelIsPlayable() {
        for level in MinesweeperLevelCatalog.allLevels {
            #expect(
                level.surprisePoints < level.rows * level.cols,
                "关卡 \(level.id) 的惊喜点数超过格子数"
            )
            #expect(level.surprisePoints > 0, "关卡 \(level.id) 没有惊喜点")
            #expect(level.rows > 0 && level.cols > 0, "关卡 \(level.id) 尺寸非法")
        }
    }

    @Test("所有关卡方案均可离线游玩")
    func everyPlayPlanIsOfflinePlayable() {
        for plan in MinesweeperLevelCatalog.firstChapterPlayPlans {
            #expect(plan.isOfflinePlayable, "关卡 \(plan.levelID) 无法离线游玩")
        }
        #expect(MinesweeperLevelCatalog.freePracticePlan.isOfflinePlayable)
    }

    @Test("自由练习关卡存在且标记为可跳过")
    func freePracticeLevelExists() {
        let plan = MinesweeperLevelCatalog.freePracticePlan

        #expect(plan.kind == .freePractice)
        #expect(plan.isSkippable)
    }

    @Test("关卡文案与目标时长齐备")
    func levelMetadataIsComplete() {
        for level in MinesweeperLevelCatalog.allLevels {
            #expect(!level.title.isEmpty, "关卡 \(level.id) 缺少标题")
            #expect(!level.guidance.isEmpty, "关卡 \(level.id) 缺少引导语")
            #expect(level.targetMinutes.lowerBound <= level.targetMinutes.upperBound, "关卡 \(level.id) 时长区间非法")
            #expect(!level.ageBand.isEmpty, "关卡 \(level.id) 缺少年龄段")
        }
    }

    @Test("每日题目排除亲子与自由练习关卡")
    func dailyPuzzleExcludesNonPuzzleLevels() {
        for day in 0..<20 {
            let puzzle = MinesweeperLevelCatalog.dailyPuzzle(for: day)

            #expect(puzzle.kind != .parentChallenge, "第 \(day) 天抽到了亲子关卡")
            #expect(puzzle.kind != .freePractice, "第 \(day) 天抽到了自由练习")
            #expect(puzzle.id.hasPrefix("daily-"), "第 \(day) 天的 ID 未加 daily 前缀")
            #expect(puzzle.chapterID == "daily-local")
        }
    }

    @Test("每日题目在相同天数下确定，负数索引也可取模")
    func dailyPuzzleIsDeterministic() {
        for day in [-7, -1, 0, 1, 13, 99] {
            let first = MinesweeperLevelCatalog.dailyPuzzle(for: day)
            let second = MinesweeperLevelCatalog.dailyPuzzle(for: day)

            #expect(first.id == second.id)
            #expect(first.surprisePoints > 0)
            #expect(first.rows > 0 && first.cols > 0)
        }
    }

    @Test("不同天数覆盖多个不同题目")
    func dailyPuzzleVariesByDay() {
        let ids = (0..<10).map { MinesweeperLevelCatalog.dailyPuzzle(for: $0).id }

        #expect(Set(ids).count > 1, "多天的每日题目不应完全相同")
    }
}
