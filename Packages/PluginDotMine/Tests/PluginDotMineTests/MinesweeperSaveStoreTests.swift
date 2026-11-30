import Foundation
import Testing

@testable import PluginDotMine

/// 测试用临时目录：每个用例独立目录，用例结束自动清理。
struct TempDir {
    let url: URL

    init(_ name: String) {
        url = FileManager.default.temporaryDirectory
            .appendingPathComponent("PluginDotMineTests-\(name)-\(UUID().uuidString)")
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    }

    func file(_ name: String) -> URL {
        url.appendingPathComponent(name)
    }

    func cleanup() {
        try? FileManager.default.removeItem(at: url)
    }
}

/// 构造符合难度规格的完整棋盘，用于存档校验测试。
struct GridFactory {
    /// 生成一个「未开始」状态的合法棋盘：格子数正确、无雷、旗数与剩余雷数匹配。
    static func fresh(difficulty: Difficulty) -> [[Cell]] {
        let config = difficulty.config
        var grid: [[Cell]] = []
        for r in 0..<config.rows {
            var cells: [Cell] = []
            for c in 0..<config.cols {
                cells.append(Cell(row: r, col: c))
            }
            grid.append(cells)
        }
        return grid
    }

    /// 生成一个「进行中」的合法棋盘：恰好 config.mines 个雷，旗数与 minesRemaining 匹配。
    static func playing(
        difficulty: Difficulty,
        flagCount: Int = 0,
        safetyBubbles: Int? = nil
    ) -> [[Cell]] {
        let config = difficulty.config
        var grid = fresh(difficulty: difficulty)

        // 在前若干格放雷
        var placed = 0
        outer: for r in 0..<config.rows {
            for c in 0..<config.cols where placed < config.mines {
                grid[r][c].isMine = true
                placed += 1
            }
            if placed >= config.mines { break outer }
        }

        // 前 flagCount 个非雷格插旗
        var flagged = 0
        outer: for r in 0..<config.rows {
            for c in 0..<config.cols where flagged < flagCount {
                if !grid[r][c].isMine {
                    grid[r][c].state = .flagged
                    flagged += 1
                }
            }
            if flagged >= flagCount { break outer }
        }

        return grid
    }

    /// 计算给定棋盘的旗子数。
    static func flagCount(in grid: [[Cell]]) -> Int {
        grid.reduce(0) { $0 + $1.filter { $0.state == .flagged }.count }
    }

    /// 计算给定棋盘的雷数。
    static func mineCount(in grid: [[Cell]]) -> Int {
        grid.reduce(0) { $0 + $1.filter(\.isMine).count }
    }
}

/// 存档校验：只有结构与计数自洽的存档才允许恢复
@Suite("MinesweeperSaveGame / 存档校验")
struct MinesweeperSaveGameTests {
    private func makeSave(
        difficulty: Difficulty = .sprout,
        gameState: GameState = .playing,
        grid: [[Cell]]? = nil,
        flagCount: Int = 0,
        minesRemaining: Int? = nil,
        safetyBubbles: Int? = nil,
        timeElapsed: Int = 0
    ) -> MinesweeperSaveGame {
        let resolvedGrid = grid ?? GridFactory.playing(difficulty: difficulty, flagCount: flagCount)
        let resolvedMines = minesRemaining ?? (difficulty.config.mines - GridFactory.flagCount(in: resolvedGrid))
        return MinesweeperSaveGame(
            difficulty: difficulty,
            gameState: gameState,
            timeElapsed: timeElapsed,
            minesRemaining: resolvedMines,
            safetyBubblesRemaining: safetyBubbles ?? difficulty.safetyBubbleAllowance,
            grid: resolvedGrid
        )
    }


    /// `SaveError` 未实现 `Equatable`，因此统一断言「抛出的错误是 SaveError」。
    private func expectSaveError(
        _ comment: String,
        sourceLocation: SourceLocation = #_sourceLocation,
        _ body: () throws -> Void
    ) {
        do {
            try body()
            Issue.record("期望抛出 MinesweeperSaveStore.SaveError：\(comment)", sourceLocation: sourceLocation)
        } catch is MinesweeperSaveStore.SaveError {
            // 符合预期
        } catch {
            Issue.record("期望 SaveError，实际为 \(error)：\(comment)", sourceLocation: sourceLocation)
        }
    }

    // MARK: - 正常存档

    @Test("进行中的合法存档通过校验")
    func validPlayingSavePasses() throws {
        try makeSave().validate()
    }

    @Test("未开始状态允许棋盘上没有雷")
    func notStartedSaveAllowsNoMines() throws {
        let save = makeSave(
            gameState: .notStarted,
            grid: GridFactory.fresh(difficulty: .sprout),
            minesRemaining: Difficulty.sprout.config.mines
        )

        try save.validate()
    }

    @Test("各难度都能生成合法存档")
    func everyDifficultyProducesValidSave() throws {
        for difficulty in Difficulty.allCases {
            try makeSave(difficulty: difficulty).validate()
        }
    }

    // MARK: - schema 版本

    @Test("高于当前版本的 schema 被拒绝")
    func futureSchemaIsRejected() throws {
        var save = makeSave()
        save.schemaVersion = MinesweeperSaveGame.currentSchemaVersion + 1

        expectSaveError("save") {
            try save.validate()
            }
    }

    @Test("schema 错误携带具体版本号")
    func unsupportedSchemaCarriesVersion() throws {
        var save = makeSave()
        save.schemaVersion = 99

        do {
            try save.validate()
            Issue.record("应当抛出错误")
        } catch let error as MinesweeperSaveStore.SaveError {
            guard case .unsupportedSchema(let version) = error else {
                Issue.record("期望 unsupportedSchema，实际为 \(error)")
                return
            }
            #expect(version == 99)
        }
    }

    // MARK: - 棋盘结构

    @Test("行数不符的棋盘被拒绝")
    func wrongRowCountIsRejected() throws {
        let save = makeSave()
        var broken = save
        broken.grid.removeLast()

        expectSaveError("broken") {
            try broken.validate()
            }
    }

    @Test("列数不符的棋盘被拒绝")
    func wrongColumnCountIsRejected() throws {
        let save = makeSave()
        var broken = save
        broken.grid[0].removeLast()

        expectSaveError("broken") {
            try broken.validate()
            }
    }

    @Test("格子坐标与所在位置不符时拒绝")
    func mismatchedCellCoordinatesAreRejected() throws {
        var broken = makeSave()
        broken.grid[2][3] = Cell(row: 9, col: 9)

        expectSaveError("broken") {
            try broken.validate()
            }
    }

    @Test("换难度后棋盘尺寸不匹配时被拒绝")
    func gridSizeMustMatchDifficulty() throws {
        var broken = makeSave(difficulty: .sprout)  // 8x8
        broken.difficulty = .littleSprout          // 6x6

        expectSaveError("broken") {
            try broken.validate()
            }
    }

    // MARK: - 计数一致性

    @Test("进行中但雷数不符时被拒绝")
    func wrongMineCountIsRejected() throws {
        let save = makeSave()
        var broken = save
        broken.grid[0][0].isMine = !broken.grid[0][0].isMine
        broken.grid[0][1].isMine = !broken.grid[0][1].isMine

        expectSaveError("broken") {
            try broken.validate()
            }
    }

    @Test("剩余雷数与旗子数不匹配时被拒绝")
    func inconsistentCountersAreRejected() throws {
        var broken = makeSave(difficulty: .sprout, flagCount: 2)
        broken.minesRemaining = Difficulty.sprout.config.mines  // 应为 mines - 2

        expectSaveError("broken") {
            try broken.validate()
            }
    }

    @Test("负数用时被拒绝")
    func negativeTimeIsRejected() throws {
        var broken = makeSave()
        broken.timeElapsed = -1

        expectSaveError("broken") {
            try broken.validate()
            }
    }

    // MARK: - 安全泡泡

    @Test("泡泡数超出额度时被夹取到额度，因此校验通过")
    func excessiveSafetyBubblesAreClampedBeforeValidation() throws {
        // resolvedSafetyBubblesRemaining 先把原始值夹到 [0, 额度]，
        // 因此 validate 的范围检查对已夹取值恒成立——这是防御性设计而非漏判：
        // 存档中的原始值无法绕过夹取。
        var overLimit = makeSave(difficulty: .littleSprout)  // 额度为 2
        overLimit.safetyBubblesRemaining = 3
        #expect(overLimit.resolvedSafetyBubblesRemaining == 2)
        try overLimit.validate()

        var zeroAllowance = makeSave(difficulty: .trailblazer)  // 额度为 0
        zeroAllowance.safetyBubblesRemaining = 1
        #expect(zeroAllowance.resolvedSafetyBubblesRemaining == 0)
        try zeroAllowance.validate()
    }

    @Test("夹取后的泡泡数恒落在额度区间内")
    func resolvedBubblesAlwaysWithinAllowance() {
        for difficulty in Difficulty.allCases {
            for raw in [-100, -1, 0, 1, 5, 100] {
                var save = makeSave(difficulty: difficulty)
                save.safetyBubblesRemaining = raw

                let resolved = save.resolvedSafetyBubblesRemaining
                #expect(resolved >= 0)
                #expect(resolved <= difficulty.safetyBubbleAllowance, "\\(difficulty) 夹取后仍超额度：raw=\\(raw)")
            }
        }
    }

    @Test("缺省泡泡数时按难度迁移默认值")
    func missingSafetyBubblesMigratesToDefault() throws {
        var save = makeSave(difficulty: .littleSprout)
        save.safetyBubblesRemaining = nil  // 模拟旧版本存档

        // 额度为 2，迁移默认值取 min(1, 2) = 1
        #expect(save.resolvedSafetyBubblesRemaining == 1)
        try save.validate()
    }

    @Test("缺失泡泡数时不超过当前难度额度")
    func migratedBubblesNeverExceedAllowance() {
        for difficulty in Difficulty.allCases {
            var save = makeSave(difficulty: difficulty)
            save.safetyBubblesRemaining = nil

            #expect(
                save.resolvedSafetyBubblesRemaining <= difficulty.safetyBubbleAllowance,
                "\(difficulty) 迁移后的泡泡数超过额度"
            )
            #expect(save.resolvedSafetyBubblesRemaining >= 0)
        }
    }

    @Test("负数泡泡数被夹到 0")
    func negativeBubblesAreClampedToZero() {
        var save = makeSave(difficulty: .rainbow)
        save.safetyBubblesRemaining = -5

        #expect(save.resolvedSafetyBubblesRemaining == 0)
    }

    @Test("超出额度的泡泡数被夹到额度")
    func excessiveBubblesAreClampedToAllowance() {
        var save = makeSave(difficulty: .sprout)  // 额度 1
        save.safetyBubblesRemaining = 99

        #expect(save.resolvedSafetyBubblesRemaining == 1)
    }

    // MARK: - 编解码

    @Test("存档往返编解码保持一致")
    func codableRoundTrip() throws {
        let save = makeSave(difficulty: .rainbow, timeElapsed: 42)
        let data = try JSONEncoder().encode(save)
        let decoded = try JSONDecoder().decode(MinesweeperSaveGame.self, from: data)

        #expect(decoded.difficulty == save.difficulty)
        #expect(decoded.gameState == save.gameState)
        #expect(decoded.grid.count == save.grid.count)
        #expect(decoded.timeElapsed == 42)
        #expect(decoded.schemaVersion == save.schemaVersion)
    }
}

/// 存档读写：主存档损坏时回退备份，缺失时返回 nil
@Suite("MinesweeperSaveStore / 存档读写")
struct MinesweeperSaveStoreTests {
    private func makeSave(difficulty: Difficulty = .sprout) -> MinesweeperSaveGame {
        MinesweeperSaveGame(
            difficulty: difficulty,
            gameState: .playing,
            timeElapsed: 0,
            minesRemaining: difficulty.config.mines,
            safetyBubblesRemaining: difficulty.safetyBubbleAllowance,
            grid: GridFactory.playing(difficulty: difficulty)
        )
    }

    @Test("保存后能从指定路径读回")
    func saveThenLoad() throws {
        let temp = TempDir("saveLoad")
        defer { temp.cleanup() }

        let url = temp.file("save.json")
        let backup = temp.file("save.backup.json")
        try MinesweeperSaveStore.save(makeSave(), to: url, backupURL: backup)

        let loaded = try #require(try MinesweeperSaveStore.load(from: url, backupURL: backup))
        #expect(loaded.difficulty == .sprout)
    }

    @Test("主存档与备份都不存在时返回 nil")
    func loadReturnsNilWhenNoFilesExist() throws {
        let temp = TempDir("saveMissing")
        defer { temp.cleanup() }

        let loaded = try MinesweeperSaveStore.load(
            from: temp.file("none.json"),
            backupURL: temp.file("none.backup.json")
        )

        #expect(loaded == nil)
    }

    @Test("二次保存时把旧存档复制为备份")
    func secondSaveCreatesBackup() throws {
        let temp = TempDir("saveBackup")
        defer { temp.cleanup() }

        let url = temp.file("save.json")
        let backup = temp.file("save.backup.json")

        try MinesweeperSaveStore.save(makeSave(difficulty: .sprout), to: url, backupURL: backup)
        #expect(FileManager.default.fileExists(atPath: url.path))
        #expect(FileManager.default.fileExists(atPath: backup.path) == false, "首次保存不应产生备份")

        try MinesweeperSaveStore.save(makeSave(difficulty: .rainbow), to: url, backupURL: backup)
        #expect(FileManager.default.fileExists(atPath: backup.path), "二次保存应生成备份")

        // 备份里是第一次保存的难度，主文件是第二次的
        let fromBackup = try MinesweeperSaveStore.load(from: temp.file("missing.json"), backupURL: backup)
        #expect(fromBackup?.difficulty == .sprout)
        let fromMain = try MinesweeperSaveStore.load(from: url, backupURL: backup)
        #expect(fromMain?.difficulty == .rainbow)
    }

    @Test("主存档损坏时回退到备份")
    func corruptedMainSaveFallsBackToBackup() throws {
        let temp = TempDir("saveFallback")
        defer { temp.cleanup() }

        let url = temp.file("save.json")
        let backup = temp.file("save.backup.json")

        // 第一次保存产生有效内容，随后被覆盖为损坏数据
        try MinesweeperSaveStore.save(makeSave(difficulty: .sprout), to: url, backupURL: backup)
        try MinesweeperSaveStore.save(makeSave(difficulty: .rainbow), to: url, backupURL: backup)
        try Data("not-json".utf8).write(to: url)

        let loaded = try #require(try MinesweeperSaveStore.load(from: url, backupURL: backup))
        #expect(loaded.difficulty == .sprout, "应回退到备份中的旧存档")
    }

    @Test("主存档与备份均损坏时抛出错误")
    func bothCorruptedThrows() throws {
        let temp = TempDir("saveBothCorrupt")
        defer { temp.cleanup() }

        let url = temp.file("save.json")
        let backup = temp.file("save.backup.json")
        try Data("bad".utf8).write(to: url)
        try Data("worse".utf8).write(to: backup)

        #expect(throws: (any Error).self) {
            try MinesweeperSaveStore.load(from: url, backupURL: backup)
        }
    }

    @Test("校验不通过的存档不会被写入")
    func invalidSaveIsNotWritten() throws {
        let temp = TempDir("saveInvalid")
        defer { temp.cleanup() }

        let url = temp.file("save.json")
        var broken = makeSave()
        broken.grid.removeLast()  // 行数不符

        #expect(throws: (any Error).self) {
            try MinesweeperSaveStore.save(broken, to: url, backupURL: nil)
        }
        #expect(FileManager.default.fileExists(atPath: url.path) == false)
    }

    @Test("备份路径为主存档路径追加 backup 扩展名")
    func backupURLIsDerivedByExtension() {
        let url = URL(fileURLWithPath: "/tmp/save.json")

        // appendingPathExtension 在原文件名后追加，故为 save.json.backup
        #expect(MinesweeperSaveStore.backupURL(for: url).lastPathComponent == "save.json.backup")
        #expect(MinesweeperSaveStore.backupURL(for: url).pathExtension == "backup")
    }

}
