import Foundation

/// 斗兽棋棋盘尺寸：9 行 × 7 列。
enum JungleBoardMetrics {
    static let rows = 9
    static let cols = 7
}

enum JungleSide: String, Codable, CaseIterable, Identifiable, Sendable {
    case red
    case blue

    var id: String { rawValue }

    var opponent: JungleSide { self == .red ? .blue : .red }

    var title: String { self == .red ? "红方" : "蓝方" }
}

/// 八种兽，等级从高到低：象 > 狮 > 虎 > 豹 > 狼 > 狗 > 猫 > 鼠。
enum JunglePieceKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case elephant
    case lion
    case tiger
    case leopard
    case wolf
    case dog
    case cat
    case rat

    var id: String { rawValue }

    var title: String {
        switch self {
        case .elephant: "象"
        case .lion: "狮"
        case .tiger: "虎"
        case .leopard: "豹"
        case .wolf: "狼"
        case .dog: "狗"
        case .cat: "猫"
        case .rat: "鼠"
        }
    }

    var rank: Int {
        switch self {
        case .elephant: 8
        case .lion: 7
        case .tiger: 6
        case .leopard: 5
        case .wolf: 4
        case .dog: 3
        case .cat: 2
        case .rat: 1
        }
    }
}

struct JunglePiece: Hashable, Codable, Sendable {
    let side: JungleSide
    let kind: JunglePieceKind
}

struct JungleSquare: Hashable, Codable, Sendable {
    let row: Int
    let col: Int

    /// 坐标记号：列 A–G，行从下往上 1–9。
    var coordinate: String {
        let files = Array("ABCDEFG")
        return "\(files[col])\(JungleBoardMetrics.rows - row)"
    }
}

struct JungleMove: Hashable, Codable, Identifiable, Sendable {
    let from: JungleSquare
    let to: JungleSquare
    let piece: JunglePiece
    let captured: JunglePiece?
    var isJump = false

    var id: String {
        "\(piece.side.rawValue)-\(from.row)-\(from.col)-\(to.row)-\(to.col)-\(isJump)"
    }

    var notation: String {
        let action = captured == nil ? "→" : "×"
        let jump = isJump ? " 跳" : ""
        return "\(piece.kind.title) \(from.coordinate)\(action)\(to.coordinate)\(jump)"
    }
}

enum JungleTerrain: Equatable, Sendable {
    case land
    case water
    case trap(owner: JungleSide)
    case den(owner: JungleSide)
}

enum JungleChessStatus: Equatable, Sendable {
    case playing
    case win(JungleSide)
}

typealias JungleChessBoard = [[JunglePiece?]]