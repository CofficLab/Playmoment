import Foundation

/// 棋盘上的一个格子坐标。
public struct SokobanCell: Hashable, Comparable, Sendable {
    public let row: Int
    public let column: Int

    public init(row: Int, column: Int) {
        self.row = row
        self.column = column
    }

    public static func < (lhs: SokobanCell, rhs: SokobanCell) -> Bool {
        lhs.row == rhs.row ? lhs.column < rhs.column : lhs.row < rhs.row
    }

    public var positionTitle: String {
        "第\(row + 1)行第\(column + 1)列"
    }
}

/// 玩家移动方向。
public enum SokobanDirection: String, CaseIterable, Identifiable, Sendable {
    case up
    case down
    case left
    case right

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .up: "上"
        case .down: "下"
        case .left: "左"
        case .right: "右"
        }
    }

    public var moveTitle: String {
        "\(title)移"
    }

    public var systemImage: String {
        switch self {
        case .up: "arrow.up"
        case .down: "arrow.down"
        case .left: "arrow.left"
        case .right: "arrow.right"
        }
    }

    var rowDelta: Int {
        switch self {
        case .up: -1
        case .down: 1
        case .left, .right: 0
        }
    }

    var columnDelta: Int {
        switch self {
        case .left: -1
        case .right: 1
        case .up, .down: 0
        }
    }
}

/// 关卡：静态墙体与目标点，加上初始箱子与玩家位置。
public struct SokobanLevel: Identifiable, Sendable {
    public let id: String
    public let name: String
    public let walls: Set<SokobanCell>
    public let goals: Set<SokobanCell>
    public let startBoxes: Set<SokobanCell>
    public let startPlayer: SokobanCell
    public let rowCount: Int
    public let columns: Int

    /// - Parameter map: `#` 墙、空格地面、`.` 目标点、`$` 箱子、`*` 箱子在目标上、
    ///   `@` 玩家、`+` 玩家在目标上。所有行必须等宽。
    public init?(id: String, name: String, map: [String]) {
        guard !map.isEmpty else { return nil }
        let rows = map.map { Array($0) }
        guard let width = rows.first?.count, width > 0 else { return nil }
        guard rows.allSatisfy({ $0.count == width }) else { return nil }

        var walls: Set<SokobanCell> = []
        var goals: Set<SokobanCell> = []
        var boxes: Set<SokobanCell> = []
        var player: SokobanCell?

        for (row, characters) in rows.enumerated() {
            for (column, character) in characters.enumerated() {
                let cell = SokobanCell(row: row, column: column)
                switch character {
                case "#":
                    walls.insert(cell)
                case " ":
                    break
                case ".":
                    goals.insert(cell)
                case "$":
                    boxes.insert(cell)
                case "*":
                    boxes.insert(cell)
                    goals.insert(cell)
                case "@":
                    guard player == nil else { return nil }
                    player = cell
                case "+":
                    guard player == nil else { return nil }
                    player = cell
                    goals.insert(cell)
                default:
                    return nil
                }
            }
        }

        guard let player, !boxes.isEmpty, boxes.count == goals.count else { return nil }
        guard !walls.isEmpty, !walls.contains(player) else { return nil }

        self.id = id
        self.name = name
        self.walls = walls
        self.goals = goals
        self.startBoxes = boxes
        self.startPlayer = player
        rowCount = rows.count
        columns = width
    }

    public var boxCount: Int { startBoxes.count }
}

public extension SokobanLevel {
    static let levels: [SokobanLevel] = [firstSteps, sideBySide, turning, detour, trio]

    /// 单箱入门：把箱子向右推两格。
    static let firstSteps = build(
        id: "first-steps",
        name: "初来乍到",
        map: [
            "#######",
            "#     #",
            "# $ . #",
            "#  @  #",
            "#     #",
            "#######",
        ]
    )

    /// 双箱并肩：分别从上方把箱子推下。
    static let sideBySide = build(
        id: "side-by-side",
        name: "并肩",
        map: [
            "#######",
            "#     #",
            "# $ $ #",
            "# . . #",
            "#  @  #",
            "#######",
        ]
    )

    /// 单箱转弯：先向右推，再绕到上方往下推。
    static let turning = build(
        id: "turning",
        name: "转角",
        map: [
            "#######",
            "#     #",
            "#  #  #",
            "# $@  #",
            "#   . #",
            "#######",
        ]
    )

    /// 单箱绕道：直推被墙挡住，需要先下、再右、最后上推。
    static let detour = build(
        id: "detour",
        name: "绕道",
        map: [
            "########",
            "#      #",
            "#  #   #",
            "# $#.  #",
            "#      #",
            "#  @   #",
            "########",
        ]
    )

    /// 三箱协同：两个箱子从上方推下，最后一个向上推入底部目标。
    static let trio = build(
        id: "trio",
        name: "三兄弟",
        map: [
            "#########",
            "#       #",
            "#  $ $  #",
            "#  . .  #",
            "#   $   #",
            "#   . @ #",
            "#########",
        ]
    )

    private static func build(id: String, name: String, map: [String]) -> SokobanLevel {
        guard let level = SokobanLevel(id: id, name: name, map: map) else {
            preconditionFailure("Invalid Sokoban level: \(id)")
        }
        return level
    }
}

/// 一局推箱子的完整可变状态。
public struct SokobanState: Equatable, Sendable {
    public var boxes: Set<SokobanCell>
    public var player: SokobanCell
    public var steps: Int
    public var pushes: Int

    public init(boxes: Set<SokobanCell>, player: SokobanCell, steps: Int = 0, pushes: Int = 0) {
        self.boxes = boxes
        self.player = player
        self.steps = steps
        self.pushes = pushes
    }

    public static func initial(for level: SokobanLevel) -> SokobanState {
        SokobanState(boxes: level.startBoxes, player: level.startPlayer)
    }
}

/// 推箱子规则：墙体、单格移动、沿轴推箱与过关判定。
public enum SokobanEngine {
    public static func isInside(_ cell: SokobanCell, in level: SokobanLevel) -> Bool {
        cell.row >= 0 && cell.row < level.rowCount
            && cell.column >= 0 && cell.column < level.columns
    }

    public static func canMove(
        _ direction: SokobanDirection,
        in level: SokobanLevel,
        state: SokobanState
    ) -> Bool {
        let target = SokobanCell(
            row: state.player.row + direction.rowDelta,
            column: state.player.column + direction.columnDelta
        )
        guard isInside(target, in: level), !level.walls.contains(target) else { return false }
        guard state.boxes.contains(target) else { return true }

        let beyond = SokobanCell(
            row: target.row + direction.rowDelta,
            column: target.column + direction.columnDelta
        )
        return isInside(beyond, in: level)
            && !level.walls.contains(beyond)
            && !state.boxes.contains(beyond)
    }

    /// 尝试移动一步；被墙或箱子挡住时返回 nil。
    public static func moved(
        _ direction: SokobanDirection,
        in level: SokobanLevel,
        state: SokobanState
    ) -> SokobanState? {
        guard canMove(direction, in: level, state: state) else { return nil }

        let target = SokobanCell(
            row: state.player.row + direction.rowDelta,
            column: state.player.column + direction.columnDelta
        )
        var next = state
        next.player = target
        next.steps += 1

        if state.boxes.contains(target) {
            let beyond = SokobanCell(
                row: target.row + direction.rowDelta,
                column: target.column + direction.columnDelta
            )
            next.boxes.remove(target)
            next.boxes.insert(beyond)
            next.pushes += 1
        }
        return next
    }

    public static func isSolved(_ state: SokobanState, in level: SokobanLevel) -> Bool {
        state.boxes.isSubset(of: level.goals)
    }

    public static func boxesOnGoals(_ state: SokobanState, in level: SokobanLevel) -> Int {
        state.boxes.intersection(level.goals).count
    }
}