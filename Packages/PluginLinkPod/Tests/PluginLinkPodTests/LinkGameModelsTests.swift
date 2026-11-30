import Foundation
import Testing

@testable import PluginLinkPod

/// 难度配置：尺寸、时限与图标集必须随难度单调变化
@Suite("LinkGameDifficulty / 难度配置")
struct LinkGameDifficultyTests {
    @Test("三个难度取值齐备")
    func allCasesAreComplete() {
        #expect(LinkGameDifficulty.allCases == [.easy, .normal, .hard])
        #expect(Set(LinkGameDifficulty.allCases.map(\.rawValue)).count == 3)
    }

    @Test("棋盘为正方形且随难度增大")
    func boardIsSquareAndGrows() {
        for difficulty in LinkGameDifficulty.allCases {
            #expect(difficulty.rows == difficulty.columns, "\(difficulty) 的棋盘不是正方形")
            #expect(difficulty.rows > 0)
        }

        let sizes = LinkGameDifficulty.allCases.map(\.rows)
        #expect(sizes == sizes.sorted())
        #expect(Set(sizes).count == sizes.count)
    }

    @Test("时限随难度递增")
    func timeLimitIncreases() {
        let limits = LinkGameDifficulty.allCases.map(\.timeLimit)

        #expect(limits == limits.sorted())
        #expect(Set(limits).count == limits.count)
        #expect(LinkGameDifficulty.easy.timeLimit > 0)
    }

    @Test("图标集大小随难度递增且不超过格子数")
    func iconSetScalesAndFitsBoard() {
        let sizes = LinkGameDifficulty.allCases.map(\.iconSetSize)

        #expect(sizes == sizes.sorted())

        for difficulty in LinkGameDifficulty.allCases {
            let cells = difficulty.rows * difficulty.columns
            #expect(difficulty.iconSetSize > 0)
            #expect(difficulty.iconSetSize <= cells, "\(difficulty) 的图标数超过格子数")
            // 至少能放下两枚图标构成一对
            #expect(difficulty.iconSetSize >= 2)
        }
    }

    @Test("难度图标数为配置常量（10 / 15 / 20）")
    func iconSetSizesAreConfigured() {
        // 注意 normal 为 15（奇数）：连连看允许棋盘剩余零散图标，
        // 并不强制图标数为偶数，因此此处按实际配置断言而非偶数规则。
        #expect(LinkGameDifficulty.easy.iconSetSize == 10)
        #expect(LinkGameDifficulty.normal.iconSetSize == 15)
        #expect(LinkGameDifficulty.hard.iconSetSize == 20)
    }

    @Test("图标集越小棋盘越小，符合低难度直觉")
    func easierLevelsAreSmallerAndQuicker() {
        let easy = LinkGameDifficulty.easy
        let hard = LinkGameDifficulty.hard

        #expect(easy.rows < hard.rows)
        #expect(easy.timeLimit < hard.timeLimit)
        #expect(easy.iconSetSize < hard.iconSetSize)
    }
}

/// 格子与坐标模型
@Suite("LinkGameTile / 格子模型")
struct LinkGameTileTests {
    @Test("默认未消除且未选中")
    func defaultFlagsAreFalse() {
        let tile = LinkGameTile(id: UUID(), content: "🐰", row: 2, col: 3)

        #expect(tile.isMatched == false)
        #expect(tile.isSelected == false)
        #expect(tile.row == 2)
        #expect(tile.col == 3)
    }

    @Test("ID 由构造传入，相同 ID 的格子相等")
    func identityIsByID() {
        let id = UUID()
        let a = LinkGameTile(id: id, content: "🐰", row: 0, col: 0)
        let b = LinkGameTile(id: id, content: "🐰", row: 0, col: 0)

        #expect(a == b)
        #expect(a.id == b.id)
    }

    @Test("坐标不同的同 ID 格子不相等")
    func coordinatesAffectEquality() {
        let id = UUID()
        let a = LinkGameTile(id: id, content: "🐰", row: 0, col: 0)
        let b = LinkGameTile(id: id, content: "🐰", row: 1, col: 0)

        #expect(a != b)
    }

    @Test("状态位互不影响")
    func flagsAreIndependent() {
        let tile = LinkGameTile(id: UUID(), content: "🐰", isMatched: true, row: 0, col: 0)

        #expect(tile.isMatched)
        #expect(tile.isSelected == false)
    }

    @Test("格子往返编解码保持一致")
    func codableRoundTrip() throws {
        let original = LinkGameTile(id: UUID(), content: "🐰", isMatched: true, isSelected: true, row: 4, col: 5)
        let data = try JSONEncoder().encode(original)

        #expect(try JSONDecoder().decode(LinkGameTile.self, from: data) == original)
    }

    @Test("坐标描述为 (行,列)")
    func gridPointDescription() {
        #expect(GridPoint(r: 3, c: 7).description == "(3, 7)")
    }

    @Test("坐标遵循值语义并可作字典键")
    func gridPointIsHashable() {
        let a = GridPoint(r: 1, c: 2)
        let b = GridPoint(r: 1, c: 2)
        let c = GridPoint(r: 2, c: 1)

        #expect(a == b)
        #expect(a != c)
        #expect(Set([a, b, c]).count == 2)
    }

    @Test("负坐标与零坐标合法")
    func coordinatesAllowAnyInt() {
        #expect(GridPoint(r: 0, c: 0) == GridPoint(r: 0, c: 0))
        #expect(GridPoint(r: -1, c: -1) != GridPoint(r: 0, c: 0))
    }

    @Test("成绩记录往返编解码保持一致")
    func scoreRoundTrip() throws {
        let score = LinkGameScore(score: 1200, date: Date(timeIntervalSince1970: 1_700_000_000), difficulty: .normal)
        let data = try JSONEncoder().encode(score)
        let decoded = try JSONDecoder().decode(LinkGameScore.self, from: data)

        #expect(decoded.score == 1200)
        #expect(decoded.difficulty == .normal)
        #expect(abs(decoded.date.timeIntervalSince(score.date)) < 0.001)
    }

    @Test("成绩可被修改")
    func scoreIsMutable() {
        var score = LinkGameScore(score: 0, date: Date(), difficulty: .easy)
        score.score = 999

        #expect(score.score == 999)
    }
}

/// 状态栏网速格式化：单位选择与边界值
@Suite("SpeedFormatter / 网速格式化")
struct SpeedFormatterTests {
    @Test("按量级选择 B / KB / MB / GB 单位")
    func picksUnitByMagnitude() {
        #expect(SpeedFormatter.formatForStatusBar(0) == "0B/s")
        #expect(SpeedFormatter.formatForStatusBar(512) == "512B/s")
        #expect(SpeedFormatter.formatForStatusBar(1024) == "1KB/s")
        #expect(SpeedFormatter.formatForStatusBar(1024 * 1024) == "1.0MB/s")
        #expect(SpeedFormatter.formatForStatusBar(1024.0 * 1024.0 * 1024.0) == "1.0GB/s")
    }

    @Test("GB 保留一位小数，KB 取整")
    func decimalPrecisionDiffersByUnit() {
        #expect(SpeedFormatter.formatForStatusBar(1536) == "2KB/s")
        #expect(SpeedFormatter.formatForStatusBar(1536.0 * 1024.0 * 1024.0) == "1.5GB/s")
        // 2.25 经 %.1f 输出为 2.2（底层为四舍六入五成双，非四舍五入）
        #expect(SpeedFormatter.formatForStatusBar(2.25 * 1024 * 1024) == "2.2MB/s")
    }

    @Test("所有输出均以 /s 结尾且不带空格")
    func outputAlwaysEndsWithPerSecond() {
        for bytes in [0.0, 1, 999, 1024, 1_048_576, 1_073_741_824, 5_000_000_000] {
            let text = SpeedFormatter.formatForStatusBar(bytes)
            #expect(text.hasSuffix("/s"), "\(bytes) 的输出缺少 /s")
            #expect(!text.contains(" "), "\(bytes) 的输出含空格")
        }
    }

    @Test("负值落入 B/s 分支而非对应单位")
    func negativeValuesFallBackToBytes() {
        // 各量级判定用的是 `>= 1`，负数除法结果为负，因此三个分支都不成立，
        // 最终走 `%.0fB/s`。这是当前实现的行为，此处按事实锁定。
        #expect(SpeedFormatter.formatForStatusBar(-1024) == "-1024B/s")
        #expect(SpeedFormatter.formatForStatusBar(-1) == "-1B/s")
        #expect(SpeedFormatter.formatForStatusBar(-1024.0 * 1024.0) == "-1048576B/s")
    }

    @Test("输入越大输出单位越大（单调不降）")
    func unitNeverDecreasesAsValueGrows() {
        func unit(_ text: String) -> Int {
            if text.hasSuffix("GB/s") { return 3 }
            if text.hasSuffix("MB/s") { return 2 }
            if text.hasSuffix("KB/s") { return 1 }
            return 0
        }

        var previous = -1
        var value = 1.0
        while value < 4_000_000_000 {
            let current = unit(SpeedFormatter.formatForStatusBar(value))
            #expect(current >= previous, "值 \(value) 的单位反而变小了")
            previous = current
            value *= 2
        }
    }

    @Test("单段文本宽度随字符数线性增长")
    func widthGrowsWithCharacterCount() {
        let short = SpeedFormatter.estimatedWidth(for: "1KB/s")
        let long = SpeedFormatter.estimatedWidth(for: "1024.5MB/s")

        #expect(long > short)
        #expect(short > 0)
    }

    @Test("相同文本宽度恒定")
    func widthIsDeterministic() {
        let text = "12.3MB/s"

        #expect(SpeedFormatter.estimatedWidth(for: text) == SpeedFormatter.estimatedWidth(for: text))
    }

    @Test("空文本仍有基础宽度（图标余量）")
    func emptyTextHasBaseWidth() {
        #expect(SpeedFormatter.estimatedWidth(for: "") > 0)
    }

    @Test("总宽度包含上下行、间距与边距")
    func totalWidthExceedsSingleSegment() {
        let upload = SpeedFormatter.estimatedTotalWidth(uploadSpeed: 1024, downloadSpeed: 1024 * 1024)

        #expect(upload > 0)
        #expect(upload > SpeedFormatter.estimatedWidth(for: SpeedFormatter.formatForStatusBar(1024)))
    }

    @Test("总宽度随速度文本变长而增大")
    func totalWidthGrowsWithSlowerText() {
        let fast = SpeedFormatter.estimatedTotalWidth(uploadSpeed: 100, downloadSpeed: 100)
        let slow = SpeedFormatter.estimatedTotalWidth(uploadSpeed: 100_000_000, downloadSpeed: 100)

        #expect(slow > fast)
    }
}
