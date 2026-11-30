import Testing
@testable import PluginSokobanPod

@Suite("Sokoban levels")
struct SokobanLevelTests {
    @Test("all levels tile the outer border with walls")
    func levelsAreEnclosed() {
        for level in SokobanLevel.levels {
            for row in 0..<level.rowCount {
                #expect(level.walls.contains(SokobanCell(row: row, column: 0)), "\(level.name) 左边")
                #expect(
                    level.walls.contains(SokobanCell(row: row, column: level.columns - 1)),
                    "\(level.name) 右边"
                )
            }
            for column in 0..<level.columns {
                #expect(level.walls.contains(SokobanCell(row: 0, column: column)), "\(level.name) 上边")
                #expect(
                    level.walls.contains(SokobanCell(row: level.rowCount - 1, column: column)),
                    "\(level.name) 下边"
                )
            }
        }
    }

    @Test("levels have unique ids and matching box and goal counts")
    func levelInvariants() {
        #expect(Set(SokobanLevel.levels.map(\.id)).count == SokobanLevel.levels.count)
        for level in SokobanLevel.levels {
            #expect(level.boxCount > 0)
            #expect(level.boxCount == level.goals.count)
            #expect(!level.walls.contains(level.startPlayer))
            #expect(!level.goals.contains(level.startPlayer))
            #expect(level.startBoxes.isDisjoint(with: level.goals))
        }
    }

    @Test("invalid maps are rejected")
    func invalidMapsAreRejected() {
        #expect(SokobanLevel(id: "empty", name: "空", map: []) == nil)
        #expect(SokobanLevel(id: "ragged", name: "不齐", map: ["###", "##"]) == nil)
        #expect(SokobanLevel(id: "no-player", name: "无玩家", map: ["###", "#$#", "###"]) == nil)
        #expect(
            SokobanLevel(id: "two-players", name: "双玩家", map: ["####", "#@@#", "####"]) == nil
        )
        #expect(
            SokobanLevel(id: "mismatch", name: "数量不符", map: ["#####", "#$..#", "#@  #", "#####"]) == nil
        )
    }

    @Test("every level is solvable")
    func everyLevelIsSolvable() throws {
        for level in SokobanLevel.levels {
            let path = try #require(
                SokobanSolver.solve(level, stateLimit: 400_000),
                "\(level.name) 无解"
            )
            var state = SokobanState.initial(for: level)
            for direction in path {
                state = try #require(SokobanEngine.moved(direction, in: level, state: state))
            }
            #expect(SokobanEngine.isSolved(state, in: level))
        }
    }
}

@Suite("Sokoban engine")
struct SokobanEngineTests {
    private let level = SokobanLevel.firstSteps

    @Test("walking onto open floor only counts a step")
    func walkingCountsSteps() throws {
        let start = SokobanState.initial(for: level)
        let next = try #require(SokobanEngine.moved(.up, in: level, state: start))
        #expect(next.player == SokobanCell(row: 2, column: 3))
        #expect(next.steps == 1)
        #expect(next.pushes == 0)
        #expect(next.boxes == start.boxes)
    }

    @Test("pushing moves the box and counts a push")
    func pushingCountsPushes() throws {
        let start = SokobanState(
            boxes: [SokobanCell(row: 2, column: 2)],
            player: SokobanCell(row: 2, column: 1)
        )
        let next = try #require(SokobanEngine.moved(.right, in: level, state: start))
        #expect(next.player == SokobanCell(row: 2, column: 2))
        #expect(next.boxes == [SokobanCell(row: 2, column: 3)])
        #expect(next.steps == 1)
        #expect(next.pushes == 1)
    }

    @Test("walls and stacked boxes block movement")
    func movementIsBlocked() {
        let wallPush = SokobanState(
            boxes: [SokobanCell(row: 2, column: 5)],
            player: SokobanCell(row: 2, column: 4)
        )
        #expect(!SokobanEngine.canMove(.right, in: level, state: wallPush))
        #expect(SokobanEngine.moved(.right, in: level, state: wallPush) == nil)

        let stacked = SokobanState(
            boxes: [SokobanCell(row: 2, column: 3), SokobanCell(row: 2, column: 4)],
            player: SokobanCell(row: 2, column: 2)
        )
        #expect(!SokobanEngine.canMove(.right, in: level, state: stacked))

        let wallWalk = SokobanState(
            boxes: [SokobanCell(row: 2, column: 2)],
            player: SokobanCell(row: 1, column: 1)
        )
        #expect(!SokobanEngine.canMove(.up, in: level, state: wallWalk))
        #expect(!SokobanEngine.canMove(.left, in: level, state: wallWalk))
    }

    @Test("boxes on every goal finish the level")
    func goalDetection() {
        let solved = SokobanState(
            boxes: [SokobanCell(row: 2, column: 4)],
            player: SokobanCell(row: 2, column: 3)
        )
        #expect(SokobanEngine.isSolved(solved, in: level))
        #expect(SokobanEngine.boxesOnGoals(solved, in: level) == 1)

        let running = SokobanState(
            boxes: [SokobanCell(row: 2, column: 4)],
            player: SokobanCell(row: 2, column: 3),
            steps: 9
        )
        #expect(SokobanEngine.boxesOnGoals(running, in: level) == 1)

        let offGoal = SokobanState.initial(for: level)
        #expect(!SokobanEngine.isSolved(offGoal, in: level))
        #expect(SokobanEngine.boxesOnGoals(offGoal, in: level) == 0)
    }
}

@Suite("Sokoban view model")
@MainActor
struct SokobanViewModelTests {
    @Test("initial state exposes level and counters")
    func initialState() {
        let viewModel = SokobanViewModel()
        #expect(viewModel.level.id == "first-steps")
        #expect(viewModel.steps == 0)
        #expect(viewModel.pushes == 0)
        #expect(viewModel.boxesOnGoals == 0)
        #expect(viewModel.statusText == "进行中")
        #expect(!viewModel.canUndo)
    }

    @Test("moving, undoing and restarting keep counters consistent")
    func moveUndoRestart() {
        let viewModel = SokobanViewModel()
        #expect(viewModel.move(.up))
        #expect(viewModel.steps == 1)
        #expect(viewModel.canUndo)

        viewModel.undo()
        #expect(viewModel.steps == 0)
        #expect(!viewModel.canUndo)

        #expect(viewModel.move(.left))
        #expect(viewModel.move(.left))
        #expect(viewModel.steps == 2)
        viewModel.restart()
        #expect(viewModel.steps == 0)
        #expect(viewModel.player == SokobanLevel.firstSteps.startPlayer)
        #expect(!viewModel.canUndo)
    }

    @Test("tapping an adjacent cell moves one step")
    func tapMoves() {
        let viewModel = SokobanViewModel()
        #expect(!viewModel.tap(row: 2, column: 2))
        #expect(viewModel.steps == 0)
        #expect(viewModel.tap(row: 4, column: 3))
        #expect(viewModel.player == SokobanCell(row: 4, column: 3))
        #expect(viewModel.steps == 1)
    }

    @Test("solving the first level locks further moves until undo")
    func solveFirstLevel() {
        let viewModel = SokobanViewModel()
        for direction in [SokobanDirection.down, .left, .left, .up, .up, .right, .right] {
            #expect(viewModel.move(direction), "\(direction.title)")
        }
        #expect(viewModel.isSolved)
        #expect(viewModel.statusText == "已完成")
        #expect(viewModel.steps == 7)
        #expect(viewModel.pushes == 2)
        #expect(viewModel.boxesOnGoals == 1)
        #expect(!viewModel.canMove(.left))
        #expect(!viewModel.move(.left))

        viewModel.undo()
        #expect(!viewModel.isSolved)
        #expect(viewModel.statusText == "进行中")
        #expect(viewModel.steps == 6)
        #expect(viewModel.pushes == 1)
    }

    @Test("switching level resets the board")
    func switchingLevels() {
        let viewModel = SokobanViewModel()
        _ = viewModel.move(.up)
        let turning = SokobanLevel.levels[2]
        viewModel.selectLevel(turning)
        #expect(viewModel.level.id == "turning")
        #expect(viewModel.steps == 0)
        #expect(viewModel.player == turning.startPlayer)
        #expect(!viewModel.canUndo)
    }
}

/// 测试用 BFS：以玩家位置 + 箱子集合为状态，证明关卡可解。
enum SokobanSolver {
    private struct Node {
        let state: SokobanState
        let parent: Int
        let direction: SokobanDirection?
    }

    static func solve(
        _ level: SokobanLevel,
        stateLimit: Int = 200_000
    ) -> [SokobanDirection]? {
        let start = SokobanState.initial(for: level)
        if SokobanEngine.isSolved(start, in: level) { return [] }

        var nodes = [Node(state: start, parent: -1, direction: nil)]
        var visited: Set<String> = [key(start)]
        var head = 0

        while head < nodes.count {
            let currentIndex = head
            let node = nodes[head]
            head += 1

            for direction in SokobanDirection.allCases {
                guard let next = SokobanEngine.moved(direction, in: level, state: node.state) else {
                    continue
                }
                let signature = key(next)
                guard visited.insert(signature).inserted else { continue }

                nodes.append(Node(state: next, parent: currentIndex, direction: direction))
                if SokobanEngine.isSolved(next, in: level) {
                    return path(in: nodes, endingAt: nodes.count - 1)
                }
                if nodes.count >= stateLimit { return nil }
            }
        }
        return nil
    }

    private static func path(in nodes: [Node], endingAt index: Int) -> [SokobanDirection] {
        var directions: [SokobanDirection] = []
        var cursor = index
        while nodes[cursor].parent >= 0 {
            if let direction = nodes[cursor].direction {
                directions.append(direction)
            }
            cursor = nodes[cursor].parent
        }
        return directions.reversed()
    }

    private static func key(_ state: SokobanState) -> String {
        let boxes = state.boxes
            .sorted()
            .map { "\($0.row),\($0.column)" }
            .joined(separator: ";")
        return "\(state.player.row),\(state.player.column)|\(boxes)"
    }
}