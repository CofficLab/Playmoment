import Foundation

/// 推箱子对局状态机：移动、推箱、悔棋、重开与关卡切换。
@MainActor
public final class SokobanViewModel: ObservableObject {
    @Published public private(set) var level: SokobanLevel
    @Published public private(set) var state: SokobanState

    private var undoStack: [SokobanState] = []

    public init(level: SokobanLevel = SokobanLevel.levels[0]) {
        self.level = level
        state = .initial(for: level)
    }

    public var player: SokobanCell { state.player }
    public var steps: Int { state.steps }
    public var pushes: Int { state.pushes }
    public var boxesOnGoals: Int { SokobanEngine.boxesOnGoals(state, in: level) }
    public var isSolved: Bool { SokobanEngine.isSolved(state, in: level) }
    public var canUndo: Bool { !undoStack.isEmpty }

    public var statusText: String {
        isSolved ? "已完成" : "进行中"
    }

    public func canMove(_ direction: SokobanDirection) -> Bool {
        !isSolved && SokobanEngine.canMove(direction, in: level, state: state)
    }

    @discardableResult
    public func move(_ direction: SokobanDirection) -> Bool {
        guard !isSolved,
              let next = SokobanEngine.moved(direction, in: level, state: state) else {
            return false
        }
        undoStack.append(state)
        state = next
        return true
    }

    /// 点击与玩家相邻的格子移动一步；不相邻时忽略。
    @discardableResult
    public func tap(row: Int, column: Int) -> Bool {
        let rowDelta = row - state.player.row
        let columnDelta = column - state.player.column
        guard abs(rowDelta) + abs(columnDelta) == 1 else { return false }

        let direction: SokobanDirection
        switch (rowDelta, columnDelta) {
        case (-1, 0): direction = .up
        case (1, 0): direction = .down
        case (0, -1): direction = .left
        case (0, 1): direction = .right
        default: return false
        }
        return move(direction)
    }

    public func undo() {
        guard let previous = undoStack.popLast() else { return }
        state = previous
    }

    public func restart() {
        undoStack.removeAll()
        state = .initial(for: level)
    }

    public func selectLevel(_ level: SokobanLevel) {
        self.level = level
        undoStack.removeAll()
        state = .initial(for: level)
    }
}