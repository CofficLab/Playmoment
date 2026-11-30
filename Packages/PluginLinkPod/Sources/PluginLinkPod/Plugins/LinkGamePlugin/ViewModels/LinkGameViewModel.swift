import SwiftUI
import Combine

enum LinkGameState: Equatable, Codable {
    case idle
    case playing
    case paused
    case gameOver
    case won
}

@MainActor
class LinkGameViewModel: ObservableObject {
    /// 进程内唯一的对局状态机：主界面与工具栏 / 头部设置入口共用同一实例，
    /// 保证在设置面板里换难度、看进度时操作的就是正在进行的这一局。
    static let shared = LinkGameViewModel()

    @Published var grid: [[LinkGameTile]] = []
    @Published var score: Int = 0
    @Published var timeRemaining: TimeInterval = 0
    @Published var gameState: LinkGameState = .idle
    @Published var selectedTilePoint: GridPoint? = nil
    @Published var connectingPath: [GridPoint]? = nil
    @Published var hintPath: [GridPoint]? = nil
    
    private var isLoading = false
    
    // Settings
    @Published var difficulty: LinkGameDifficulty = .normal {
        didSet {
            if !isLoading && (gameState == .idle || gameState == .gameOver || gameState == .won) {
                newGame()
            }
        }
    }
    
    private var timer: AnyCancellable?
    // Using simple emojis for icons
    private let allIcons = ["🐶", "🐱", "🐭", "🐹", "🐰", "🦊", "🐻", "🐼", "🐨", "🐯", "🦁", "🐮", "🐷", "🐸", "🐵", "🐔", "🐧", "🐦", "🐤", "🦆", "🦅", "🦉", "🦇", "🐺", "🐗", "🐴", "🦄", "🐝", "🐛", "🦋", "🐌", "🐞", "🐜", "🦟", "🦗", "🕷", "🦂", "🐢", "🐍", "🦎", "🦖", "🦕", "🐙", "🦑", "🦐", "🦞", "🦀", "🐡", "🐠", "🐟", "🐬", "🐳", "🐋", "🦈", "🐊", "🐅", "🐆", "🦓", "🦍", "🦧", "🐘", "🦛", "🦏", "🐪", "🐫", "🦒", "🦘", "🐃", "🐂", "🐄", "🐎", "🐖", "🐏", "🐑", "🦙", "🐐", "🦌", "🐕", "🐩", "🦮", "🐕‍🦺", "🐈", "🐈‍⬛", "🐓", "🦃", "🦚", "🦜", "🦢", "🦩", "🕊", "🐇", "🦝", "🦨", "🦡", "🦦", "🦥", "🐁", "🐀", "🐿", "🦔"]
    
    private let saveKey = "LinkGameSavedState"
    
    struct SavedState: Codable {
        let grid: [[LinkGameTile]]
        let score: Int
        let timeRemaining: TimeInterval
        let difficulty: LinkGameDifficulty
        let gameState: LinkGameState
    }
    
    init() {
        loadGame()
    }
    
    func newGame() {
        stopTimer()
        score = 0
        timeRemaining = difficulty.timeLimit
        gameState = .playing
        selectedTilePoint = nil
        connectingPath = nil
        hintPath = nil
        
        generateGrid()
        startTimer()
        saveGame()
    }
    
    func pauseGame() {
        guard gameState == .playing else { return }
        gameState = .paused
        stopTimer()
        saveGame()
    }
    
    func resumeGame() {
        guard gameState == .paused else { return }
        gameState = .playing
        startTimer()
        saveGame()
    }
    
    func selectTile(at point: GridPoint) {
        guard gameState == .playing else { return }
        
        // Ignore if clicking on matched/empty tile
        guard isValid(point), !grid[point.r][point.c].isMatched else { return }
        
        // Clear hint if any
        hintPath = nil
        
        if let selected = selectedTilePoint {
            if selected == point {
                // Deselect if clicking same tile
                deselectTile(at: selected)
                selectedTilePoint = nil
            } else {
                // Second tile selected
                // Check match
                if let path = LinkGameEngine.findPath(grid: grid, start: selected, end: point) {
                    // Match found!
                    handleMatch(path: path, start: selected, end: point)
                } else {
                    // No match, select the new one instead
                    deselectTile(at: selected)
                    selectTileInternal(at: point)
                }
            }
        } else {
            // First tile selected
            selectTileInternal(at: point)
        }
    }
    
    func useHint() {
        guard gameState == .playing else { return }
        
        // Find a move
        if let path = findAvailableMove() {
            hintPath = path
            // Flash or show hint
            // Auto-clear hint after some time?
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
                self?.hintPath = nil
            }
        } else {
            // No moves, shuffle
            shuffleGrid()
        }
    }
    
    // MARK: - Display Helpers

    /// 对局状态文案（头部状态条与设置面板共用）。
    var statusText: String {
        switch gameState {
        case .idle: return "准备开始"
        case .playing: return "进行中"
        case .paused: return "已暂停"
        case .gameOver: return "时间到"
        case .won: return "全部配对"
        }
    }

    /// 棋盘总方块数；未开局时为 0。
    var totalTileCount: Int {
        grid.reduce(0) { $0 + $1.count }
    }

    /// 尚未消除的方块数。
    var remainingTileCount: Int {
        grid.reduce(0) { partial, row in
            partial + row.filter { !$0.isMatched }.count
        }
    }

    // MARK: - Internal Logic
    
    private func isValid(_ point: GridPoint) -> Bool {
        return point.r >= 0 && point.r < grid.count && point.c >= 0 && point.c < grid[0].count
    }
    
    private func selectTileInternal(at point: GridPoint) {
        selectedTilePoint = point
        grid[point.r][point.c].isSelected = true
    }
    
    private func deselectTile(at point: GridPoint) {
        if isValid(point) {
            grid[point.r][point.c].isSelected = false
        }
    }
    
    private func handleMatch(path: [GridPoint], start: GridPoint, end: GridPoint) {
        // Show path
        connectingPath = path
        
        // Update selection visually
        grid[end.r][end.c].isSelected = true
        
        // Add score (simple scoring: 10 points per match + time bonus?)
        score += 10
        
        // Delay to show animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            guard let self = self else { return }
            
            // Remove tiles
            self.grid[start.r][start.c].isMatched = true
            self.grid[end.r][end.c].isMatched = true
            self.grid[start.r][start.c].isSelected = false
            self.grid[end.r][end.c].isSelected = false
            
            self.selectedTilePoint = nil
            self.connectingPath = nil
            
            // Check win
            if self.checkWin() {
                self.gameState = .won
                self.stopTimer()
                self.saveGame()
            } else {
                // Check deadlocks
                if !LinkGameEngine.hasAvailableMoves(grid: self.grid) {
                    self.shuffleGrid()
                }
                // Save progress on match
                self.saveGame()
            }
        }
    }
    
    private func generateGrid() {
        let rows = difficulty.rows
        let cols = difficulty.columns
        let totalTiles = rows * cols
        
        // Select icons
        let availableIcons = Array(allIcons.shuffled().prefix(difficulty.iconSetSize))
        var contentList: [String] = []
        
        // Fill pairs
        while contentList.count < totalTiles {
            let icon = availableIcons.randomElement()!
            contentList.append(icon)
            contentList.append(icon)
        }
        
        contentList.shuffle()
        
        var newGrid: [[LinkGameTile]] = []
        var index = 0
        for r in 0..<rows {
            var row: [LinkGameTile] = []
            for c in 0..<cols {
                let tile = LinkGameTile(id: UUID(), content: contentList[index], row: r, col: c)
                row.append(tile)
                index += 1
            }
            newGrid.append(row)
        }
        self.grid = newGrid
    }
    
    private func shuffleGrid(retryCount: Int = 0) {
        // Prevent infinite recursion
        if retryCount > 10 {
            print("LinkGame: Failed to find valid moves after 10 shuffles. Regenerating grid.")
            generateGrid()
            return
        }
        
        // Gather remaining tiles
        var remainingContent: [String] = []
        var positions: [GridPoint] = []
        
        for r in 0..<grid.count {
            for c in 0..<grid[0].count {
                if !grid[r][c].isMatched {
                    remainingContent.append(grid[r][c].content)
                    positions.append(GridPoint(r: r, c: c))
                }
            }
        }
        
        // Shuffle content
        remainingContent.shuffle()
        
        // Put back
        for (i, pos) in positions.enumerated() {
            let oldTile = grid[pos.r][pos.c]
            grid[pos.r][pos.c] = LinkGameTile(id: oldTile.id, content: remainingContent[i], isMatched: false, isSelected: false, row: pos.r, col: pos.c)
        }
        
        if !LinkGameEngine.hasAvailableMoves(grid: grid) && !remainingContent.isEmpty {
            shuffleGrid(retryCount: retryCount + 1) // Retry recursively
        }
    }
    
    private func findAvailableMove() -> [GridPoint]? {
        var tiles: [GridPoint] = []
        for r in 0..<grid.count {
            for c in 0..<grid[0].count {
                if !grid[r][c].isMatched {
                    tiles.append(GridPoint(r: r, c: c))
                }
            }
        }
        
        for i in 0..<tiles.count {
            for j in (i + 1)..<tiles.count {
                let p1 = tiles[i]
                let p2 = tiles[j]
                
                if grid[p1.r][p1.c].content == grid[p2.r][p2.c].content {
                    if let path = LinkGameEngine.findPath(grid: grid, start: p1, end: p2) {
                        return path
                    }
                }
            }
        }
        return nil
    }
    
    private func checkWin() -> Bool {
        for row in grid {
            for tile in row {
                if !tile.isMatched {
                    return false
                }
            }
        }
        return true
    }
    
    private func startTimer() {
        timer?.cancel()
        timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect().sink { [weak self] _ in
            guard let self = self else { return }
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                self.gameState = .gameOver
                self.stopTimer()
                self.saveGame()
            }
        }
    }
    
    private func stopTimer() {
        timer?.cancel()
        timer = nil
    }
    
    // MARK: - Persistence
    
    private func saveGame() {
        // Don't save if game over or won (unless we want to clear it)
        if gameState == .gameOver || gameState == .won {
             UserDefaults.standard.removeObject(forKey: saveKey)
             return
        }
        
        let stateToSave = gameState == .playing ? .paused : gameState
        
        let state = SavedState(
            grid: grid,
            score: score,
            timeRemaining: timeRemaining,
            difficulty: difficulty,
            gameState: stateToSave
        )
        
        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: saveKey)
        }
    }
    
    private func loadGame() {
        isLoading = true
        defer { isLoading = false }
        
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let state = try? JSONDecoder().decode(SavedState.self, from: data) {
            self.grid = state.grid
            self.score = state.score
            self.timeRemaining = state.timeRemaining
            self.difficulty = state.difficulty
            self.gameState = state.gameState
        }
    }
}
