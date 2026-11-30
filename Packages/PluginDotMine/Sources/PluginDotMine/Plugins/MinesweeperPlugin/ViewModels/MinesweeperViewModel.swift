import Foundation
import Combine

@MainActor
class MinesweeperViewModel: ObservableObject {
    @Published var grid: [[Cell]] = []
    @Published var gameState: GameState = .notStarted
    @Published var difficulty: Difficulty = .sprout {
        didSet {
            guard !isRestoringSave, oldValue != difficulty else { return }
            resetGame()
        }
    }
    @Published var timeElapsed: Int = 0
    @Published var minesRemaining: Int = 0
    @Published var safetyBubblesRemaining: Int = 1
    @Published var hint: MinesweeperHint?
    @Published var stats: MinesweeperStats = MinesweeperStatsStore.load()
    /// 插旗模式：开启后轻点方块直接插旗 / 取消小旗（长按始终可用）。
    @Published var isFlagModeEnabled = false

    private var timer: AnyCancellable?
    private var isRestoringSave = false

    var rows: Int { difficulty.config.rows }
    var cols: Int { difficulty.config.cols }
    var totalMines: Int { difficulty.config.mines }
    var safeCells: Int { rows * cols - totalMines }

    init() {
        if let save = MinesweeperSaveStore.load() {
            restore(save)
        } else {
            resetGame()
        }
    }

    func resetGame() {
        stopTimer()
        gameState = .notStarted
        timeElapsed = 0
        minesRemaining = totalMines
        safetyBubblesRemaining = difficulty.safetyBubbleAllowance
        hint = nil

        // Initialize empty grid
        var newGrid: [[Cell]] = []
        for r in 0..<rows {
            var rowCells: [Cell] = []
            for c in 0..<cols {
                rowCells.append(Cell(row: r, col: c))
            }
            newGrid.append(rowCells)
        }
        grid = newGrid
        persistGame()
    }

    func startGame(firstClickRow: Int, firstClickCol: Int) {
        guard isValid(row: firstClickRow, col: firstClickCol) else { return }
        gameState = .playing
        placeMines(excludingRow: firstClickRow, excludingCol: firstClickCol)
        calculateAdjacency()
        persistGame()
        startTimer()
    }

    private func placeMines(excludingRow: Int, excludingCol: Int) {
        let candidates = (0..<rows).flatMap { r in
            (0..<cols).compactMap { c -> (Int, Int)? in
                abs(r - excludingRow) <= 1 && abs(c - excludingCol) <= 1 ? nil : (r, c)
            }
        }

        for (r, c) in candidates.shuffled().prefix(totalMines) {
            grid[r][c].isMine = true
        }
    }

    private func calculateAdjacency() {
        for r in 0..<rows {
            for c in 0..<cols {
                if grid[r][c].isMine { continue }
                grid[r][c].adjacentMines = countAdjacentMines(row: r, col: c)
            }
        }
    }

    private func countAdjacentMines(row: Int, col: Int) -> Int {
        var count = 0
        for r in max(0, row - 1)...min(rows - 1, row + 1) {
            for c in max(0, col - 1)...min(cols - 1, col + 1) {
                if grid[r][c].isMine {
                    count += 1
                }
            }
        }
        return count
    }

    @discardableResult
    func revealCell(row: Int, col: Int) -> MinesweeperAudioCue? {
        guard isValid(row: row, col: col) else { return nil }
        guard gameState == .notStarted || gameState == .playing else { return nil }
        guard grid[row][col].state == .hidden else { return nil }

        if gameState == .notStarted {
            startGame(firstClickRow: row, firstClickCol: col)
        }

        if grid[row][col].isMine {
            if recoverFromMistake(row: row, col: col) {
                return .gentleMiss
            }
            grid[row][col].isExploded = true
            gameOver(win: false)
            return .gentleMiss
        }

        grid[row][col].state = .revealed
        hint = nil
        let cue: MinesweeperAudioCue = grid[row][col].adjacentMines == 0 ? .openGrass : .treasure

        if grid[row][col].adjacentMines == 0 {
            revealAdjacent(row: row, col: col)
        }

        checkWin()
        persistGame()
        return gameState == .won ? .levelComplete : cue
    }

    private func revealAdjacent(row: Int, col: Int) {
        var queue: [(Int, Int)] = [(row, col)]
        var visited = Set<CellCoordinate>()
        visited.insert(CellCoordinate(row: row, col: col))
        var index = 0

        while index < queue.count {
            let (r, c) = queue[index]
            index += 1

            for neighbor in neighbors(ofRow: r, col: c) {
                guard !visited.contains(neighbor) else { continue }
                guard grid[neighbor.row][neighbor.col].state == .hidden else { continue }

                visited.insert(neighbor)
                grid[neighbor.row][neighbor.col].state = .revealed

                if grid[neighbor.row][neighbor.col].adjacentMines == 0 {
                    queue.append((neighbor.row, neighbor.col))
                }
            }
        }
    }

    @discardableResult
    func toggleFlag(row: Int, col: Int) -> MinesweeperAudioCue? {
        guard isValid(row: row, col: col) else { return nil }
        guard gameState == .notStarted || gameState == .playing else { return nil }

        if grid[row][col].state == .hidden {
            if minesRemaining > 0 {
                grid[row][col].state = .flagged
                minesRemaining -= 1
                hint = nil
                persistGame()
                return .placeFlag
            }
        } else if grid[row][col].state == .flagged {
            grid[row][col].state = .hidden
            minesRemaining += 1
            hint = nil
            persistGame()
            return .placeFlag
        }
        return nil
    }

    private func recoverFromMistake(row: Int, col: Int) -> Bool {
        guard gameState == .playing, safetyBubblesRemaining > 0 else { return false }

        safetyBubblesRemaining -= 1
        grid[row][col].state = .flagged
        minesRemaining = max(0, minesRemaining - 1)
        hint = MinesweeperHint(
            action: .placeFlag,
            row: row,
            col: col,
            message: "安全泡泡接住了这一步。这里先插上小旗，再观察旁边的数字朋友。",
            explanationSteps: [
                "这一步没有失败，安全泡泡已经用掉 1 个。",
                "这里先当作惊喜点插旗，接下来继续看周围数字。",
            ]
        )
        persistGame()
        return true
    }

    func requestHint() {
        guard gameState == .notStarted || gameState == .playing else {
            hint = MinesweeperHint(
                action: .observeMore,
                row: nil,
                col: nil,
                message: "这一局已经结束啦，可以重新开始一片新草地。",
                explanationSteps: ["复盘时可以看看哪些数字旁边已经配齐小旗。"]
            )
            return
        }

        if gameState == .notStarted {
            hint = MinesweeperHint(
                action: .startGame,
                row: nil,
                col: nil,
                message: "先点开任意一块草地，第一步一定是安全的。",
                explanationSteps: [
                    "第一步周围不会放惊喜点。",
                    "从打开的数字开始观察附近草地。",
                ]
            )
            return
        }

        if let safeHint = findSafeTileHint() {
            hint = safeHint
            return
        }

        if let flagHint = findFlagHint() {
            hint = flagHint
            return
        }

        hint = MinesweeperHint(
            action: .observeMore,
            row: nil,
            col: nil,
            message: "现在还没有确定答案。先看看数字朋友旁边已经有几面小旗。",
            explanationSteps: [
                "如果小旗数量还没配齐，就先不要猜。",
                "找一个已经打开的数字，数一数它旁边的小旗和草地。",
            ]
        )
    }

    private func checkWin() {
        var revealedCount = 0
        for r in 0..<rows {
            for c in 0..<cols {
                if grid[r][c].state == .revealed {
                    revealedCount += 1
                }
            }
        }

        if revealedCount == (rows * cols) - totalMines {
            gameOver(win: true)
        }
    }

    private func gameOver(win: Bool) {
        gameState = win ? .won : .lost
        revealFinalBoard(win: win)
        stopTimer()
        stats = MinesweeperStatsStore.record(win: win, difficulty: difficulty, timeElapsed: timeElapsed)
        persistGame()
    }

    private func revealFinalBoard(win: Bool) {
        for r in 0..<rows {
            for c in 0..<cols {
                if grid[r][c].isMine {
                    grid[r][c].state = win ? .flagged : .revealed
                }
            }
        }

        if win {
            minesRemaining = 0
        } else {
            minesRemaining = max(0, totalMines - currentFlagCount())
        }
    }

    private func startTimer() {
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                self.timeElapsed += 1
                self.persistGame()
            }
    }

    private func stopTimer() {
        timer?.cancel()
        timer = nil
    }

    private func isValid(row: Int, col: Int) -> Bool {
        row >= 0 && row < rows && col >= 0 && col < cols
    }

    private func neighbors(ofRow row: Int, col: Int) -> [CellCoordinate] {
        var result: [CellCoordinate] = []
        for r in max(0, row - 1)...min(rows - 1, row + 1) {
            for c in max(0, col - 1)...min(cols - 1, col + 1) where !(r == row && c == col) {
                result.append(CellCoordinate(row: r, col: c))
            }
        }
        return result
    }

    private func findSafeTileHint() -> MinesweeperHint? {
        for r in 0..<rows {
            for c in 0..<cols where grid[r][c].state == .revealed && grid[r][c].adjacentMines > 0 {
                let hiddenNeighbors = hiddenNeighbors(ofRow: r, col: c)
                guard !hiddenNeighbors.isEmpty else { continue }

                let flaggedCount = flaggedNeighbors(ofRow: r, col: c).count
                if flaggedCount == grid[r][c].adjacentMines {
                    let target = hiddenNeighbors[0]
                    return MinesweeperHint(
                        action: .openSafeTile,
                        row: target.row,
                        col: target.col,
                        message: "\(r + 1) 行 \(c + 1) 列的数字已经配齐小旗，\(target.row + 1) 行 \(target.col + 1) 列可以安全打开。",
                        explanationSteps: [
                            "这个数字是 \(grid[r][c].adjacentMines)，旁边已经有 \(flaggedCount) 面小旗。",
                            "数字需要的小旗已经够了。",
                            "\(target.row + 1) 行 \(target.col + 1) 列不是惊喜点，可以打开。",
                        ]
                    )
                }
            }
        }
        return nil
    }

    private func findFlagHint() -> MinesweeperHint? {
        for r in 0..<rows {
            for c in 0..<cols where grid[r][c].state == .revealed && grid[r][c].adjacentMines > 0 {
                let hiddenNeighbors = hiddenNeighbors(ofRow: r, col: c)
                guard !hiddenNeighbors.isEmpty else { continue }

                let flaggedCount = flaggedNeighbors(ofRow: r, col: c).count
                if grid[r][c].adjacentMines - flaggedCount == hiddenNeighbors.count {
                    let target = hiddenNeighbors[0]
                    return MinesweeperHint(
                        action: .placeFlag,
                        row: target.row,
                        col: target.col,
                        message: "\(r + 1) 行 \(c + 1) 列的数字还差 \(hiddenNeighbors.count) 面小旗，先给 \(target.row + 1) 行 \(target.col + 1) 列插旗。",
                        explanationSteps: [
                            "这个数字是 \(grid[r][c].adjacentMines)，现在有 \(flaggedCount) 面小旗。",
                            "剩下的隐藏草地数量刚好等于还差的小旗。",
                            "\(target.row + 1) 行 \(target.col + 1) 列可以先插旗。",
                        ]
                    )
                }
            }
        }
        return nil
    }

    private func hiddenNeighbors(ofRow row: Int, col: Int) -> [CellCoordinate] {
        neighbors(ofRow: row, col: col)
            .filter { grid[$0.row][$0.col].state == .hidden }
    }

    private func flaggedNeighbors(ofRow row: Int, col: Int) -> [CellCoordinate] {
        neighbors(ofRow: row, col: col)
            .filter { grid[$0.row][$0.col].state == .flagged }
    }

    private func restore(_ save: MinesweeperSaveGame) {
        isRestoringSave = true
        difficulty = save.difficulty
        grid = save.grid
        gameState = save.gameState
        timeElapsed = save.timeElapsed
        minesRemaining = save.minesRemaining
        safetyBubblesRemaining = save.resolvedSafetyBubblesRemaining
        hint = nil
        isRestoringSave = false

        if gameState == .playing {
            startTimer()
        }
    }

    private func persistGame() {
        guard !isRestoringSave else { return }
        let save = MinesweeperSaveGame(
            difficulty: difficulty,
            gameState: gameState,
            timeElapsed: timeElapsed,
            minesRemaining: minesRemaining,
            safetyBubblesRemaining: safetyBubblesRemaining,
            grid: grid
        )
        try? MinesweeperSaveStore.save(save)
    }

    private func currentFlagCount() -> Int {
        grid.reduce(0) { count, row in
            count + row.filter { $0.state == .flagged }.count
        }
    }
}

private struct CellCoordinate: Hashable {
    let row: Int
    let col: Int
}
