import Foundation

@MainActor
extension MinesweeperViewModel {
    func reviewNumberFriends() {
        guard gameState != .notStarted else {
            hint = MinesweeperHint(
                action: .observeMore,
                row: nil,
                col: nil,
                message: "先打开一块草地，再一起看数字朋友。",
                explanationSteps: [
                    "第一步一定安全。",
                    "打开后，数字会告诉你旁边可能有几个惊喜点。",
                ]
            )
            return
        }

        let summary = numberFriendSummary()
        hint = MinesweeperHint(
            action: .observeMore,
            row: nil,
            col: nil,
            message: "再看一次数字朋友：已经看到 \(summary.numberedCells) 个数字，\(summary.completedNumbers) 个已经配齐小旗。",
            explanationSteps: summary.steps
        )
    }

    private func numberFriendSummary() -> (numberedCells: Int, completedNumbers: Int, steps: [String]) {
        var numberedCells = 0
        var completedNumbers = 0
        var waitingNumbers = 0
        var bestFocus: (row: Int, col: Int, flags: Int, hidden: Int, needed: Int)?

        for row in 0..<rows {
            for col in 0..<cols where grid[row][col].state == .revealed && grid[row][col].adjacentMines > 0 {
                numberedCells += 1
                let flags = flaggedNeighborCount(row: row, col: col)
                let hidden = hiddenNeighborCount(row: row, col: col)
                let needed = max(0, grid[row][col].adjacentMines - flags)

                if flags == grid[row][col].adjacentMines {
                    completedNumbers += 1
                } else if hidden > 0 {
                    waitingNumbers += 1
                    if bestFocus == nil || needed < bestFocus!.needed {
                        bestFocus = (row, col, flags, hidden, needed)
                    }
                }
            }
        }

        var steps = [
            "先找已经打开的数字，再数它旁边的小旗。",
            "小旗数量和数字一样时，其他旁边草地就更安全。",
        ]

        if let focus = bestFocus {
            steps.append("\(focus.row + 1) 行 \(focus.col + 1) 列还差 \(focus.needed) 面小旗，旁边还有 \(focus.hidden) 块草地可以观察。")
        } else if numberedCells == 0 {
            steps.append("现在还没有数字朋友，先打开一块安全草地。")
        } else {
            steps.append("当前看到的数字朋友都已经配齐或没有可观察草地。")
        }

        if waitingNumbers > 0 {
            steps.append("还有 \(waitingNumbers) 个数字朋友值得再看一眼。")
        }

        return (numberedCells, completedNumbers, steps)
    }

    private func flaggedNeighborCount(row: Int, col: Int) -> Int {
        neighborCells(row: row, col: col)
            .filter { $0.state == .flagged }
            .count
    }

    private func hiddenNeighborCount(row: Int, col: Int) -> Int {
        neighborCells(row: row, col: col)
            .filter { $0.state == .hidden }
            .count
    }

    private func neighborCells(row: Int, col: Int) -> [Cell] {
        var cells: [Cell] = []
        for nearbyRow in max(0, row - 1)...min(rows - 1, row + 1) {
            for nearbyCol in max(0, col - 1)...min(cols - 1, col + 1) where !(nearbyRow == row && nearbyCol == col) {
                cells.append(grid[nearbyRow][nearbyCol])
            }
        }
        return cells
    }
}
