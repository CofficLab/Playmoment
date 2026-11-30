import Foundation
import Testing
@testable import PluginKlotskiPod

@Suite("Klotski engine")
struct KlotskiEngineTests {
    @Test func levelsAreValidLayouts() {
        for level in KlotskiLevel.levels {
            let pieces = level.pieces
            #expect(KlotskiEngine.isValidLayout(pieces), "\(level.name) 布局无效")

            let occupied = pieces.reduce(0) { $0 + $1.width * $1.height }
            #expect(occupied == 18, "\(level.name) 应占用 18 格")
            #expect(KlotskiEngine.rows * KlotskiEngine.columns - occupied == 2)

            let shapes = pieces.map { "\($0.width)x\($0.height)" }
            #expect(shapes.filter { $0 == "2x2" }.count == 1)
            #expect(shapes.filter { $0 == "2x1" }.count == 1)
            #expect(shapes.filter { $0 == "1x2" }.count == 4)
            #expect(shapes.filter { $0 == "1x1" }.count == 4)

            let cao = pieces.filter { $0.role == .cao }
            #expect(cao.count == 1)
            #expect(cao.first?.width == 2 && cao.first?.height == 2)
            #expect(!KlotskiEngine.isSolved(pieces))
        }
    }

    @Test func movesFollowTheEmptyCells() {
        let pieces = KlotskiLevel.classic.pieces

        #expect(KlotskiEngine.canMove("soldierA", .down, in: pieces))
        #expect(KlotskiEngine.canMove("soldierB", .down, in: pieces))
        #expect(KlotskiEngine.canMove("soldierC", .right, in: pieces))
        #expect(KlotskiEngine.canMove("soldierD", .left, in: pieces))

        #expect(!KlotskiEngine.canMove("soldierA", .up, in: pieces))
        #expect(!KlotskiEngine.canMove("soldierA", .left, in: pieces))
        #expect(!KlotskiEngine.canMove("cao", .down, in: pieces))
        #expect(!KlotskiEngine.canMove("guan", .down, in: pieces))
        #expect(!KlotskiEngine.canMove("cao", .up, in: pieces))

        let moved = KlotskiEngine.moved("soldierA", .down, in: pieces)
        #expect(moved?.first { $0.id == "soldierA" }?.row == 4)
        #expect(moved?.first { $0.id == "soldierA" }?.column == 1)
        #expect(moved.map(KlotskiEngine.isValidLayout) == true)
        #expect(KlotskiEngine.moved("soldierA", .up, in: pieces) == nil)
    }

    @Test func blocksCaoFromLeavingThroughAWall() {
        var pieces = KlotskiLevel.classic.pieces
        let index = try! #require(pieces.firstIndex { $0.role == .cao })
        pieces[index].row = KlotskiEngine.exitRow
        pieces[index].column = KlotskiEngine.exitColumn
        #expect(KlotskiEngine.isSolved(pieces))
        #expect(!KlotskiEngine.canMove("cao", .down, in: pieces))
        #expect(!KlotskiEngine.canMove("cao", .right, in: pieces))
    }

    @Test func everyLevelIsSolvable() throws {
        for level in KlotskiLevel.levels {
            let path = try #require(KlotskiSolver.solve(level.pieces), "\(level.name) 无解")
            #expect(!path.isEmpty)

            var current = level.pieces
            for (pieceID, direction) in path {
                let next = try #require(
                    KlotskiEngine.moved(pieceID, direction, in: current),
                    "\(level.name) 求解路径包含非法移动"
                )
                current = next
            }
            #expect(KlotskiEngine.isSolved(current), "\(level.name) 未能到达出口")

            print("\(level.name): \(path.count) moves")
        }
    }
}

@Suite("Klotski view model")
@MainActor
struct KlotskiViewModelTests {
    @Test func selectingAndMovingUpdatesCounts() {
        let viewModel = KlotskiViewModel()
        #expect(!viewModel.canUndo)
        #expect(viewModel.moveSelected(.down) == false)

        viewModel.select("soldierA")
        #expect(viewModel.selectedName == "兵甲")
        #expect(viewModel.canMove(.down))
        #expect(!viewModel.canMove(.up))

        #expect(viewModel.moveSelected(.down))
        #expect(viewModel.moveCount == 1)
        #expect(viewModel.pieces.first { $0.id == "soldierA" }?.row == 4)
        #expect(viewModel.canUndo)
    }

    @Test func undoAndRestartRestoreTheStart() {
        let viewModel = KlotskiViewModel()
        viewModel.select("soldierA")
        viewModel.moveSelected(.down)
        viewModel.select("soldierD")
        #expect(viewModel.moveSelected(.left))

        viewModel.undo()
        #expect(viewModel.moveCount == 1)
        #expect(viewModel.pieces.first { $0.id == "soldierD" }?.column == 3)

        viewModel.restart()
        #expect(viewModel.moveCount == 0)
        #expect(!viewModel.canUndo)
        #expect(viewModel.pieces == KlotskiLevel.classic.pieces)
    }

    @Test func switchingLevelsResetsTheBoard() {
        let viewModel = KlotskiViewModel()
        viewModel.select("soldierA")
        viewModel.moveSelected(.down)

        let command = try! #require(KlotskiLevel.levels.first { $0.id == "command" })
        viewModel.selectLevel(command)
        #expect(viewModel.level.id == "command")
        #expect(viewModel.pieces == command.pieces)
        #expect(viewModel.moveCount == 0)
        #expect(!viewModel.canUndo)
    }

    @Test func dragTranslatesIntoASingleCellMove() {
        let viewModel = KlotskiViewModel()
        #expect(viewModel.drag(pieceID: "soldierA", translation: CGSize(width: 4, height: 40), cellSize: 60))
        #expect(viewModel.pieces.first { $0.id == "soldierA" }?.row == 4)

        #expect(!viewModel.drag(pieceID: "cao", translation: CGSize(width: 40, height: 2), cellSize: 60))
        #expect(viewModel.moveCount == 1)
    }

    @Test func solvingEndsTheGameAndUndoReopensIt() throws {
        let viewModel = KlotskiViewModel()
        let path = try #require(KlotskiSolver.solve(KlotskiLevel.classic.pieces))
        for (pieceID, direction) in path {
            #expect(viewModel.move(direction, for: pieceID), "求解路径出现了无法执行的移动")
        }
        #expect(viewModel.isSolved)
        #expect(viewModel.moveCount == path.count)
        #expect(viewModel.selectedPieceID == nil)
        #expect(!viewModel.moveSelected(.down))

        viewModel.undo()
        #expect(!viewModel.isSolved)
        #expect(viewModel.moveCount == path.count - 1)
    }
}

/// 用形状（忽略棋子身份）对状态做归一化的广度优先求解器，仅用于验证关卡可解。
enum KlotskiSolver {
    static func solve(
        _ start: [KlotskiPiece],
        stateLimit: Int = 200_000
    ) -> [(pieceID: String, direction: KlotskiDirection)]? {
        var states: [[KlotskiPiece]] = [start]
        var parents: [Int?] = [nil]
        var moves: [(String, KlotskiDirection)?] = [nil]
        var visited: Set<String> = [key(start)]
        var head = 0

        while head < states.count, states.count < stateLimit {
            let state = states[head]
            if KlotskiEngine.isSolved(state) {
                return path(to: head, states: states, parents: parents, moves: moves)
            }

            for piece in state {
                for direction in KlotskiDirection.allCases {
                    guard let next = KlotskiEngine.moved(piece.id, direction, in: state) else {
                        continue
                    }
                    let nextKey = key(next)
                    guard visited.insert(nextKey).inserted else { continue }
                    states.append(next)
                    parents.append(head)
                    moves.append((piece.id, direction))
                }
            }
            head += 1
        }
        return nil
    }

    static func key(_ pieces: [KlotskiPiece]) -> String {
        pieces
            .map { "\($0.width)x\($0.height):\($0.row),\($0.column)" }
            .sorted()
            .joined(separator: "|")
    }

    private static func path(
        to index: Int,
        states: [[KlotskiPiece]],
        parents: [Int?],
        moves: [(String, KlotskiDirection)?]
    ) -> [(pieceID: String, direction: KlotskiDirection)] {
        var result: [(String, KlotskiDirection)] = []
        var current = index
        while let parent = parents[current], let move = moves[current] {
            result.append(move)
            current = parent
        }
        return result.reversed()
    }
}