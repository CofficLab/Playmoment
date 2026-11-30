import Foundation

/// 五子棋规则引擎：落子合法性、胜负判断与 AI 选点。
///
/// 纯逻辑、无 UI 依赖；`GomokuViewModel` 与测试均可复用。
enum GomokuEngine {
    static let boardSize = 15

    // MARK: - 棋盘

    static func initialBoard() -> GomokuBoard {
        Array(repeating: Array<GomokuStone?>(repeating: nil, count: boardSize), count: boardSize)
    }

    static func isInside(_ row: Int, _ col: Int) -> Bool {
        (0..<boardSize).contains(row) && (0..<boardSize).contains(col)
    }

    static func isEmpty(row: Int, col: Int, on board: GomokuBoard) -> Bool {
        board[row][col] == nil
    }

    static func isBoardFull(_ board: GomokuBoard) -> Bool {
        board.allSatisfy { row in row.allSatisfy { $0 != nil } }
    }

    // MARK: - 状态判断

    /// 落子后检查对局状态。
    ///
    /// - Parameters:
    ///   - board: 已落子后的棋盘。
    ///   - lastMove: 最近一次落子；nil 表示尚未落子。
    static func status(on board: GomokuBoard, lastMove: GomokuMove?) -> GomokuStatus {
        guard let lastMove else { return .playing }
        if hasFive(on: board, from: lastMove.row, col: lastMove.col, stone: lastMove.stone) {
            return lastMove.stone == .black ? .blackWin : .whiteWin
        }
        return isBoardFull(board) ? .draw : .playing
    }

    /// 从指定点沿 4 个方向统计连续同色棋子数是否 >= 5。
    private static func hasFive(on board: GomokuBoard, from row: Int, col: Int, stone: GomokuStone) -> Bool {
        let directions: [(Int, Int)] = [(0, 1), (1, 0), (1, 1), (1, -1)]
        for (dr, dc) in directions {
            var count = 1
            var r = row + dr
            var c = col + dc
            while isInside(r, c), board[r][c] == stone {
                count += 1
                r += dr
                c += dc
            }
            r = row - dr
            c = col - dc
            while isInside(r, c), board[r][c] == stone {
                count += 1
                r -= dr
                c -= dc
            }
            if count >= 5 { return true }
        }
        return false
    }

    // MARK: - AI

    /// 为指定方选一个落点。
    ///
    /// - Parameters:
    ///   - board: 当前棋盘。
    ///   - stone: 行棋方。
    ///   - level: AI 等级；casual 随机、balanced 只看本方、expert 攻防结合。
    /// - Returns: 落点 (row, col)；无合法点时返回 nil。
    static func chooseMove(on board: GomokuBoard, stone: GomokuStone, level: GomokuAILevel) -> (row: Int, col: Int)? {
        let candidates = candidateMoves(on: board)
        guard !candidates.isEmpty else { return nil }

        switch level {
        case .casual:
            return candidates.randomElement()
        case .balanced:
            return candidates.max {
                evaluate(on: board, stone: stone, move: $0) < evaluate(on: board, stone: stone, move: $1)
            }
        case .expert:
            return candidates.max { lhs, rhs in
                let left = evaluate(on: board, stone: stone, move: lhs)
                    + evaluate(on: board, stone: stone.opponent, move: lhs) / 2
                let right = evaluate(on: board, stone: stone, move: rhs)
                    + evaluate(on: board, stone: stone.opponent, move: rhs) / 2
                return left < right
            }
        }
    }

    /// 候选落点：只考虑邻格有子的空点；空棋盘时返回中心。
    private static func candidateMoves(on board: GomokuBoard) -> [(Int, Int)] {
        var hasStone = false
        var candidates: [(Int, Int)] = []
        for r in 0..<boardSize {
            for c in 0..<boardSize {
                if board[r][c] != nil {
                    hasStone = true
                    continue
                }
                if hasNeighbor(r, c, on: board) {
                    candidates.append((r, c))
                }
            }
        }
        if !hasStone {
            return [(boardSize / 2, boardSize / 2)]
        }
        return candidates
    }

    private static func hasNeighbor(_ row: Int, _ col: Int, on board: GomokuBoard, distance: Int = 2) -> Bool {
        for dr in -distance...distance {
            for dc in -distance...distance {
                if dr == 0 && dc == 0 { continue }
                let r = row + dr
                let c = col + dc
                if isInside(r, c), board[r][c] != nil { return true }
            }
        }
        return false
    }

    /// 落子在 (row, col) 后，`stone` 方的连子评分（4 方向之和）。
    static func evaluate(on board: GomokuBoard, stone: GomokuStone, move: (row: Int, col: Int)) -> Int {
        var next = board
        next[move.row][move.col] = stone
        let directions: [(Int, Int)] = [(0, 1), (1, 0), (1, 1), (1, -1)]
        var total = 0
        for (dr, dc) in directions {
            let info = lineInfo(on: next, row: move.row, col: move.col, stone: stone, dr: dr, dc: dc)
            total += shapeScore(count: info.count, openEnds: info.openEnds)
        }
        return total
    }

    /// 统计某方向从落子点延伸的连子数与开放端数。
    private static func lineInfo(
        on board: GomokuBoard,
        row: Int,
        col: Int,
        stone: GomokuStone,
        dr: Int,
        dc: Int
    ) -> (count: Int, openEnds: Int) {
        var count = 1
        var openEnds = 0

        var r = row + dr
        var c = col + dc
        while isInside(r, c), board[r][c] == stone {
            count += 1
            r += dr
            c += dc
        }
        if isInside(r, c), board[r][c] == nil { openEnds += 1 }

        r = row - dr
        c = col - dc
        while isInside(r, c), board[r][c] == stone {
            count += 1
            r -= dr
            c -= dc
        }
        if isInside(r, c), board[r][c] == nil { openEnds += 1 }

        return (count, openEnds)
    }

    /// 连子 + 开放度 → 分值。
    private static func shapeScore(count: Int, openEnds: Int) -> Int {
        switch (count, openEnds) {
        case (5, _): 1_000_000
        case (4, 2): 100_000
        case (4, 1): 10_000
        case (3, 2): 5_000
        case (3, 1): 500
        case (2, 2): 200
        case (2, 1): 20
        case (1, 2): 10
        default: 0
        }
    }
}
