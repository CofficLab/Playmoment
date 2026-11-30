import Foundation

/// 斗兽棋规则引擎：走子生成、吃子判定与胜负状态。
///
/// 规则要点：
/// - 大吃小（象 8 > 狮 7 > 虎 6 > 豹 5 > 狼 4 > 狗 3 > 猫 2 > 鼠 1），同级不能互吃。
/// - 鼠可吃象，象不能吃鼠。
/// - 只有鼠能下水；水中的鼠与岸上的棋子不能互吃。
/// - 狮、虎可横向或纵向跳过河界，落点须为陆地；河界水路上有任一只鼠时不能跳。
/// - 进入对方陷阱的棋子可被对方任意棋子吃掉。
/// - 不能进入自己的兽穴；进入对方兽穴即获胜。
/// - 对方无子或轮走时无棋可走，同样判负。
enum JungleChessEngine {
    static let rows = JungleBoardMetrics.rows
    static let cols = JungleBoardMetrics.cols

    private static let blueTraps: Set<JungleSquare> = [
        JungleSquare(row: 0, col: 2),
        JungleSquare(row: 0, col: 4),
        JungleSquare(row: 1, col: 3),
    ]

    private static let redTraps: Set<JungleSquare> = [
        JungleSquare(row: 8, col: 2),
        JungleSquare(row: 8, col: 4),
        JungleSquare(row: 7, col: 3),
    ]

    private static let blueDen = JungleSquare(row: 0, col: 3)
    private static let redDen = JungleSquare(row: 8, col: 3)

    private static let directions: [(row: Int, col: Int)] = [
        (-1, 0), (1, 0), (0, -1), (0, 1),
    ]

    // MARK: - Board

    static func emptyBoard() -> JungleChessBoard {
        Array(
            repeating: Array(repeating: nil, count: cols),
            count: rows
        )
    }

    static func initialBoard() -> JungleChessBoard {
        var board = emptyBoard()
        let blue: [(row: Int, col: Int, kind: JunglePieceKind)] = [
            (0, 0, .lion), (0, 6, .tiger),
            (1, 1, .dog), (1, 5, .cat),
            (2, 0, .rat), (2, 2, .leopard), (2, 4, .wolf), (2, 6, .elephant),
        ]
        let red: [(row: Int, col: Int, kind: JunglePieceKind)] = [
            (6, 0, .elephant), (6, 2, .wolf), (6, 4, .leopard), (6, 6, .rat),
            (7, 1, .cat), (7, 5, .dog),
            (8, 0, .tiger), (8, 6, .lion),
        ]
        for (row, col, kind) in blue {
            board[row][col] = JunglePiece(side: .blue, kind: kind)
        }
        for (row, col, kind) in red {
            board[row][col] = JunglePiece(side: .red, kind: kind)
        }
        return board
    }

    static func terrain(at square: JungleSquare) -> JungleTerrain {
        if square == blueDen { return .den(owner: .blue) }
        if square == redDen { return .den(owner: .red) }
        if blueTraps.contains(square) { return .trap(owner: .blue) }
        if redTraps.contains(square) { return .trap(owner: .red) }
        if isWater(square) { return .water }
        return .land
    }

    static func isWater(_ square: JungleSquare) -> Bool {
        (3...5).contains(square.row) && [1, 2, 4, 5].contains(square.col)
    }

    // MARK: - Moves

    static func legalMoves(on board: JungleChessBoard, side: JungleSide) -> [JungleMove] {
        var moves: [JungleMove] = []
        for row in 0..<rows {
            for col in 0..<cols {
                guard let piece = board[row][col], piece.side == side else { continue }
                moves += legalMoves(
                    from: JungleSquare(row: row, col: col),
                    piece: piece,
                    on: board
                )
            }
        }
        return moves
    }

    static func legalMoves(
        from square: JungleSquare,
        on board: JungleChessBoard,
        side: JungleSide
    ) -> [JungleMove] {
        guard isInside(square),
              let piece = board[square.row][square.col],
              piece.side == side else { return [] }
        return legalMoves(from: square, piece: piece, on: board)
    }

    private static func legalMoves(
        from square: JungleSquare,
        piece: JunglePiece,
        on board: JungleChessBoard
    ) -> [JungleMove] {
        var moves: [JungleMove] = []
        for direction in directions {
            let target = JungleSquare(
                row: square.row + direction.row,
                col: square.col + direction.col
            )
            if let move = stepMove(from: square, to: target, piece: piece, on: board) {
                moves.append(move)
            }
        }

        if piece.kind == .lion || piece.kind == .tiger {
            for direction in directions {
                if let move = jumpMove(
                    from: square,
                    direction: direction,
                    piece: piece,
                    on: board
                ) {
                    moves.append(move)
                }
            }
        }
        return moves
    }

    private static func stepMove(
        from square: JungleSquare,
        to target: JungleSquare,
        piece: JunglePiece,
        on board: JungleChessBoard
    ) -> JungleMove? {
        guard isInside(target) else { return nil }
        guard isEnterableByStep(target, piece: piece) else { return nil }

        if let occupant = board[target.row][target.col] {
            guard canCapture(attacker: piece, at: square, defender: occupant, at: target) else {
                return nil
            }
            return JungleMove(from: square, to: target, piece: piece, captured: occupant)
        }
        return JungleMove(from: square, to: target, piece: piece, captured: nil)
    }

    private static func jumpMove(
        from square: JungleSquare,
        direction: (row: Int, col: Int),
        piece: JunglePiece,
        on board: JungleChessBoard
    ) -> JungleMove? {
        var row = square.row + direction.row
        var col = square.col + direction.col
        var crossedWater = 0

        while isInside(JungleSquare(row: row, col: col)),
              isWater(JungleSquare(row: row, col: col)) {
            // 水路中只要有鼠（任何一方），跳跃即被拦截。
            if board[row][col] != nil { return nil }
            crossedWater += 1
            row += direction.row
            col += direction.col
        }

        guard crossedWater > 0 else { return nil }
        let landing = JungleSquare(row: row, col: col)
        guard isInside(landing) else { return nil }
        if case .den(let owner) = terrain(at: landing), owner == piece.side {
            return nil
        }

        if let occupant = board[landing.row][landing.col] {
            guard canCapture(
                attacker: piece,
                at: square,
                defender: occupant,
                at: landing
            ) else { return nil }
            return JungleMove(
                from: square,
                to: landing,
                piece: piece,
                captured: occupant,
                isJump: true
            )
        }
        return JungleMove(
            from: square,
            to: landing,
            piece: piece,
            captured: nil,
            isJump: true
        )
    }

    private static func isEnterableByStep(_ square: JungleSquare, piece: JunglePiece) -> Bool {
        if case .den(let owner) = terrain(at: square), owner == piece.side {
            return false
        }
        if isWater(square), piece.kind != .rat {
            return false
        }
        return true
    }

    // MARK: - Capture

    static func canCapture(
        attacker: JunglePiece,
        at source: JungleSquare,
        defender: JunglePiece,
        at target: JungleSquare
    ) -> Bool {
        guard attacker.side != defender.side else { return false }
        // 水中与岸上的棋子不能互吃（鼠下水后也吃不到岸上，岸上也吃不到它）。
        if isWater(source) != isWater(target) { return false }
        // 敌方棋子站在我方陷阱里，等级归零，任意己方棋子可吃。
        if case .trap(let owner) = terrain(at: target), owner == attacker.side {
            return true
        }
        if attacker.kind == .rat, defender.kind == .elephant { return true }
        if attacker.kind == .elephant, defender.kind == .rat { return false }
        return attacker.kind.rank > defender.kind.rank
    }

    // MARK: - Apply & Status

    static func apply(_ move: JungleMove, on board: JungleChessBoard) -> JungleChessBoard {
        var next = board
        next[move.from.row][move.from.col] = nil
        next[move.to.row][move.to.col] = move.piece
        return next
    }

    static func status(on board: JungleChessBoard, sideToMove: JungleSide) -> JungleChessStatus {
        let opponent = sideToMove.opponent
        // 对方棋子已进入本方兽穴。
        for row in 0..<rows {
            for col in 0..<cols {
                let square = JungleSquare(row: row, col: col)
                if case .den(let owner) = terrain(at: square),
                   owner == sideToMove,
                   board[row][col]?.side == opponent {
                    return .win(opponent)
                }
            }
        }

        var hasPiece = false
        for row in 0..<rows {
            for col in 0..<cols where board[row][col]?.side == sideToMove {
                hasPiece = true
                break
            }
        }
        if !hasPiece { return .win(opponent) }

        if legalMoves(on: board, side: sideToMove).isEmpty {
            return .win(opponent)
        }
        return .playing
    }

    static func pieceCount(of side: JungleSide, on board: JungleChessBoard) -> Int {
        board.flatMap { $0 }.compactMap { $0 }.filter { $0.side == side }.count
    }

    private static func isInside(_ square: JungleSquare) -> Bool {
        (0..<rows).contains(square.row) && (0..<cols).contains(square.col)
    }
}