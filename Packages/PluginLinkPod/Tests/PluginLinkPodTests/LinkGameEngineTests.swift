import Foundation
import Testing

@testable import PluginLinkPod

/// 连连看寻路：0 拐 / 1 拐 / 2 拐，以及各种非法情形
@Suite("LinkGameEngine / 寻路")
struct LinkGameEnginePathTests {
    // MARK: - 基础校验

    @Test("起点等于终点时无路径")
    func sameStartAndEndHasNoPath() {
        let grid = LinkGrid.allUnique(rows: 3, cols: 3)
        let point = LinkGrid.point(1, 1)

        #expect(LinkGameEngine.findPath(grid: grid, start: point, end: point) == nil)
    }

    @Test("内容不同的两点无法相连")
    func mismatchedContentHasNoPath() {
        let grid = LinkGrid.make(rows: 3, cols: 3, contents: ["A", "B", "C", "D", "E", "F", "G", "H", "I"])

        let path = LinkGameEngine.findPath(
            grid: grid, start: LinkGrid.point(0, 0), end: LinkGrid.point(0, 1)
        )

        #expect(path == nil)
    }

    @Test("越界起点或终点返回 nil")
    func outOfBoundsPointsReturnNil() {
        let grid = LinkGrid.make(rows: 3, cols: 3, contents: Array(repeating: "A", count: 9))

        #expect(LinkGameEngine.findPath(grid: grid, start: LinkGrid.point(-1, 0), end: LinkGrid.point(0, 0)) == nil)
        #expect(LinkGameEngine.findPath(grid: grid, start: LinkGrid.point(0, 0), end: LinkGrid.point(3, 0)) == nil)
        #expect(LinkGameEngine.findPath(grid: grid, start: LinkGrid.point(0, 0), end: LinkGrid.point(0, 5)) == nil)
    }

    // MARK: - 0 拐：直线相连

    @Test("同行相邻可直接相连")
    func adjacentHorizontalPairConnects() {
        let grid = LinkGrid.make(
            rows: 2, cols: 3,
            contents: ["A", "A", "X", "X", "X", "X"]
        )

        let path = LinkGameEngine.findPath(
            grid: grid, start: LinkGrid.point(0, 0), end: LinkGrid.point(0, 1)
        )

        #expect(path == [LinkGrid.point(0, 0), LinkGrid.point(0, 1)])
    }

    @Test("同行隔一格且中间已消除可相连")
    func horizontalPathThroughClearedCell() {
        let grid = LinkGrid.make(
            rows: 1, cols: 3,
            contents: ["A", "X", "A"],
            matched: [LinkGrid.point(0, 1)]
        )

        let path = LinkGameEngine.findPath(
            grid: grid, start: LinkGrid.point(0, 0), end: LinkGrid.point(0, 2)
        )

        #expect(path == [LinkGrid.point(0, 0), LinkGrid.point(0, 2)])
    }

    @Test("同行但中间未消除则无法直连")
    func horizontalPathBlockedByActiveCell() {
        let grid = LinkGrid.make(rows: 1, cols: 3, contents: ["A", "X", "A"])

        #expect(
            LinkGameEngine.findPath(
                grid: grid, start: LinkGrid.point(0, 0), end: LinkGrid.point(0, 2)
            ) == nil
        )
    }

    @Test("同列隔格且中间已消除可直连")
    func verticalPathThroughClearedCell() {
        let grid = LinkGrid.make(
            rows: 3, cols: 1,
            contents: ["A", "X", "A"],
            matched: [LinkGrid.point(1, 0)]
        )

        let path = LinkGameEngine.findPath(
            grid: grid, start: LinkGrid.point(0, 0), end: LinkGrid.point(2, 0)
        )

        #expect(path == [LinkGrid.point(0, 0), LinkGrid.point(2, 0)])
    }

    @Test("同内容但中间未消除时不可直连")
    func identicalContentStillNeedsClearedMiddle() {
        // 引擎的 isPassable 只放行「已消除格」与首尾两点，
        // 因此内容相同并不足以直连——中间必须是空格。
        let grid = LinkGrid.make(rows: 1, cols: 3, contents: ["A", "A", "A"])

        #expect(
            LinkGameEngine.findPath(
                grid: grid, start: LinkGrid.point(0, 0), end: LinkGrid.point(0, 2)
            ) == nil
        )
    }

    @Test("直连成立时返回最短的两点，不绕路")
    func straightPathIsMinimal() {
        let grid = LinkGrid.make(
            rows: 1, cols: 3,
            contents: ["A", "X", "A"],
            matched: [LinkGrid.point(0, 1)]
        )

        let path = LinkGameEngine.findPath(
            grid: grid, start: LinkGrid.point(0, 0), end: LinkGrid.point(0, 2)
        )

        #expect(path?.count == 2)
    }

    // MARK: - 1 拐

    @Test("拐角已消除时形成 1 拐路径")
    func oneTurnPathThroughClearedCorner() throws {
        //  0 1 2
        // A X X   拐角 (0,1) 已消除
        // X X A
        // 引擎优先走「先横后纵」的拐角 (0,2)。
        // 注意：拐角本身已消除还不够，(0,0)→(0,2) 段内的 (0,1) 也必须已消除，
        // 否则 isLineClear 判定该段不通。
        let grid = LinkGrid.make(
            rows: 3, cols: 3,
            contents: ["A", "X", "X", "X", "X", "X", "X", "X", "A"],
            matched: [LinkGrid.point(0, 1), LinkGrid.point(0, 2), LinkGrid.point(1, 2)]
        )

        let start = LinkGrid.point(0, 0)
        let end = LinkGrid.point(2, 2)
        let found = LinkGameEngine.findPath(grid: grid, start: start, end: end)

        let path = try #require(found)
        #expect(path.count == 3)
        #expect(LinkGrid.isContiguousPath(path, in: grid, start: start, end: end))
    }

    @Test("拐角已消除但段内仍有未消除格时不连通")
    func oneTurnCornerClearedButSegmentBlocked() {
        // 只清 (0,2) 而不清 (0,1)：(0,0)→(0,2) 段被 (0,1) 挡住
        let grid = LinkGrid.make(
            rows: 3, cols: 3,
            contents: ["A", "X", "X", "X", "X", "X", "X", "X", "A"],
            matched: [LinkGrid.point(0, 2)]
        )

        #expect(
            LinkGameEngine.findPath(
                grid: grid, start: LinkGrid.point(0, 0), end: LinkGrid.point(2, 2)
            ) == nil
        )
    }

    @Test("拐角未消除时无法 1 拐连接")
    func oneTurnBlockedByActiveCorner() {
        //  0 1 2
        // A B X   拐角 (0,1) 是未消除的 B
        // X X A
        let grid = LinkGrid.make(
            rows: 3, cols: 3,
            contents: ["A", "B", "X", "X", "X", "X", "X", "X", "A"]
        )

        #expect(
            LinkGameEngine.findPath(
                grid: grid, start: LinkGrid.point(0, 0), end: LinkGrid.point(2, 2)
            ) == nil
        )
    }

    @Test("两个可能拐角均不可通行时无法 1 拐连接")
    func bothCornersBlocked() {
        let grid = LinkGrid.make(
            rows: 2, cols: 2,
            contents: ["A", "B", "B", "A"]
        )

        #expect(
            LinkGameEngine.findPath(
                grid: grid, start: LinkGrid.point(0, 0), end: LinkGrid.point(1, 1)
            ) == nil
        )
    }

    // MARK: - 2 拐

    @Test("绕行两段已消除通道可连接对角两点")
    func twoTurnPathThroughLShapedCorridor() throws {
        //  0 1 2
        // A # #      通道：(0,1) → (0,2) → (1,2)
        // X X #
        // X X A      终点 (2,2)
        let grid = LinkGrid.fromMatrix([
            "A##",
            "XX#",
            "XXA",
        ])

        let start = LinkGrid.point(0, 0)
        let end = LinkGrid.point(2, 2)
        let found = LinkGameEngine.findPath(grid: grid, start: start, end: end)

        let path = try #require(found, "L 形通道应能连通对角两点")
        #expect(LinkGrid.isContiguousPath(path, in: grid, start: start, end: end))
        // 通道从 (0,0) 先横到 (0,2) 再纵到 (2,2)，实为 1 拐而非 2 拐
        #expect(path == [LinkGrid.point(0, 0), LinkGrid.point(0, 2), LinkGrid.point(2, 2)])
    }

    @Test("通道被未消除格截断时无法连接")
    func twoTurnPathBlockedMidway() {
        // 把 (0,1) 换成未消除的 B，通道即被截断
        let grid = LinkGrid.fromMatrix([
            "AB#",
            "XX#",
            "XXA",
        ])

        #expect(
            LinkGameEngine.findPath(
                grid: grid, start: LinkGrid.point(0, 0), end: LinkGrid.point(2, 2)
            ) == nil
        )
    }

    @Test("绕行路径优先于不存在的直连，且拐点数不超过 2")
    func twoTurnPathRespectsTurnLimit() throws {
        let grid = LinkGrid.fromMatrix([
            "A##",
            "XX#",
            "XXA",
        ])

        let start = LinkGrid.point(0, 0)
        let end = LinkGrid.point(2, 2)
        let path = try #require(LinkGameEngine.findPath(grid: grid, start: start, end: end))

        // 拐点数 = 相邻段方向变化次数
        var turns = 0
        for index in 1..<(path.count - 1) {
            let prev = path[index - 1]
            let cur = path[index]
            let next = path[index + 1]
            let beforeHorizontal = prev.r == cur.r
            let afterHorizontal = cur.r == next.r
            if beforeHorizontal != afterHorizontal { turns += 1 }
        }
        #expect(turns <= 2)
    }

    @Test("多处通道时结果稳定可复现")
    func pathFindingIsDeterministic() {
        let grid = LinkGrid.fromMatrix([
            "A##",
            "XX#",
            "XXA",
        ])

        let start = LinkGrid.point(0, 0)
        let end = LinkGrid.point(2, 2)
        let first = LinkGameEngine.findPath(grid: grid, start: start, end: end)
        let second = LinkGameEngine.findPath(grid: grid, start: start, end: end)

        #expect(first == second)
    }

    // MARK: - 路径质量保证

    @Test("任意找到的路径都满足连通性与通行性")
    func everyFoundPathIsValid() {
        // 遍历多种布局，凡是找到路径的都必须是合法折线路径
        let layouts: [[String]] = [
            ["A##", "XX#", "XXA"],
            ["AAA", "XXX", "XXX"],
            ["A#A", "XXX", "###"],
            ["A##A", "XXXX", "XXXX"],
            ["AXA", "XXX", "XXX"],
        ]

        for layout in layouts {
            let grid = LinkGrid.fromMatrix(layout)
            let height = layout.count
            let width = layout[0].count

            for r1 in 0..<height {
                for c1 in 0..<width {
                    for r2 in 0..<height {
                        for c2 in 0..<width {
                            let start = GridPoint(r: r1, c: c1)
                            let end = GridPoint(r: r2, c: c2)
                            guard start != end else { continue }

                            if let path = LinkGameEngine.findPath(grid: grid, start: start, end: end) {
                                #expect(
                                    LinkGrid.isContiguousPath(path, in: grid, start: start, end: end),
                                    "布局 \(layout) 下 \(start)->\(end) 的路径 \(path) 不合法"
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}

/// 是否还有可连的对子
@Suite("LinkGameEngine / 可用走法")
struct LinkGameEngineAvailableMovesTests {
    @Test("存在直连同内容对子时判定有可用走法")
    func adjacentPairCountsAsAvailableMove() {
        let grid = LinkGrid.make(rows: 2, cols: 2, contents: ["A", "A", "X", "X"])

        #expect(LinkGameEngine.hasAvailableMoves(grid: grid))
    }

    @Test("内容两两不同时判定无可用走法")
    func uniqueContentsHaveNoMoves() {
        let grid = LinkGrid.allUnique(rows: 3, cols: 3)

        #expect(LinkGameEngine.hasAvailableMoves(grid: grid) == false)
    }

    @Test("全部消除后无可用走法")
    func fullyMatchedBoardHasNoMoves() {
        let grid = LinkGrid.make(
            rows: 2, cols: 2,
            contents: ["A", "A", "A", "A"],
            matched: Set([GridPoint(r: 0, c: 0), GridPoint(r: 0, c: 1), GridPoint(r: 1, c: 0), GridPoint(r: 1, c: 1)])
        )

        #expect(LinkGameEngine.hasAvailableMoves(grid: grid) == false)
    }

    @Test("内容重复但被未消除格完全隔开时无可用走法")
    func identicalContentsFullyBlocked() {
        // 两个 A 分处对角，中间没有任何已消除格
        let grid = LinkGrid.make(
            rows: 2, cols: 2,
            contents: ["A", "B", "B", "A"]
        )

        #expect(LinkGameEngine.hasAvailableMoves(grid: grid) == false)
    }

    @Test("单格棋盘无可用走法")
    func singleTileHasNoMoves() {
        let grid = LinkGrid.make(rows: 1, cols: 1, contents: ["A"])

        #expect(LinkGameEngine.hasAvailableMoves(grid: grid) == false)
    }

    @Test("清空一张棋盘后仍有走法则判定为有")
    func clearingOnePairLeavesMovesAvailable() {
        let grid = LinkGrid.make(
            rows: 2, cols: 3,
            contents: ["A", "A", "B", "B", "C", "D"],
            matched: Set([GridPoint(r: 0, c: 0), GridPoint(r: 0, c: 1)])
        )

        #expect(LinkGameEngine.hasAvailableMoves(grid: grid))
    }

    @Test("hasAvailableMoves 与 findPath 的判定一致")
    func availabilityMatchesPathFinding() {
        let grid = LinkGrid.fromMatrix([
            "AB#",
            "XX#",
            "XXA",
        ])

        // 手工枚举所有未消除的同内容对，确认与引擎判定一致
        var hasPair = false
        var points: [(GridPoint, GridPoint)] = []
        for r in 0..<3 {
            for c in 0..<3 where !grid[r][c].isMatched {
                points.append((GridPoint(r: r, c: c), GridPoint(r: r, c: c)))
            }
        }
        var indices: [Int] = []
        for (index, _) in points.enumerated() { indices.append(index) }

        for i in indices {
            for j in indices where j > i {
                let (p1, _) = points[i]
                let (p2, _) = points[j]
                guard grid[p1.r][p1.c].content == grid[p2.r][p2.c].content else { continue }
                if LinkGameEngine.findPath(grid: grid, start: p1, end: p2) != nil {
                    hasPair = true
                }
            }
        }

        #expect(LinkGameEngine.hasAvailableMoves(grid: grid) == hasPair)
    }
}
