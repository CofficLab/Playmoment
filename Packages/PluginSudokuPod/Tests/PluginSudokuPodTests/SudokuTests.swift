import Testing
@testable import PluginSudokuPod

@Suite("数独引擎")
struct SudokuEngineTests {
    @Test("生成的题目合法、唯一解且题目与解一致")
    func generatedPuzzlesAreValidAndUnique() {
        let generator = SudokuGenerator()
        for difficulty in SudokuDifficulty.allCases {
            for seed in UInt64(1)...UInt64(4) {
                let puzzle = generator.makePuzzle(difficulty: difficulty, seed: seed)

                #expect(puzzle.difficulty == difficulty)
                #expect(puzzle.givens.count == 81)
                #expect(puzzle.solution.count == 81)
                #expect(SudokuEngine.isComplete(puzzle.solution))
                #expect(zip(puzzle.givens, puzzle.solution).allSatisfy { $0 == 0 || $0 == $1 })
                #expect(SudokuSolver.solve(puzzle.givens) == puzzle.solution)
                #expect(SudokuSolver.solutionCount(in: puzzle.givens, limit: 2) == 1)
                #expect(puzzle.givenCount >= 17)
                #expect(puzzle.givenCount <= 60)
            }
        }
    }

    @Test("相同种子生成相同题目，不同种子生成不同题目")
    func seededGenerationIsDeterministic() {
        let generator = SudokuGenerator()
        let first = generator.makePuzzle(difficulty: .medium, seed: 42)
        let again = generator.makePuzzle(difficulty: .medium, seed: 42)
        let other = generator.makePuzzle(difficulty: .medium, seed: 43)

        #expect(first.givens == again.givens)
        #expect(first.solution == again.solution)
        #expect(first.givens != other.givens)
    }

    @Test("行、列、宫与关联格计算")
    func geometry() {
        #expect(SudokuEngine.row(of: 40) == 4)
        #expect(SudokuEngine.column(of: 40) == 4)
        #expect(SudokuEngine.box(of: 40) == 4)
        #expect(SudokuEngine.peers(of: 40).count == 20)
        #expect(SudokuEngine.peers(of: 0).count == 20)
        #expect(!SudokuEngine.peers(of: 40).contains(40))
    }

    @Test("重复数字被识别为冲突")
    func conflictDetection() {
        var values = [Int](repeating: 0, count: 81)
        values[0] = 5
        values[8] = 5
        values[72] = 5
        let conflicts = SudokuEngine.conflicts(in: values)

        #expect(conflicts == [0, 8, 72])
        #expect(conflicts.contains(0))
        #expect(!SudokuEngine.isComplete(values))
    }

    @Test("合法完整棋盘无冲突且完成；空盘未完成")
    func completeness() {
        let solution = SudokuGenerator().makePuzzle(difficulty: .easy, seed: 9).solution
        #expect(SudokuEngine.conflicts(in: solution).isEmpty)
        #expect(SudokuEngine.isComplete(solution))
        #expect(!SudokuEngine.isComplete([Int](repeating: 0, count: 81)))
    }

    @Test("求解器拒绝非法棋盘")
    func solverRejectsInvalidBoard() {
        var values = [Int](repeating: 0, count: 81)
        values[0] = 1
        values[1] = 1
        #expect(SudokuSolver.solutionCount(in: values, limit: 2) == 0)
        #expect(SudokuSolver.solve(values) == nil)
    }
}

@Suite("数独对局")
@MainActor
struct SudokuViewModelTests {
    private func makeViewModel(seed: UInt64 = 7) -> SudokuViewModel {
        SudokuViewModel(difficulty: .easy, seed: seed)
    }

    private func firstGiven(in viewModel: SudokuViewModel) -> Int {
        (0..<81).first { viewModel.isGiven($0) }!
    }

    private func firstBlank(in viewModel: SudokuViewModel) -> Int {
        (0..<81).first { !viewModel.isGiven($0) }!
    }

    private func blankShareRow(with index: Int, in viewModel: SudokuViewModel) -> Int {
        let row = SudokuEngine.row(of: index)
        return (0..<81).first {
            SudokuEngine.row(of: $0) == row && !viewModel.isGiven($0)
        }!
    }

    @Test("题目格不可编辑也不能被填写")
    func givenCellsAreLocked() {
        let viewModel = makeViewModel()
        let given = firstGiven(in: viewModel)
        let original = viewModel.value(at: given)

        viewModel.select(given)
        viewModel.input(1)

        #expect(!viewModel.selectedCanInput)
        #expect(viewModel.value(at: given) == original)
        #expect(!viewModel.canUndo)
    }

    @Test("填数、悔棋与擦除")
    func inputUndoAndErase() {
        let viewModel = makeViewModel()
        let blank = firstBlank(in: viewModel)

        viewModel.select(blank)
        viewModel.input(3)
        #expect(viewModel.value(at: blank) == 3)
        #expect(viewModel.canUndo)
        #expect(viewModel.selectedCanInput)

        viewModel.undo()
        #expect(viewModel.value(at: blank) == 0)
        #expect(!viewModel.canUndo)

        viewModel.select(blank)
        viewModel.input(4)
        viewModel.erase()
        #expect(viewModel.value(at: blank) == 0)
        #expect(viewModel.canUndo)
    }

    @Test("重复数字标记冲突")
    func conflictingValuesAreFlagged() {
        let viewModel = makeViewModel()
        let given = firstGiven(in: viewModel)
        let blank = blankShareRow(with: given, in: viewModel)

        viewModel.select(blank)
        viewModel.input(viewModel.value(at: given))

        let conflicts = viewModel.conflictIndices
        #expect(conflicts.contains(blank))
        #expect(conflicts.contains(given))
    }

    @Test("按答案填满后判定完成，且不再接受输入")
    func completingPuzzle() {
        let viewModel = makeViewModel()
        for index in 0..<81 where viewModel.value(at: index) == 0 {
            viewModel.select(index)
            viewModel.input(viewModel.puzzle.solution[index])
        }

        #expect(viewModel.isSolved)
        #expect(viewModel.statusText == "已完成")
        #expect(viewModel.selectedIndex == nil)
        #expect(viewModel.filledCount == 81)

        viewModel.select(0)
        #expect(!viewModel.selectedCanInput)
    }

    @Test("新局按新难度生成并清空历史")
    func newGameResetsState() {
        let viewModel = makeViewModel()
        let blank = firstBlank(in: viewModel)
        viewModel.select(blank)
        viewModel.input(viewModel.puzzle.solution[blank])

        viewModel.newGame(difficulty: .hard)

        #expect(viewModel.difficulty == .hard)
        #expect(viewModel.filledCount == viewModel.puzzle.givenCount)
        #expect(viewModel.selectedIndex == nil)
        #expect(!viewModel.canUndo)
        #expect(viewModel.statusText == "进行中")
    }

    @Test("选择变化会更新关联高亮")
    func selectionHighlightsPeers() {
        let viewModel = makeViewModel()
        let given = firstGiven(in: viewModel)
        viewModel.select(given)

        let peer = SudokuEngine.peers(of: given).first!
        let unrelated = (0..<81).first {
            $0 != given && !SudokuEngine.peers(of: given).contains($0)
        }!

        #expect(viewModel.isSelected(given))
        #expect(viewModel.sharesSelectionUnit(peer))
        #expect(!viewModel.sharesSelectionUnit(unrelated))
    }
}