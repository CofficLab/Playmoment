import Foundation

/// 数独对局状态：选择、填数、擦除、悔棋与开新局。
@MainActor
public final class SudokuViewModel: ObservableObject {
    @Published public private(set) var puzzle: SudokuPuzzle
    @Published public private(set) var entries: [Int]
    @Published public private(set) var selectedIndex: Int?

    private var undoStack: [(index: Int, previousValue: Int)] = []

    public init(difficulty: SudokuDifficulty = .easy, seed: UInt64? = nil) {
        let puzzle = SudokuGenerator().makePuzzle(difficulty: difficulty, seed: seed)
        self.puzzle = puzzle
        entries = puzzle.givens
    }

    public var difficulty: SudokuDifficulty { puzzle.difficulty }

    public var isSolved: Bool { SudokuEngine.isComplete(entries) }

    public var statusText: String { isSolved ? "已完成" : "进行中" }

    public var conflictIndices: Set<Int> { SudokuEngine.conflicts(in: entries) }

    public var filledCount: Int {
        entries.reduce(0) { $0 + ($1 == 0 ? 0 : 1) }
    }

    public var canUndo: Bool { !undoStack.isEmpty }

    public var selectedValue: Int? {
        selectedIndex.map { entries[$0] }
    }

    /// 当前选中格可输入数字：非题目格且棋局未完成。
    public var selectedCanInput: Bool {
        guard let selectedIndex else { return false }
        return isEditable(selectedIndex)
    }

    public func value(at index: Int) -> Int {
        entries[index]
    }

    public func isGiven(_ index: Int) -> Bool {
        puzzle.isGiven(index)
    }

    public func isEditable(_ index: Int) -> Bool {
        !puzzle.isGiven(index) && !isSolved
    }

    public func isSelected(_ index: Int) -> Bool {
        selectedIndex == index
    }

    /// 与选中格同行、同列或同宫。
    public func sharesSelectionUnit(_ index: Int) -> Bool {
        guard let selectedIndex, index != selectedIndex else { return false }
        return SudokuEngine.row(of: index) == SudokuEngine.row(of: selectedIndex)
            || SudokuEngine.column(of: index) == SudokuEngine.column(of: selectedIndex)
            || SudokuEngine.box(of: index) == SudokuEngine.box(of: selectedIndex)
    }

    /// 与选中格数字相同（选中格非空）。
    public func sharesSelectedValue(_ index: Int) -> Bool {
        guard let selectedIndex, index != selectedIndex, entries[selectedIndex] != 0 else {
            return false
        }
        return entries[index] == entries[selectedIndex]
    }

    public func select(_ index: Int) {
        guard (0..<SudokuPuzzle.cellCount).contains(index) else { return }
        selectedIndex = index
    }

    public func input(_ digit: Int) {
        guard (1...9).contains(digit),
              let index = selectedIndex,
              isEditable(index),
              entries[index] != digit
        else { return }

        undoStack.append((index, entries[index]))
        entries[index] = digit
        if isSolved {
            selectedIndex = nil
        }
    }

    public func erase() {
        guard let index = selectedIndex, isEditable(index), entries[index] != 0 else { return }
        undoStack.append((index, entries[index]))
        entries[index] = 0
    }

    public func undo() {
        guard let entry = undoStack.popLast() else { return }
        entries[entry.index] = entry.previousValue
    }

    public func newGame(difficulty: SudokuDifficulty? = nil) {
        puzzle = SudokuGenerator().makePuzzle(difficulty: difficulty ?? puzzle.difficulty)
        entries = puzzle.givens
        selectedIndex = nil
        undoStack.removeAll()
    }
}