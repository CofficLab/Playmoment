import Foundation
import Combine

/// 五子棋对局状态机：棋盘、行棋方、胜负、模式、AI 等级、历史与持久化。
@MainActor
final class GomokuViewModel: ObservableObject {
    // MARK: - 状态

    @Published private(set) var board = GomokuEngine.initialBoard()
    @Published private(set) var currentStone: GomokuStone = .black
    @Published private(set) var status: GomokuStatus = .playing
    @Published private(set) var history: [GomokuMove] = []
    @Published private(set) var isThinking = false
    @Published private(set) var errorMessage = ""
    @Published var mode: GomokuMode = .humanVsAI {
        didSet { if oldValue != mode { newGame() } }
    }
    @Published var aiLevel: GomokuAILevel = .balanced

    private let saveKey = "Toybox.gomoku.savedGame"
    private var aiTask: Task<Void, Never>?

    // MARK: - 派生状态

    var canUndo: Bool { !history.isEmpty && !isThinking }

    var isAITurn: Bool {
        guard status == .playing else { return false }
        if mode == .aiVsAI { return true }
        return mode == .humanVsAI && currentStone == .white
    }

    var statusText: String {
        switch status {
        case .playing: isThinking ? "电脑思考中" : "\(currentStone.title) 行棋"
        case .blackWin: "黑方获胜"
        case .whiteWin: "白方获胜"
        case .draw: "平局"
        }
    }

    // MARK: - 初始化

    init() {
        restore()
        scheduleAIIfNeeded()
    }

    // MARK: - 对局控制

    func newGame() {
        aiTask?.cancel()
        board = GomokuEngine.initialBoard()
        currentStone = .black
        status = .playing
        history = []
        isThinking = false
        errorMessage = ""
        persist()
        scheduleAIIfNeeded()
    }

    func tap(row: Int, col: Int) {
        guard status == .playing, !isAITurn else { return }
        guard GomokuEngine.isInside(row, col), GomokuEngine.isEmpty(row: row, col: col, on: board) else { return }
        make(row: row, col: col, stone: currentStone)
    }

    func undo() {
        guard canUndo else { return }
        aiTask?.cancel()
        // 人机模式一次悔两步（用户 + AI），其余模式一步。
        let count = mode == .humanVsAI && history.count > 1 ? 2 : 1
        history = Array(history.dropLast(min(count, history.count)))
        rebuild()
        persist()
        scheduleAIIfNeeded()
    }

    func piece(row: Int, col: Int) -> GomokuStone? {
        board[row][col]
    }

    /// 指定点是否为最近一手落子（高亮用）。
    func isLastMove(row: Int, col: Int) -> Bool {
        guard let last = history.last else { return false }
        return last.row == row && last.col == col
    }

    // MARK: - 内部

    private func make(row: Int, col: Int, stone: GomokuStone) {
        let move = GomokuMove(row: row, col: col, stone: stone, index: history.count + 1)
        board[row][col] = stone
        history.append(move)
        currentStone = currentStone.opponent
        status = GomokuEngine.status(on: board, lastMove: move)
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
        if let move = GomokuEngine.chooseMove(on: board, stone: currentStone, level: aiLevel),
           !Task.isCancelled {
            make(row: move.row, col: move.col, stone: currentStone)
        }
    }

    private func rebuild() {
        board = GomokuEngine.initialBoard()
        currentStone = .black
        let moves = history
        history = []
        for move in moves {
            board[move.row][move.col] = move.stone
            history.append(move)
            currentStone = currentStone.opponent
        }
        isThinking = false
        errorMessage = ""
        if let last = history.last {
            status = GomokuEngine.status(on: board, lastMove: last)
        } else {
            status = .playing
        }
    }

    // MARK: - 持久化

    private func persist() {
        let state = SavedGomokuState(
            board: board,
            currentStone: currentStone,
            status: status,
            history: history,
            mode: mode,
            aiLevel: aiLevel
        )
        guard let data = try? JSONEncoder().encode(state) else { return }
        UserDefaults.standard.set(data, forKey: saveKey)
    }

    private func restore() {
        guard let data = UserDefaults.standard.data(forKey: saveKey),
              let state = try? JSONDecoder().decode(SavedGomokuState.self, from: data) else { return }
        board = state.board
        currentStone = state.currentStone
        status = state.status
        history = state.history
        mode = state.mode
        aiLevel = state.aiLevel
    }
}

private struct SavedGomokuState: Codable {
    let board: GomokuBoard
    let currentStone: GomokuStone
    let status: GomokuStatus
    let history: [GomokuMove]
    let mode: GomokuMode
    let aiLevel: GomokuAILevel
}
