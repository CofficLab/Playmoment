import Foundation

enum ChessEngine {
    static func initialBoard() -> ChessBoard {
        var board = Array(repeating: Array<ChessPiece?>(repeating: nil, count: 8), count: 8)
        let order: [ChessPieceKind] = [.rook, .knight, .bishop, .queen, .king, .bishop, .knight, .rook]
        for col in 0..<8 {
            board[0][col] = ChessPiece(side: .black, kind: order[col])
            board[1][col] = ChessPiece(side: .black, kind: .pawn)
            board[6][col] = ChessPiece(side: .white, kind: .pawn)
            board[7][col] = ChessPiece(side: .white, kind: order[col])
        }
        return board
    }

    static func legalMoves(on board: ChessBoard, side: ChessSide, history: [ChessMove] = []) -> [ChessMove] {
        pseudoMoves(on: board, side: side, history: history).filter { move in
            !isKingInCheck(side, on: apply(move, on: board))
        }
    }

    static func legalMoves(from square: ChessSquare, on board: ChessBoard, side: ChessSide, history: [ChessMove] = []) -> [ChessMove] {
        legalMoves(on: board, side: side, history: history).filter { $0.from == square }
    }

    static func apply(_ move: ChessMove, on board: ChessBoard) -> ChessBoard {
        var next = board
        next[move.from.row][move.from.col] = nil
        if move.isEnPassant {
            next[move.from.row][move.to.col] = nil
        }
        if move.isCastling {
            if move.to.col == 6 {
                next[move.from.row][5] = next[move.from.row][7]
                next[move.from.row][7] = nil
            } else {
                next[move.from.row][3] = next[move.from.row][0]
                next[move.from.row][0] = nil
            }
        }
        next[move.to.row][move.to.col] = ChessPiece(side: move.piece.side, kind: move.promotion ?? move.piece.kind)
        return next
    }

    static func isKingInCheck(_ side: ChessSide, on board: ChessBoard) -> Bool {
        guard let king = findKing(side, on: board) else { return true }
        return isSquareAttacked(king, by: side.opponent, on: board)
    }

    static func chooseMove(on board: ChessBoard, side: ChessSide, level: ChessAILevel, history: [ChessMove] = []) -> ChessMove? {
        let moves = legalMoves(on: board, side: side, history: history)
        guard !moves.isEmpty else { return nil }
        if level == .casual {
            return moves.shuffled().max { moveScore($0, on: board, for: side) < moveScore($1, on: board, for: side) }
        }
        if level == .balanced {
            return moves.max { moveScore($0, on: board, for: side) < moveScore($1, on: board, for: side) }
        }
        return moves.max { lhs, rhs in
            let leftBoard = apply(lhs, on: board)
            let rightBoard = apply(rhs, on: board)
            return evaluate(leftBoard, for: side) - bestReplyPenalty(on: leftBoard, side: side.opponent)
                < evaluate(rightBoard, for: side) - bestReplyPenalty(on: rightBoard, side: side.opponent)
        }
    }

    static func status(on board: ChessBoard, sideToMove: ChessSide, history: [ChessMove] = []) -> ChessStatus {
        if !legalMoves(on: board, side: sideToMove, history: history).isEmpty { return .playing }
        return isKingInCheck(sideToMove, on: board) ? .checkmate : .stalemate
    }

    private static func pseudoMoves(on board: ChessBoard, side: ChessSide, history: [ChessMove] = [], includeCastling: Bool = true) -> [ChessMove] {
        var moves: [ChessMove] = []
        for row in 0..<8 {
            for col in 0..<8 {
                guard let piece = board[row][col], piece.side == side else { continue }
                moves += pieceMoves(from: ChessSquare(row: row, col: col), piece: piece, on: board, history: history, includeCastling: includeCastling)
            }
        }
        return moves
    }

    private static func pieceMoves(from square: ChessSquare, piece: ChessPiece, on board: ChessBoard, history: [ChessMove], includeCastling: Bool) -> [ChessMove] {
        switch piece.kind {
        case .pawn: return pawnMoves(from: square, piece: piece, on: board, history: history)
        case .knight: return jumpMoves(from: square, piece: piece, on: board, deltas: [(-2, -1), (-2, 1), (-1, -2), (-1, 2), (1, -2), (1, 2), (2, -1), (2, 1)])
        case .king:
            let normal = jumpMoves(from: square, piece: piece, on: board, deltas: [(-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)])
            return includeCastling ? normal + castlingMoves(from: square, piece: piece, on: board, history: history) : normal
        case .bishop: return slideMoves(from: square, piece: piece, on: board, deltas: [(-1, -1), (-1, 1), (1, -1), (1, 1)])
        case .rook: return slideMoves(from: square, piece: piece, on: board, deltas: [(-1, 0), (1, 0), (0, -1), (0, 1)])
        case .queen: return slideMoves(from: square, piece: piece, on: board, deltas: [(-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)])
        }
    }

    private static func pawnMoves(from square: ChessSquare, piece: ChessPiece, on board: ChessBoard, history: [ChessMove]) -> [ChessMove] {
        let direction = piece.side == .white ? -1 : 1
        let startRow = piece.side == .white ? 6 : 1
        let promoteRow = piece.side == .white ? 0 : 7
        var moves: [ChessMove] = []
        let one = ChessSquare(row: square.row + direction, col: square.col)
        if isInside(one), board[one.row][one.col] == nil {
            moves.append(makeMove(from: square, to: one, piece: piece, captured: nil, promoteRow: promoteRow))
            let two = ChessSquare(row: square.row + direction * 2, col: square.col)
            if square.row == startRow, isInside(two), board[two.row][two.col] == nil {
                moves.append(ChessMove(from: square, to: two, piece: piece, captured: nil, promotion: nil))
            }
        }
        for dc in [-1, 1] {
            let target = ChessSquare(row: square.row + direction, col: square.col + dc)
            if isInside(target), let captured = board[target.row][target.col], captured.side != piece.side {
                moves.append(makeMove(from: square, to: target, piece: piece, captured: captured, promoteRow: promoteRow))
            }
        }
        if let last = history.last,
           last.piece.kind == .pawn,
           abs(last.from.row - last.to.row) == 2,
           last.to.row == square.row,
           abs(last.to.col - square.col) == 1,
           last.piece.side != piece.side {
            moves.append(ChessMove(from: square, to: ChessSquare(row: square.row + direction, col: last.to.col), piece: piece, captured: last.piece, promotion: nil, isEnPassant: true))
        }
        return moves
    }

    private static func jumpMoves(from square: ChessSquare, piece: ChessPiece, on board: ChessBoard, deltas: [(Int, Int)]) -> [ChessMove] {
        deltas.compactMap { delta in
            let target = ChessSquare(row: square.row + delta.0, col: square.col + delta.1)
            guard isInside(target), board[target.row][target.col]?.side != piece.side else { return nil }
            return ChessMove(from: square, to: target, piece: piece, captured: board[target.row][target.col], promotion: nil)
        }
    }

    private static func slideMoves(from square: ChessSquare, piece: ChessPiece, on board: ChessBoard, deltas: [(Int, Int)]) -> [ChessMove] {
        var moves: [ChessMove] = []
        for delta in deltas {
            var row = square.row + delta.0
            var col = square.col + delta.1
            while isInside(ChessSquare(row: row, col: col)) {
                if let target = board[row][col] {
                    if target.side != piece.side {
                        moves.append(ChessMove(from: square, to: ChessSquare(row: row, col: col), piece: piece, captured: target, promotion: nil))
                    }
                    break
                }
                moves.append(ChessMove(from: square, to: ChessSquare(row: row, col: col), piece: piece, captured: nil, promotion: nil))
                row += delta.0
                col += delta.1
            }
        }
        return moves
    }

    private static func castlingMoves(from square: ChessSquare, piece: ChessPiece, on board: ChessBoard, history: [ChessMove]) -> [ChessMove] {
        let row = piece.side == .white ? 7 : 0
        guard square == ChessSquare(row: row, col: 4),
              !history.contains(where: { $0.piece.side == piece.side && $0.piece.kind == .king }),
              !isKingInCheck(piece.side, on: board) else { return [] }
        var result: [ChessMove] = []
        func rookMoved(_ col: Int) -> Bool {
            history.contains { $0.piece.side == piece.side && $0.piece.kind == .rook && $0.from == ChessSquare(row: row, col: col) }
        }
        if board[row][7] == ChessPiece(side: piece.side, kind: .rook),
           !rookMoved(7), board[row][5] == nil, board[row][6] == nil,
           !isSquareAttacked(ChessSquare(row: row, col: 5), by: piece.side.opponent, on: board),
           !isSquareAttacked(ChessSquare(row: row, col: 6), by: piece.side.opponent, on: board) {
            result.append(ChessMove(from: square, to: ChessSquare(row: row, col: 6), piece: piece, captured: nil, promotion: nil, isCastling: true))
        }
        if board[row][0] == ChessPiece(side: piece.side, kind: .rook),
           !rookMoved(0), board[row][1] == nil, board[row][2] == nil, board[row][3] == nil,
           !isSquareAttacked(ChessSquare(row: row, col: 2), by: piece.side.opponent, on: board),
           !isSquareAttacked(ChessSquare(row: row, col: 3), by: piece.side.opponent, on: board) {
            result.append(ChessMove(from: square, to: ChessSquare(row: row, col: 2), piece: piece, captured: nil, promotion: nil, isCastling: true))
        }
        return result
    }

    private static func makeMove(from: ChessSquare, to: ChessSquare, piece: ChessPiece, captured: ChessPiece?, promoteRow: Int) -> ChessMove {
        ChessMove(from: from, to: to, piece: piece, captured: captured, promotion: to.row == promoteRow ? .queen : nil)
    }

    private static func isSquareAttacked(_ square: ChessSquare, by side: ChessSide, on board: ChessBoard) -> Bool {
        pseudoMoves(on: board, side: side, includeCastling: false).contains { $0.to == square }
    }

    private static func findKing(_ side: ChessSide, on board: ChessBoard) -> ChessSquare? {
        for row in 0..<8 {
            for col in 0..<8 where board[row][col] == ChessPiece(side: side, kind: .king) {
                return ChessSquare(row: row, col: col)
            }
        }
        return nil
    }

    private static func isInside(_ square: ChessSquare) -> Bool {
        (0..<8).contains(square.row) && (0..<8).contains(square.col)
    }

    private static func moveScore(_ move: ChessMove, on board: ChessBoard, for side: ChessSide) -> Int {
        var score = move.captured?.value ?? 0
        if move.promotion != nil { score += 800 }
        if move.isCastling { score += 35 }
        let next = apply(move, on: board)
        if isKingInCheck(side.opponent, on: next) { score += 60 }
        return score + evaluate(next, for: side) / 80
    }

    private static func evaluate(_ board: ChessBoard, for side: ChessSide) -> Int {
        board.flatMap { $0 }.compactMap { $0 }.reduce(0) { total, piece in
            total + (piece.side == side ? piece.value : -piece.value)
        }
    }

    private static func bestReplyPenalty(on board: ChessBoard, side: ChessSide) -> Int {
        legalMoves(on: board, side: side).map { moveScore($0, on: board, for: side) }.max() ?? 0
    }
}
