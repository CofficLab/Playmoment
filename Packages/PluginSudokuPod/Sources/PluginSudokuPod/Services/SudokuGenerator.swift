import Foundation

/// 生成唯一解数独：随机变换基准终盘，再随机挖空并校验唯一解。
public struct SudokuGenerator: Sendable {
    public init() {}

    public func makePuzzle(difficulty: SudokuDifficulty, seed: UInt64? = nil) -> SudokuPuzzle {
        var rng = SplitMix64(seed: seed ?? UInt64.random(in: UInt64.min...UInt64.max))
        let solution = Self.randomSolution(using: &rng)
        var givens = solution
        var remaining = SudokuPuzzle.cellCount
        let target = max(difficulty.targetGivens, 17)

        var positions = Array(0..<SudokuPuzzle.cellCount)
        positions.shuffle(using: &rng)

        for position in positions {
            guard remaining > target else { break }
            let value = givens[position]
            givens[position] = 0
            if SudokuSolver.solutionCount(in: givens, limit: 2) == 1 {
                remaining -= 1
            } else {
                givens[position] = value
            }
        }

        return SudokuPuzzle(difficulty: difficulty, givens: givens, solution: solution)
    }

    /// 基准盘的合法终盘，经数字置换、行 / 列带内重排、行列带重排与转置随机化。
    private static func randomSolution(using rng: inout SplitMix64) -> [Int] {
        let base: [Int] = (0..<SudokuPuzzle.cellCount).map { index in
            let row = index / 9
            let column = index % 9
            return (row * 3 + row / 3 + column) % 9 + 1
        }

        var digitMap = Array(1...9)
        digitMap.shuffle(using: &rng)

        var rowOrder: [Int] = []
        for band in [0, 1, 2].shuffled(using: &rng) {
            var rows = [band * 3, band * 3 + 1, band * 3 + 2]
            rows.shuffle(using: &rng)
            rowOrder.append(contentsOf: rows)
        }

        var columnOrder: [Int] = []
        for stack in [0, 1, 2].shuffled(using: &rng) {
            var columns = [stack * 3, stack * 3 + 1, stack * 3 + 2]
            columns.shuffle(using: &rng)
            columnOrder.append(contentsOf: columns)
        }

        let transposed = Bool.random(using: &rng)

        var solution = [Int](repeating: 0, count: SudokuPuzzle.cellCount)
        for row in 0..<9 {
            for column in 0..<9 {
                let baseRow = transposed ? columnOrder[column] : rowOrder[row]
                let baseColumn = transposed ? rowOrder[row] : columnOrder[column]
                solution[row * 9 + column] = digitMap[base[baseRow * 9 + baseColumn] - 1]
            }
        }
        return solution
    }
}

/// 位掩码 + MRV 回溯求解器，用于校验唯一解与测试。
enum SudokuSolver {
    static func solutionCount(in values: [Int], limit: Int = 2) -> Int {
        search(in: values, limit: limit).count
    }

    static func solve(_ values: [Int]) -> [Int]? {
        search(in: values, limit: 1).first
    }

    private static func search(in values: [Int], limit: Int) -> (count: Int, first: [Int]?) {
        guard values.count == SudokuPuzzle.cellCount, limit > 0 else { return (0, nil) }

        var grid = values
        var rows = [UInt16](repeating: 0, count: 9)
        var columns = [UInt16](repeating: 0, count: 9)
        var boxes = [UInt16](repeating: 0, count: 9)

        for index in 0..<SudokuPuzzle.cellCount where grid[index] != 0 {
            let value = grid[index]
            guard (1...9).contains(value) else { return (0, nil) }
            let bit = UInt16(1) << UInt16(value - 1)
            let row = index / 9
            let column = index % 9
            let box = (row / 3) * 3 + column / 3
            if rows[row] & bit != 0 || columns[column] & bit != 0 || boxes[box] & bit != 0 {
                return (0, nil)
            }
            rows[row] |= bit
            columns[column] |= bit
            boxes[box] |= bit
        }

        var count = 0
        var first: [Int]?

        func backtrack() {
            if count >= limit { return }

            var targetIndex = -1
            var targetMask: UInt16 = 0
            var targetCount = 10

            for index in 0..<SudokuPuzzle.cellCount where grid[index] == 0 {
                let row = index / 9
                let column = index % 9
                let box = (row / 3) * 3 + column / 3
                let mask = ~(rows[row] | columns[column] | boxes[box]) & 0x1FF
                let candidates = mask.nonzeroBitCount
                if candidates == 0 { return }
                if candidates < targetCount {
                    targetIndex = index
                    targetMask = mask
                    targetCount = candidates
                    if candidates == 1 { break }
                }
            }

            guard targetIndex >= 0 else {
                count += 1
                if first == nil { first = grid }
                return
            }

            let row = targetIndex / 9
            let column = targetIndex % 9
            let box = (row / 3) * 3 + column / 3
            var mask = targetMask
            while mask != 0 {
                let bit = mask & (~mask &+ 1)
                mask &= mask &- 1

                grid[targetIndex] = bit.trailingZeroBitCount + 1
                rows[row] |= bit
                columns[column] |= bit
                boxes[box] |= bit

                backtrack()

                rows[row] &= ~bit
                columns[column] &= ~bit
                boxes[box] &= ~bit
                grid[targetIndex] = 0

                if count >= limit { return }
            }
        }

        backtrack()
        return (count, first)
    }
}

/// 可复现的伪随机源，供测试固定题目。
struct SplitMix64: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}