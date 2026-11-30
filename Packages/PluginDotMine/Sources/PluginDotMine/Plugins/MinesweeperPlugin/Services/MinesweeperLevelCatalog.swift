import Foundation

struct MinesweeperLevelDefinition: Equatable {
    enum Kind: String {
        case tutorial
        case beginner
        case observation
        case flagging
        case reasoning
        case parentChallenge
        case freePractice
        case dailyPuzzle
    }

    let id: String
    let chapterID: String
    let title: String
    let kind: Kind
    let ageBand: String
    let targetMinutes: ClosedRange<Int>
    let isSkippable: Bool
    let rows: Int
    let cols: Int
    let surprisePoints: Int
    let guidance: String
}

struct MinesweeperLevelPlayPlan: Equatable {
    let levelID: String
    let title: String
    let kind: MinesweeperLevelDefinition.Kind
    let rows: Int
    let cols: Int
    let surprisePoints: Int
    let isSkippable: Bool
    let guidance: String

    var isOfflinePlayable: Bool {
        rows > 0 && cols > 0 && surprisePoints > 0 && surprisePoints < rows * cols
    }
}

enum MinesweeperLevelCatalog {
    static let firstChapterID = "chapter-1"

    static let firstChapter: [MinesweeperLevelDefinition] = [
        level("grass-001-open-safe-tile", "认识草地方块", .tutorial, "5-6", 5, 5, 2, "轻点一块草地，第一步一定安全。"),
        level("grass-002-number-friend", "认识数字朋友", .tutorial, "5-6", 5, 5, 3, "数字表示周围有几个惊喜点。"),
        level("grass-003-place-flag", "学会插小旗", .tutorial, "5-6", 5, 5, 3, "长按或 Shift 加点击，可以给确定的位置插旗。"),
        level("grass-004-open-zero-field", "打开一大片安全草地", .tutorial, "5-6", 6, 6, 4, "从 0 的旁边开始观察，会打开更多安全草地。"),
        level("shallow-005-one-two", "只看 1 和 2", .beginner, "5-6", 6, 6, 4, "低密度棋盘，先练习 1 和 2。"),
        level("rainbow-006-two-numbers", "两个数字一起看", .observation, "7-9", 7, 7, 6, "比较两个数字旁边的小旗和草地。"),
        level("rainbow-007-certain-flag", "找到确定的小旗", .flagging, "7-9", 7, 7, 7, "只给确定的惊喜点插旗，不猜。"),
        level("moon-008-flag-then-open", "先插旗再打开", .reasoning, "7-9", 8, 8, 8, "先配齐小旗，再打开确定安全格。"),
        level("cart-009-parent-talk", "亲子说一说", .parentChallenge, "family", 8, 8, 8, "成人和儿童轮流说出自己的判断。"),
        level("cart-010-free-practice", "自由练习", .freePractice, "5-9", 8, 8, 8, "无星级压力，像经典棋盘一样慢慢练习。"),
    ]

    static var allLevels: [MinesweeperLevelDefinition] {
        firstChapter + puzzleBank
    }

    static var firstChapterPlayPlans: [MinesweeperLevelPlayPlan] {
        firstChapter.map(playPlan(for:))
    }

    static var freePracticePlan: MinesweeperLevelPlayPlan {
        guard let freePractice = firstChapter.first(where: { $0.kind == .freePractice }) else {
            return playPlan(for: firstChapter[0])
        }
        return playPlan(for: freePractice)
    }

    static func dailyPuzzle(for dayIndex: Int) -> MinesweeperLevelDefinition {
        let candidates = allLevels.filter { $0.kind != .parentChallenge && $0.kind != .freePractice }
        let index = abs(dayIndex) % candidates.count
        let base = candidates[index]
        return MinesweeperLevelDefinition(
            id: "daily-\(base.id)",
            chapterID: "daily-local",
            title: "今日本地谜题：\(base.title)",
            kind: .dailyPuzzle,
            ageBand: base.ageBand,
            targetMinutes: base.targetMinutes,
            isSkippable: true,
            rows: base.rows,
            cols: base.cols,
            surprisePoints: base.surprisePoints,
            guidance: base.guidance
        )
    }

    static func dailyPlayPlan(for dayIndex: Int) -> MinesweeperLevelPlayPlan {
        playPlan(for: dailyPuzzle(for: dayIndex))
    }

    static func playPlan(levelID: String) -> MinesweeperLevelPlayPlan? {
        allLevels.first { $0.id == levelID }.map(playPlan(for:))
    }

    private static var puzzleBank: [MinesweeperLevelDefinition] {
        (11...60).map { index in
            let chapter = ((index - 1) / 10) + 1
            let kind = generatedKind(for: index)
            let ageBand = index % 3 == 0 ? "5-6" : "7-9"
            let size = generatedSize(for: kind, index: index)
            let area = generatedArea(for: index)
            let id = "\(area.id)-\(String(format: "%03d", index))-\(kind.rawValue)"
            return MinesweeperLevelDefinition(
                id: id,
                chapterID: "chapter-\(chapter)",
                title: "\(area.title) \(index)",
                kind: kind,
                ageBand: ageBand,
                targetMinutes: 1...3,
                isSkippable: true,
                rows: size.rows,
                cols: size.cols,
                surprisePoints: size.surprisePoints,
                guidance: generatedGuidance(for: kind)
            )
        }
    }

    private static func generatedKind(for index: Int) -> MinesweeperLevelDefinition.Kind {
        switch index % 5 {
        case 0: return .beginner
        case 1: return .observation
        case 2: return .flagging
        case 3: return .reasoning
        default: return .dailyPuzzle
        }
    }

    private static func generatedArea(for index: Int) -> (id: String, title: String) {
        switch index % 5 {
        case 0: return ("grass", "星星草地")
        case 1: return ("shallow", "泡泡浅矿")
        case 2: return ("rainbow", "彩虹矿脉")
        case 3: return ("moon", "月光洞口")
        default: return ("cart", "星光矿车站")
        }
    }

    private static func generatedSize(
        for kind: MinesweeperLevelDefinition.Kind,
        index: Int
    ) -> (rows: Int, cols: Int, surprisePoints: Int) {
        switch kind {
        case .beginner, .dailyPuzzle:
            return (6, 6, 4 + index % 2)
        case .observation, .flagging:
            return (7, 7, 6 + index % 3)
        case .reasoning:
            return (8, 8, 8 + index % 4)
        case .tutorial, .parentChallenge, .freePractice:
            return (8, 8, 8)
        }
    }

    private static func generatedGuidance(for kind: MinesweeperLevelDefinition.Kind) -> String {
        switch kind {
        case .beginner:
            return "先看 1 和 2，打开确定安全的草地。"
        case .observation:
            return "比较两个数字朋友，找出共同确定的安全格。"
        case .flagging:
            return "只给确定的惊喜点插旗，不猜。"
        case .reasoning:
            return "先配齐小旗，再打开确定安全格。"
        case .dailyPuzzle:
            return "本地谜题每天换一个，慢慢观察。"
        case .tutorial:
            return "跟着彩虹测量员认识新规则。"
        case .parentChallenge:
            return "成人和儿童轮流说出判断。"
        case .freePractice:
            return "无星级压力，慢慢练习。"
        }
    }

    private static func playPlan(for level: MinesweeperLevelDefinition) -> MinesweeperLevelPlayPlan {
        MinesweeperLevelPlayPlan(
            levelID: level.id,
            title: level.title,
            kind: level.kind,
            rows: level.rows,
            cols: level.cols,
            surprisePoints: level.surprisePoints,
            isSkippable: level.isSkippable,
            guidance: level.guidance
        )
    }

    private static func level(
        _ id: String,
        _ title: String,
        _ kind: MinesweeperLevelDefinition.Kind,
        _ ageBand: String,
        _ rows: Int,
        _ cols: Int,
        _ surprisePoints: Int,
        _ guidance: String
    ) -> MinesweeperLevelDefinition {
        MinesweeperLevelDefinition(
            id: id,
            chapterID: firstChapterID,
            title: title,
            kind: kind,
            ageBand: ageBand,
            targetMinutes: 1...3,
            isSkippable: true,
            rows: rows,
            cols: cols,
            surprisePoints: surprisePoints,
            guidance: guidance
        )
    }
}
