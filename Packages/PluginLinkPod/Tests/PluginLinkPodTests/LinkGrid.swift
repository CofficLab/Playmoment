import Foundation

@testable import PluginLinkPod

/// 测试用棋盘构造辅助。
///
/// 连连看的核心规则：**路径只能经过「已消除（isMatched）」的格子或首尾两点**，
/// 且最多拐 2 次弯。因此断言前必须明确指定哪些格子是可通行的空地。
enum LinkGrid {
    /// 生成一个 `rows x cols` 的棋盘，`contents` 按时序填充，其余格子用占位符。
    ///
    /// - Parameters:
    ///   - rows: 行数
    ///   - cols: 列数
    ///   - contents: 按行优先顺序给出的内容数组，长度须为 rows*cols
    ///   - matched: 需要标记为已消除的坐标集合
    static func make(
        rows: Int,
        cols: Int,
        contents: [String],
        matched: Set<GridPoint> = []
    ) -> [[LinkGameTile]] {
        precondition(contents.count == rows * cols, "内容数量与棋盘尺寸不匹配")

        var grid: [[LinkGameTile]] = []
        var index = 0
        for r in 0..<rows {
            var row: [LinkGameTile] = []
            for c in 0..<cols {
                let point = GridPoint(r: r, c: c)
                row.append(
                    LinkGameTile(
                        id: deterministicID(row: r, col: c),
                        content: contents[index],
                        isMatched: matched.contains(point),
                        row: r,
                        col: c
                    )
                )
                index += 1
            }
            grid.append(row)
        }
        return grid
    }

    /// 生成全空棋盘：所有格子内容互不相同，用于「没有可连对子」的负例。
    static func allUnique(rows: Int, cols: Int) -> [[LinkGameTile]] {
        make(rows: rows, cols: cols, contents: (0..<(rows * cols)).map { "u\($0)" })
    }

    /// 用字符矩阵构造棋盘，`#` 表示该格已消除（可通行），字母表示内容。
    ///
    /// 例：`LinkGrid.fromMatrix(["A#B", "#C#"])`
    static func fromMatrix(_ rows: [String], cleared: Character = "#") -> [[LinkGameTile]] {
        let height = rows.count
        let width = rows[0].count

        var contents: [String] = []
        var matched: Set<GridPoint> = []
        for (r, row) in rows.enumerated() {
            for (c, ch) in row.enumerated() {
                if ch == cleared {
                    matched.insert(GridPoint(r: r, c: c))
                    contents.append("")  // 内容不参与通行性判断
                } else {
                    contents.append(String(ch))
                }
            }
        }
        return make(rows: height, cols: width, contents: contents, matched: matched)
    }

    /// 基于坐标生成稳定 UUID，使不同用例之间的 tile id 不随机。
    private static func deterministicID(row: Int, col: Int) -> UUID {
        var bytes = [UInt8](repeating: 0, count: 16)
        bytes[0] = UInt8(row & 0xFF)
        bytes[1] = UInt8(col & 0xFF)
        bytes[15] = 0x01  // 固定 version/variant 位，避免与随机 UUID 混淆
        return UUID(uuid: (
            bytes[0], bytes[1], bytes[2], bytes[3],
            bytes[4], bytes[5], bytes[6], bytes[7],
            bytes[8], bytes[9], bytes[10], bytes[11],
            bytes[12], bytes[13], bytes[14], bytes[15]
        ))
    }

    static func point(_ r: Int, _ c: Int) -> GridPoint {
        GridPoint(r: r, c: c)
    }

    /// 断言一条路径合法：首尾正确、每对相邻点共线、且中间格均可通行。
    static func isContiguousPath(
        _ path: [GridPoint],
        in grid: [[LinkGameTile]],
        start: GridPoint,
        end: GridPoint
    ) -> Bool {
        guard let first = path.first, let last = path.last else { return false }
        guard first == start, last == end else { return false }
        guard path.count >= 2, path.count <= 4 else { return false }  // 最多 2 拐 → 最多 4 点

        // 每对相邻点必须共线（横或纵），且拐点不超过 2
        for index in 1..<path.count {
            let a = path[index - 1]
            let b = path[index]
            guard a.r == b.r || a.c == b.c else { return false }

            // 中间格子必须可通行
            let stepR = a.r == b.r ? 0 : (b.r > a.r ? 1 : -1)
            let stepC = a.c == b.c ? 0 : (b.c > a.c ? 1 : -1)
            var r = a.r + stepR
            var c = a.c + stepC
            while r != b.r || c != b.c {
                if r < 0 || r >= grid.count || c < 0 || c >= grid[0].count { return false }
                let point = GridPoint(r: r, c: c)
                if point != start && point != end && !grid[r][c].isMatched { return false }
                r += stepR
                c += stepC
            }
        }
        return true
    }
}
