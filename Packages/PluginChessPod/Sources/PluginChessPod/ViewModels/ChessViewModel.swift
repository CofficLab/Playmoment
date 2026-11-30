import Foundation

@MainActor
final class ChessViewModel: ObservableObject {
    @Published private(set) var board = ChessEngine.initialBoard()
    @Published private(set) var sideToMove: ChessSide = .white
    @Published private(set) var selected: ChessSquare?
    @Published private(set) var legalTargets = Set<ChessSquare>()
    @Published private(set) var status: ChessStatus = .playing
    @Published private(set) var history: [ChessMove] = []
    @Published private(set) var isThinking = false
    @Published private(set) var errorMessage = ""
    @Published var mode: ChessMode = .humanVsAI {
        didSet { if oldValue != mode { newGame() } }
    }
    @Published var aiLevel: ChessAILevel = .balanced

    private let saveKey = "ChessPod.savedGame"
    private var aiTask: Task<Void, Never>?

    var canUndo: Bool { !history.isEmpty && !isThinking }
    var isAITurn: Bool {
        guard status == .playing else { return false }
        if mode == .aiVsAI { return true }
        return mode == .humanVsAI && sideToMove == .black
    }
    var statusText: String {
        switch status {
        case .playing: isThinking ? "电脑思考中" : "\(sideToMove.title) 行棋"
        case .checkmate: "\(sideToMove.opponent.title) 将死获胜"
        case .stalemate: "逼和"
        }
    }

    init() {
        restore()
        scheduleAIIfNeeded()
    }

    func newGame() {
        aiTask?.cancel()
        board = ChessEngine.initialBoard()
        sideToMove = .white
        selected = nil
        legalTargets = []
        status = .playing
        history = []
        isThinking = false
        errorMessage = ""
        persist()
        scheduleAIIfNeeded()
    }

    func tap(row: Int, col: Int) {
        guard status == .playing, !isAITurn else { return }
        let square = ChessSquare(row: row, col: col)
        if let selected, legalTargets.contains(square),
           let move = ChessEngine.legalMoves(from: selected, on: board, side: sideToMove, history: history).first(where: { $0.to == square }) {
            make(move)
            return
        }

        if board[row][col]?.side == sideToMove {
            selected = square
            legalTargets = Set(ChessEngine.legalMoves(from: square, on: board, side: sideToMove, history: history).map(\.to))
        } else {
            selected = nil
            legalTargets = []
        }
    }

    func undo() {
        guard canUndo else { return }
        aiTask?.cancel()
        let count = mode == .humanVsAI && history.count > 1 ? 2 : 1
        history = Array(history.dropLast(min(count, history.count)))
        rebuild()
        persist()
        scheduleAIIfNeeded()
    }

    func piece(row: Int, col: Int) -> ChessPiece? {
        board[row][col]
    }

    func isSelected(row: Int, col: Int) -> Bool {
        selected == ChessSquare(row: row, col: col)
    }

    func isTarget(row: Int, col: Int) -> Bool {
        legalTargets.contains(ChessSquare(row: row, col: col))
    }

    private func make(_ move: ChessMove) {
        board = ChessEngine.apply(move, on: board)
        history.append(move)
        sideToMove = sideToMove.opponent
        selected = nil
        legalTargets = []
        status = ChessEngine.status(on: board, sideToMove: sideToMove, history: history)
        errorMessage = ""
        persist()
        scheduleAIIfNeeded()
    }

    private func scheduleAIIfNeeded() {
        guard isAITurn, !isThinking else { return }
        aiTask?.cancel()
        aiTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(self?.mode == .aiVsAI ? 420 : 560))
            await self?.playAI()
        }
    }

    private func playAI() async {
        guard isAITurn, !Task.isCancelled else { return }
        isThinking = true
        defer { isThinking = false }
        if let move = ChessEngine.chooseMove(on: board, side: sideToMove, level: aiLevel, history: history), !Task.isCancelled {
            make(move)
        }
    }

    private func rebuild() {
        board = ChessEngine.initialBoard()
        sideToMove = .white
        let moves = history
        history = []
        for move in moves {
            board = ChessEngine.apply(move, on: board)
            history.append(move)
            sideToMove = sideToMove.opponent
        }
        selected = nil
        legalTargets = []
        status = ChessEngine.status(on: board, sideToMove: sideToMove, history: history)
        isThinking = false
        errorMessage = ""
    }

    private func persist() {
        let state = SavedChessState(board: board, sideToMove: sideToMove, status: status, history: history, mode: mode, aiLevel: aiLevel)
        guard let data = try? JSONEncoder().encode(state) else { return }
        UserDefaults.standard.set(data, forKey: saveKey)
    }

    private func restore() {
        guard let data = UserDefaults.standard.data(forKey: saveKey),
              let state = try? JSONDecoder().decode(SavedChessState.self, from: data) else { return }
        board = state.board
        sideToMove = state.sideToMove
        status = state.status
        history = state.history
        mode = state.mode
        aiLevel = state.aiLevel
    }
}

private struct SavedChessState: Codable {
    let board: ChessBoard
    let sideToMove: ChessSide
    let status: ChessStatus
    let history: [ChessMove]
    let mode: ChessMode
    let aiLevel: ChessAILevel
}
