import Foundation

public enum KlotskiDirection: String, CaseIterable, Identifiable, Sendable {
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

    public var moveTitle: String { "\(title)移" }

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

public enum KlotskiRole: String, Sendable {
    case cao
    case guanYu
    case general
    case soldier
}

public struct KlotskiCell: Hashable, Sendable {
    public let row: Int
    public let column: Int

    public init(row: Int, column: Int) {
        self.row = row
        self.column = column
    }
}

public struct KlotskiPiece: Identifiable, Sendable, Equatable {
    public let id: String
    public let name: String
    public let role: KlotskiRole
    public let width: Int
    public let height: Int
    public var row: Int
    public var column: Int

    public init(
        id: String,
        name: String,
        role: KlotskiRole,
        width: Int,
        height: Int,
        row: Int,
        column: Int
    ) {
        self.id = id
        self.name = name
        self.role = role
        self.width = width
        self.height = height
        self.row = row
        self.column = column
    }

    public var occupies: [KlotskiCell] {
        (row..<row + height).flatMap { row in
            (column..<column + width).map { column in
                KlotskiCell(row: row, column: column)
            }
        }
    }

    public var sizeTitle: String { "\(width)乘\(height)" }

    public var positionTitle: String { "第\(row + 1)行第\(column + 1)列" }
}

public struct KlotskiLevel: Identifiable, Sendable {
    public let id: String
    public let name: String
    public let pieces: [KlotskiPiece]

    public init(id: String, name: String, pieces: [KlotskiPiece]) {
        self.id = id
        self.name = name
        self.pieces = pieces
    }

    public static let classic = KlotskiLevel(
        id: "classic",
        name: "横刀立马",
        pieces: [
            piece("cao", "曹操", .cao, 2, 2, row: 0, column: 1),
            piece("guan", "关羽", .guanYu, 2, 1, row: 2, column: 1),
            piece("zhang", "张飞", .general, 1, 2, row: 0, column: 0),
            piece("zhao", "赵云", .general, 1, 2, row: 0, column: 3),
            piece("ma", "马超", .general, 1, 2, row: 2, column: 0),
            piece("huang", "黄忠", .general, 1, 2, row: 2, column: 3),
            piece("soldierA", "兵甲", .soldier, 1, 1, row: 3, column: 1),
            piece("soldierB", "兵乙", .soldier, 1, 1, row: 3, column: 2),
            piece("soldierC", "兵丙", .soldier, 1, 1, row: 4, column: 0),
            piece("soldierD", "兵丁", .soldier, 1, 1, row: 4, column: 3),
        ]
    )

    public static let command = KlotskiLevel(
        id: "command",
        name: "指挥若定",
        pieces: [
            piece("cao", "曹操", .cao, 2, 2, row: 0, column: 1),
            piece("guan", "关羽", .guanYu, 2, 1, row: 2, column: 1),
            piece("zhang", "张飞", .general, 1, 2, row: 0, column: 0),
            piece("zhao", "赵云", .general, 1, 2, row: 0, column: 3),
            piece("ma", "马超", .general, 1, 2, row: 2, column: 0),
            piece("huang", "黄忠", .general, 1, 2, row: 2, column: 3),
            piece("soldierA", "兵甲", .soldier, 1, 1, row: 3, column: 1),
            piece("soldierB", "兵乙", .soldier, 1, 1, row: 3, column: 2),
            piece("soldierC", "兵丙", .soldier, 1, 1, row: 4, column: 1),
            piece("soldierD", "兵丁", .soldier, 1, 1, row: 4, column: 2),
        ]
    )

    public static let surround = KlotskiLevel(
        id: "surround",
        name: "将拥曹营",
        pieces: [
            piece("cao", "曹操", .cao, 2, 2, row: 0, column: 1),
            piece("guan", "关羽", .guanYu, 2, 1, row: 2, column: 1),
            piece("zhang", "张飞", .general, 1, 2, row: 1, column: 0),
            piece("zhao", "赵云", .general, 1, 2, row: 1, column: 3),
            piece("ma", "马超", .general, 1, 2, row: 3, column: 0),
            piece("huang", "黄忠", .general, 1, 2, row: 3, column: 3),
            piece("soldierA", "兵甲", .soldier, 1, 1, row: 0, column: 0),
            piece("soldierB", "兵乙", .soldier, 1, 1, row: 0, column: 3),
            piece("soldierC", "兵丙", .soldier, 1, 1, row: 3, column: 1),
            piece("soldierD", "兵丁", .soldier, 1, 1, row: 3, column: 2),
        ]
    )

    public static let levels = [classic, command, surround]

    private static func piece(
        _ id: String,
        _ name: String,
        _ role: KlotskiRole,
        _ width: Int,
        _ height: Int,
        row: Int,
        column: Int
    ) -> KlotskiPiece {
        KlotskiPiece(
            id: id,
            name: name,
            role: role,
            width: width,
            height: height,
            row: row,
            column: column
        )
    }
}

public enum KlotskiEngine {
    public static let rows = 5
    public static let columns = 4
    public static let exitRow = 3
    public static let exitColumn = 1

    public static func isValidLayout(_ pieces: [KlotskiPiece]) -> Bool {
        guard Set(pieces.map(\.id)).count == pieces.count else { return false }
        var occupied: Set<KlotskiCell> = []
        for piece in pieces {
            guard piece.width > 0, piece.height > 0,
                  piece.row >= 0, piece.column >= 0,
                  piece.row + piece.height <= rows,
                  piece.column + piece.width <= columns
            else { return false }
            for cell in piece.occupies {
                guard occupied.insert(cell).inserted else { return false }
            }
        }
        return true
    }

    public static func canMove(
        _ pieceID: String,
        _ direction: KlotskiDirection,
        in pieces: [KlotskiPiece]
    ) -> Bool {
        guard let index = pieces.firstIndex(where: { $0.id == pieceID }) else { return false }
        let piece = pieces[index]
        let row = piece.row + direction.rowDelta
        let column = piece.column + direction.columnDelta

        guard row >= 0, column >= 0,
              row + piece.height <= rows,
              column + piece.width <= columns
        else { return false }

        var occupied: Set<KlotskiCell> = []
        for (otherIndex, other) in pieces.enumerated() where otherIndex != index {
            occupied.formUnion(other.occupies)
        }
        for cellRow in row..<row + piece.height {
            for cellColumn in column..<column + piece.width {
                if occupied.contains(KlotskiCell(row: cellRow, column: cellColumn)) {
                    return false
                }
            }
        }
        return true
    }

    public static func moved(
        _ pieceID: String,
        _ direction: KlotskiDirection,
        in pieces: [KlotskiPiece]
    ) -> [KlotskiPiece]? {
        guard canMove(pieceID, direction, in: pieces),
              let index = pieces.firstIndex(where: { $0.id == pieceID })
        else { return nil }

        var result = pieces
        result[index].row += direction.rowDelta
        result[index].column += direction.columnDelta
        return result
    }

    public static func isSolved(_ pieces: [KlotskiPiece]) -> Bool {
        guard let cao = pieces.first(where: { $0.role == .cao }) else { return false }
        return cao.row == exitRow && cao.column == exitColumn
    }
}