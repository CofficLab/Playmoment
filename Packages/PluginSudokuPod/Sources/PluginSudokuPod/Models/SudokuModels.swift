import Foundation

/// 数独难度与目标挖空程度。
public enum SudokuDifficulty: String, CaseIterable, Identifiable, Sendable {
    case easy
    case medium
    case hard

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .easy: "简单"
        case .medium: "中等"
        case .hard: "困难"
        }
    }

    /// 挖空目标保留的题目数字数量；为保证唯一解，实际数量可能略多于目标。
    var targetGivens: Int {
        switch self {
        case .easy: 40
        case .medium: 30
        case .hard: 25
        }
    }
}

/// 一局数独：题目（空格为 0）与唯一解。
public struct SudokuPuzzle: Sendable {
    public static let size = 9
    public static let cellCount = size * size

    public let difficulty: SudokuDifficulty
    public let givens: [Int]
    public let solution: [Int]

    public init(difficulty: SudokuDifficulty, givens: [Int], solution: [Int]) {
        precondition(givens.count == Self.cellCount, "题目必须包含 81 格")
        precondition(solution.count == Self.cellCount, "答案必须包含 81 格")
        self.difficulty = difficulty
        self.givens = givens
        self.solution = solution
    }

    public var givenCount: Int {
        givens.reduce(0) { $0 + ($1 == 0 ? 0 : 1) }
    }

    public func isGiven(_ index: Int) -> Bool {
        givens[index] != 0
    }
}

/// 棋盘坐标与规则判断。
public enum SudokuEngine {
    public static func row(of index: Int) -> Int {
        index / SudokuPuzzle.size
    }

    public static func column(of index: Int) -> Int {
        index % SudokuPuzzle.size
    }

    public static func box(of index: Int) -> Int {
        (row(of: index) / 3) * 3 + column(of: index) / 3
    }

    /// 与指定格同行、同列或同宫的其余格子，共 20 个。
    public static func peers(of index: Int) -> [Int] {
        let targetRow = row(of: index)
        let targetColumn = column(of: index)
        let targetBox = box(of: index)
        return (0..<SudokuPuzzle.cellCount).filter { other in
            other != index && (
                row(of: other) == targetRow
                    || column(of: other) == targetColumn
                    || box(of: other) == targetBox
            )
        }
    }

    /// 返回同行 / 同列 / 同宫中数字重复的格子下标。
    public static func conflicts(in values: [Int]) -> Set<Int> {
        guard values.count == SudokuPuzzle.cellCount else { return [] }
        var result: Set<Int> = []
        for unit in units {
            var groups: [Int: [Int]] = [:]
            for index in unit where values[index] != 0 {
                groups[values[index], default: []].append(index)
            }
            for indices in groups.values where indices.count > 1 {
                result.formUnion(indices)
            }
        }
        return result
    }

    /// 81 格全部填有 1...9 且无冲突。
    public static func isComplete(_ values: [Int]) -> Bool {
        values.count == SudokuPuzzle.cellCount
            && values.allSatisfy { (1...9).contains($0) }
            && conflicts(in: values).isEmpty
    }

    static let units: [[Int]] = {
        var units: [[Int]] = []
        for row in 0..<9 {
            units.append((0..<9).map { row * 9 + $0 })
        }
        for column in 0..<9 {
            units.append((0..<9).map { $0 * 9 + column })
        }
        for boxRow in 0..<3 {
            for boxColumn in 0..<3 {
                var unit: [Int] = []
                for row in 0..<3 {
                    for column in 0..<3 {
                        unit.append((boxRow * 3 + row) * 9 + boxColumn * 3 + column)
                    }
                }
                units.append(unit)
            }
        }
        return units
    }()
}