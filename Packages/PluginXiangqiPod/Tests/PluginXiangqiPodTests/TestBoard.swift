import Foundation

@testable import PluginXiangqiPod

/// 测试用棋盘构造辅助。
///
/// ## 为什么必须显式摆好双方将帅
///
/// `XiangqiEngine.legalMoves` 会过滤掉「走完之后本方没有将帅」的走法，
/// 因此一旦测试棋盘缺了某一方的将帅，**该方所有走法都会被清空**，
/// 用例会以「没有走法」收场而看不出真实意图。
/// 同理，将帅同列即为「照面」，会互相构成将军，使对手的相关走法被判非法。
///
/// 因此默认摆位刻意把两将放在**不同列**（黑将 (0,4)、红帅 (9,5)），
/// 且放在棋盘两端，尽量不干扰棋盘中部（col 1...7、row 1...8）的走法断言。
/// 需要自定义将帅位置时用 `make(black:red:)` 显式指定。
enum TestBoard {
    /// 10 行 9 列的空棋盘（不含任何棋子）。
    static func empty() -> XiangqiBoard {
        Array(repeating: Array<XiangqiPiece?>(repeating: nil, count: 9), count: 10)
    }

    /// 默认摆位：黑将 (0,4)、红帅 (9,5)（不同列、不同端）。
    static func withGenerals() -> XiangqiBoard {
        make()
    }

    /// 显式指定双方将帅位置；传 `nil` 表示该侧不放将帅。
    static func make(
        black: (row: Int, col: Int)? = (0, 4),
        red: (row: Int, col: Int)? = (9, 5)
    ) -> XiangqiBoard {
        var board = empty()
        if let black { board[black.row][black.col] = XiangqiPiece(side: .black, kind: .general) }
        if let red { board[red.row][red.col] = XiangqiPiece(side: .red, kind: .general) }
        return board
    }

    // MARK: - 棋子与坐标

    static func piece(_ side: XiangqiSide, _ kind: XiangqiPieceKind) -> XiangqiPiece {
        XiangqiPiece(side: side, kind: kind)
    }

    static func point(_ row: Int, _ col: Int) -> XiangqiPoint {
        XiangqiPoint(row: row, col: col)
    }

    static func move(
        from: (Int, Int),
        to: (Int, Int),
        piece: XiangqiPiece,
        captured: XiangqiPiece? = nil
    ) -> XiangqiMove {
        XiangqiMove(from: point(from.0, from.1), to: point(to.0, to.1), piece: piece, captured: captured)
    }

    /// 取走法的目的点集合，便于断言。
    static func destinations(_ moves: [XiangqiMove]) -> Set<XiangqiPoint> {
        Set(moves.map(\.to))
    }

    /// 取目的点按行优先排序后的数组，便于与字面量数组直接比较。
    static func sortedDestinations(_ moves: [XiangqiMove]) -> [XiangqiPoint] {
        destinations(moves).sorted { ($0.row, $0.col) < ($1.row, $1.col) }
    }
}
