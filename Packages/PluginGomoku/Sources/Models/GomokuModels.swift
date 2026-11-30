import Foundation

// MARK: - 棋子

/// 五子棋棋子颜色。
enum GomokuStone: String, Codable, CaseIterable, Identifiable {
    case black
    case white

    var id: String { rawValue }

    /// 对手棋子颜色。
    var opponent: GomokuStone { self == .black ? .white : .black }

    /// 展示名。
    var title: String { self == .black ? "黑方" : "白方" }
}

// MARK: - 对局模式

enum GomokuMode: String, Codable, CaseIterable, Identifiable {
    case humanVsAI
    case humanVsHuman
    case aiVsAI

    var id: String { rawValue }

    var title: String {
        switch self {
        case .humanVsAI: "人机"
        case .humanVsHuman: "双人"
        case .aiVsAI: "电脑"
        }
    }
}

// MARK: - AI 等级

enum GomokuAILevel: String, Codable, CaseIterable, Identifiable {
    case casual
    case balanced
    case expert

    var id: String { rawValue }

    var title: String {
        switch self {
        case .casual: "轻松"
        case .balanced: "均衡"
        case .expert: "专家"
        }
    }
}

// MARK: - 对局状态

enum GomokuStatus: String, Codable {
    case playing
    case blackWin
    case whiteWin
    case draw
}

// MARK: - 落子

struct GomokuMove: Hashable, Codable, Identifiable {
    let row: Int
    let col: Int
    let stone: GomokuStone
    /// 第几步（从 1 开始）。
    let index: Int

    var id: String { "\(index)-\(row)-\(col)" }

    var notation: String {
        let letters = Array("ABCDEFGHIJKLMNO")
        return "\(letters[col])\(row + 1)"
    }
}

// MARK: - 棋盘

/// 15×15 棋盘，nil 表示空点。
typealias GomokuBoard = [[GomokuStone?]]
