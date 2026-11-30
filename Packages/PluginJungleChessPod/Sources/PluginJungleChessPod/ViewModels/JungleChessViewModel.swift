import Foundation

/// 斗兽棋对局状态机：纯本地双人共用一个设备轮流操作。
@MainActor
final class JungleChessViewModel: ObservableObject {
    @Published private(set) var board = JungleChessEngine.initialBoard()
    @Published private(set) var sideToMove: JungleSide = .red
    @Published private(set) var selected: JungleSquare?
    @Published private(set) var legalTargets: Set<JungleSquare> = []
    @Published private(set) var status: JungleChessStatus = .playing
    @Published private(set) var history: [JungleMove] = []

    var canUndo: Bool { !history.isEmpty }

    var statusText: String {
        switch status {
        case .playing: "\(sideToMove.title)行棋"
        case .win(let side): "\(side.title)获胜"
        }
    }

    var lastMove: JungleMove? { history.last }

    init() {}

    func newGame() {
        board = JungleChessEngine.initialBoard()
        sideToMove = .red
        selected = nil
        legalTargets = []
        status = .playing
        history = []
    }

    func tap(row: Int, col: Int) {
        guard status == .playing else { return }
        let square = JungleSquare(row: row, col: col)

        if let selected, legalTargets.contains(square),
           let move = JungleChessEngine.legalMoves(
               from: selected,
               on: board,
               side: sideToMove
           ).first(where: { $0.to == square }) {
            make(move)
            return
        }

        if board[row][col]?.side == sideToMove {
            selected = square
            legalTargets = Set(
                JungleChessEngine.legalMoves(from: square, on: board, side: sideToMove)
                    .map(\.to)
            )
        } else {
            selected = nil
            legalTargets = []
        }
    }

    func undo() {
        guard canUndo else { return }
        history.removeLast()
        rebuild()
    }

    func piece(row: Int, col: Int) -> JunglePiece? {
        board[row][col]
    }

    func isSelected(row: Int, col: Int) -> Bool {
        selected == JungleSquare(row: row, col: col)
    }

    func isTarget(row: Int, col: Int) -> Bool {
        legalTargets.contains(JungleSquare(row: row, col: col))
    }

    func isCaptureTarget(row: Int, col: Int) -> Bool {
        isTarget(row: row, col: col) && board[row][col] != nil
    }

    func isLastMove(row: Int, col: Int) -> Bool {
        guard let lastMove else { return false }
        let square = JungleSquare(row: row, col: col)
        return lastMove.from == square || lastMove.to == square
    }

    func pieceCount(for side: JungleSide) -> Int {
        JungleChessEngine.pieceCount(of: side, on: board)
    }

    private func make(_ move: JungleMove) {
        board = JungleChessEngine.apply(move, on: board)
        history.append(move)
        sideToMove = sideToMove.opponent
        selected = nil
        legalTargets = []
        status = JungleChessEngine.status(on: board, sideToMove: sideToMove)
    }

    private func rebuild() {
        board = JungleChessEngine.initialBoard()
        sideToMove = .red
        for move in history {
            board = JungleChessEngine.apply(move, on: board)
            sideToMove = sideToMove.opponent
        }
        selected = nil
        legalTargets = []
        status = JungleChessEngine.status(on: board, sideToMove: sideToMove)
    }
}