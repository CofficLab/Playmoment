import Foundation

enum XiangqiEngine {
    static func initialBoard() -> XiangqiBoard {
        var board = Array(repeating: Array<XiangqiPiece?>(repeating: nil, count: 9), count: 10)
        let back: [XiangqiPieceKind] = [.rook, .horse, .elephant, .advisor, .general, .advisor, .elephant, .horse, .rook]
        for col in 0..<9 {
            board[0][col] = XiangqiPiece(side: .black, kind: back[col])
            board[9][col] = XiangqiPiece(side: .red, kind: back[col])
        }
        board[2][1] = XiangqiPiece(side: .black, kind: .cannon)
        board[2][7] = XiangqiPiece(side: .black, kind: .cannon)
        board[7][1] = XiangqiPiece(side: .red, kind: .cannon)
        board[7][7] = XiangqiPiece(side: .red, kind: .cannon)
        for col in stride(from: 0, through: 8, by: 2) {
            board[3][col] = XiangqiPiece(side: .black, kind: .soldier)
            board[6][col] = XiangqiPiece(side: .red, kind: .soldier)
        }
        return board
    }

    static func legalMoves(on board: XiangqiBoard, side: XiangqiSide) -> [XiangqiMove] {
        guard isValidBoard(board) else { return [] }
        return pseudoMoves(on: board, side: side).filter { move in
            let next = apply(move, on: board)
            return hasGeneral(side, on: next) && !isGeneralInCheck(side, on: next)
        }
    }

    static func legalMoves(
        on board: XiangqiBoard,
        side: XiangqiSide,
        history: [XiangqiMove],
        startingBoard: XiangqiBoard = initialBoard()
    ) -> [XiangqiMove] {
        legalMoves(on: board, side: side).filter {
            repetitionViolation(for: $0, on: board, history: history, startingBoard: startingBoard) == nil
        }
    }

    static func legalMoves(from point: XiangqiPoint, on board: XiangqiBoard, side: XiangqiSide) -> [XiangqiMove] {
        guard isInside(point), isValidBoard(board) else { return [] }
        return legalMoves(on: board, side: side).filter { $0.from == point }
    }

    static func legalMoves(
        from point: XiangqiPoint,
        on board: XiangqiBoard,
        side: XiangqiSide,
        history: [XiangqiMove],
        startingBoard: XiangqiBoard = initialBoard()
    ) -> [XiangqiMove] {
        guard isInside(point), isValidBoard(board) else { return [] }
        return legalMoves(on: board, side: side, history: history, startingBoard: startingBoard).filter { $0.from == point }
    }

    static func apply(_ move: XiangqiMove, on board: XiangqiBoard) -> XiangqiBoard {
        guard isValidBoard(board), isInside(move.from), isInside(move.to) else { return board }
        var next = board
        next[move.from.row][move.from.col] = nil
        next[move.to.row][move.to.col] = move.piece
        return next
    }

    static func status(on board: XiangqiBoard, sideToMove: XiangqiSide) -> XiangqiStatus {
        guard isValidBoard(board) else { return .stalemate }
        if !hasGeneral(sideToMove, on: board) { return .won }
        if !hasGeneral(sideToMove.opponent, on: board) { return .won }
        if legalMoves(on: board, side: sideToMove).isEmpty { return isGeneralInCheck(sideToMove, on: board) ? .won : .stalemate }
        return .playing
    }

    static func status(on board: XiangqiBoard, sideToMove: XiangqiSide, history: [XiangqiMove]) -> XiangqiStatus {
        guard isValidBoard(board) else { return .stalemate }
        if !hasGeneral(sideToMove, on: board) { return .won }
        if !hasGeneral(sideToMove.opponent, on: board) { return .won }
        if legalMoves(on: board, side: sideToMove, history: history).isEmpty {
            return isGeneralInCheck(sideToMove, on: board) ? .won : .stalemate
        }
        return .playing
    }

    static func chooseMove(on board: XiangqiBoard, side: XiangqiSide, level: XiangqiAILevel, history: [XiangqiMove] = []) -> XiangqiMove? {
        XiangqiAISearch.chooseMove(
            on: board,
            side: side,
            level: level,
            history: history,
            maxDepth: searchDepth(for: level, extended: false),
            timeLimitMilliseconds: nil
        )
    }

    static func chooseMoveAsync(
        on board: XiangqiBoard,
        side: XiangqiSide,
        level: XiangqiAILevel,
        history: [XiangqiMove] = [],
        maxDecisionMilliseconds: Int
    ) async -> XiangqiMove? {
        let searchTask = Task.detached(priority: .userInitiated) {
            XiangqiAISearch.chooseMove(
                on: board,
                side: side,
                level: level,
                history: history,
                maxDepth: searchDepth(for: level, extended: true),
                timeLimitMilliseconds: maxDecisionMilliseconds
            )
        }
        return await withTaskCancellationHandler {
            await searchTask.value
        } onCancel: {
            searchTask.cancel()
        }
    }

    private static func searchDepth(for level: XiangqiAILevel, extended: Bool) -> Int {
        switch level {
        case .casual: 2
        case .balanced: extended ? 6 : 2
        case .expert: extended ? 10 : 2
        }
    }

    static func repetitionViolation(
        for move: XiangqiMove,
        on board: XiangqiBoard,
        history: [XiangqiMove],
        startingBoard: XiangqiBoard = initialBoard()
    ) -> XiangqiRepetitionViolation? {
        guard isValidBoard(board), isValidBoard(startingBoard), isInside(move.from), isInside(move.to) else { return nil }
        let next = apply(move, on: board)
        let sideToMove = move.piece.side.opponent
        let repeatedPositionCount = positionKeys(startingBoard: startingBoard, history: history)
            .filter { $0 == positionKey(for: next, sideToMove: sideToMove) }
            .count + 1
        guard repeatedPositionCount >= 3 else { return nil }

        if isGeneralInCheck(sideToMove, on: next) {
            return XiangqiRepetitionViolation(side: move.piece.side, kind: .longCheck, repeatedPositionCount: repeatedPositionCount)
        }
        let chasedPieces = captureTargets(from: move.to, piece: move.piece, on: next)
            .compactMap(\.captured)
            .filter { $0.side == sideToMove && $0.kind != .general }
        if !chasedPieces.isEmpty {
            return XiangqiRepetitionViolation(side: move.piece.side, kind: .longChase, repeatedPositionCount: repeatedPositionCount)
        }
        return nil
    }

    static func pseudoMoves(on board: XiangqiBoard, side: XiangqiSide) -> [XiangqiMove] {
        var moves: [XiangqiMove] = []
        for row in 0..<10 {
            for col in 0..<9 {
                guard let piece = board[row][col], piece.side == side else { continue }
                moves += pieceMoves(from: XiangqiPoint(row: row, col: col), piece: piece, on: board)
            }
        }
        return moves
    }

    private static func pieceMoves(from point: XiangqiPoint, piece: XiangqiPiece, on board: XiangqiBoard) -> [XiangqiMove] {
        switch piece.kind {
        case .general: generalMoves(from: point, piece: piece, on: board)
        case .advisor: stepMoves(from: point, piece: piece, on: board, deltas: [(-1, -1), (-1, 1), (1, -1), (1, 1)]).filter { inPalace($0.to, side: piece.side) }
        case .elephant: elephantMoves(from: point, piece: piece, on: board)
        case .horse: horseMoves(from: point, piece: piece, on: board)
        case .rook: lineMoves(from: point, piece: piece, on: board, deltas: [(-1, 0), (1, 0), (0, -1), (0, 1)], cannon: false)
        case .cannon: lineMoves(from: point, piece: piece, on: board, deltas: [(-1, 0), (1, 0), (0, -1), (0, 1)], cannon: true)
        case .soldier: soldierMoves(from: point, piece: piece, on: board)
        }
    }

    private static func generalMoves(from point: XiangqiPoint, piece: XiangqiPiece, on board: XiangqiBoard) -> [XiangqiMove] {
        var moves = stepMoves(from: point, piece: piece, on: board, deltas: [(-1, 0), (1, 0), (0, -1), (0, 1)]).filter { inPalace($0.to, side: piece.side) }
        var row = point.row + (piece.side == .red ? -1 : 1)
        while isInside(XiangqiPoint(row: row, col: point.col)) {
            if let target = board[row][point.col] {
                if target.kind == .general && target.side != piece.side {
                    moves.append(XiangqiMove(from: point, to: XiangqiPoint(row: row, col: point.col), piece: piece, captured: target))
                }
                break
            }
            row += piece.side == .red ? -1 : 1
        }
        return moves
    }

    private static func elephantMoves(from point: XiangqiPoint, piece: XiangqiPiece, on board: XiangqiBoard) -> [XiangqiMove] {
        [(-2, -2), (-2, 2), (2, -2), (2, 2)].compactMap { delta in
            let eye = XiangqiPoint(row: point.row + delta.0 / 2, col: point.col + delta.1 / 2)
            let to = XiangqiPoint(row: point.row + delta.0, col: point.col + delta.1)
            guard isInside(to), board[eye.row][eye.col] == nil, !crossedRiver(to, side: piece.side), board[to.row][to.col]?.side != piece.side else { return nil }
            return XiangqiMove(from: point, to: to, piece: piece, captured: board[to.row][to.col])
        }
    }

    private static func horseMoves(from point: XiangqiPoint, piece: XiangqiPiece, on board: XiangqiBoard) -> [XiangqiMove] {
        let specs = [(-2, -1, -1, 0), (-2, 1, -1, 0), (2, -1, 1, 0), (2, 1, 1, 0), (-1, -2, 0, -1), (1, -2, 0, -1), (-1, 2, 0, 1), (1, 2, 0, 1)]
        return specs.compactMap { dr, dc, br, bc in
            let block = XiangqiPoint(row: point.row + br, col: point.col + bc)
            let to = XiangqiPoint(row: point.row + dr, col: point.col + dc)
            guard isInside(to), board[block.row][block.col] == nil, board[to.row][to.col]?.side != piece.side else { return nil }
            return XiangqiMove(from: point, to: to, piece: piece, captured: board[to.row][to.col])
        }
    }

    private static func soldierMoves(from point: XiangqiPoint, piece: XiangqiPiece, on board: XiangqiBoard) -> [XiangqiMove] {
        var deltas = [(piece.side == .red ? -1 : 1, 0)]
        if crossedRiver(point, side: piece.side) {
            deltas += [(0, -1), (0, 1)]
        }
        return stepMoves(from: point, piece: piece, on: board, deltas: deltas)
    }

    private static func stepMoves(from point: XiangqiPoint, piece: XiangqiPiece, on board: XiangqiBoard, deltas: [(Int, Int)]) -> [XiangqiMove] {
        deltas.compactMap { delta in
            let to = XiangqiPoint(row: point.row + delta.0, col: point.col + delta.1)
            guard isInside(to), board[to.row][to.col]?.side != piece.side else { return nil }
            return XiangqiMove(from: point, to: to, piece: piece, captured: board[to.row][to.col])
        }
    }

    private static func lineMoves(from point: XiangqiPoint, piece: XiangqiPiece, on board: XiangqiBoard, deltas: [(Int, Int)], cannon: Bool) -> [XiangqiMove] {
        var moves: [XiangqiMove] = []
        for delta in deltas {
            var row = point.row + delta.0
            var col = point.col + delta.1
            var screens = 0
            while isInside(XiangqiPoint(row: row, col: col)) {
                if let target = board[row][col] {
                    if cannon {
                        screens += 1
                        if screens == 2 {
                            if target.side != piece.side {
                                moves.append(XiangqiMove(from: point, to: XiangqiPoint(row: row, col: col), piece: piece, captured: target))
                            }
                            break
                        }
                    } else {
                        if target.side != piece.side {
                            moves.append(XiangqiMove(from: point, to: XiangqiPoint(row: row, col: col), piece: piece, captured: target))
                        }
                        break
                    }
                } else if !cannon || screens == 0 {
                    moves.append(XiangqiMove(from: point, to: XiangqiPoint(row: row, col: col), piece: piece, captured: nil))
                }
                row += delta.0
                col += delta.1
            }
        }
        return moves
    }

    static func isGeneralInCheck(_ side: XiangqiSide, on board: XiangqiBoard) -> Bool {
        guard isValidBoard(board) else { return true }
        guard let general = findGeneral(side, on: board) else { return true }
        return pseudoMoves(on: board, side: side.opponent).contains { $0.to == general }
    }

    static func isValidBoard(_ board: XiangqiBoard) -> Bool {
        board.count == 10 && board.allSatisfy { $0.count == 9 }
    }

    static func hasGeneral(_ side: XiangqiSide, on board: XiangqiBoard) -> Bool {
        findGeneral(side, on: board) != nil
    }

    private static func findGeneral(_ side: XiangqiSide, on board: XiangqiBoard) -> XiangqiPoint? {
        for row in 0..<10 {
            for col in 0..<9 where board[row][col] == XiangqiPiece(side: side, kind: .general) {
                return XiangqiPoint(row: row, col: col)
            }
        }
        return nil
    }

    private static func inPalace(_ point: XiangqiPoint, side: XiangqiSide) -> Bool {
        (3...5).contains(point.col) && (side == .red ? (7...9).contains(point.row) : (0...2).contains(point.row))
    }

    private static func crossedRiver(_ point: XiangqiPoint, side: XiangqiSide) -> Bool {
        side == .red ? point.row <= 4 : point.row >= 5
    }

    private static func isInside(_ point: XiangqiPoint) -> Bool {
        (0..<10).contains(point.row) && (0..<9).contains(point.col)
    }

    private static func captureTargets(from point: XiangqiPoint, piece: XiangqiPiece, on board: XiangqiBoard) -> [XiangqiMove] {
        guard isInside(point), board[point.row][point.col] == piece else { return [] }
        return pieceMoves(from: point, piece: piece, on: board).filter { $0.captured?.side == piece.side.opponent }
    }

    private static func positionKeys(startingBoard: XiangqiBoard, history: [XiangqiMove]) -> [String] {
        var board = startingBoard
        var sideToMove = XiangqiSide.red
        var keys = [positionKey(for: board, sideToMove: sideToMove)]
        for move in history {
            board = apply(move, on: board)
            sideToMove = sideToMove.opponent
            keys.append(positionKey(for: board, sideToMove: sideToMove))
        }
        return keys
    }

    private static func positionKey(for board: XiangqiBoard, sideToMove: XiangqiSide) -> String {
        var tokens = [sideToMove.rawValue]
        for row in board {
            for piece in row {
                if let piece {
                    tokens.append("\(piece.side.rawValue.prefix(1))\(piece.kind.rawValue.prefix(1))")
                } else {
                    tokens.append(".")
                }
            }
        }
        return tokens.joined(separator: "|")
    }
}
