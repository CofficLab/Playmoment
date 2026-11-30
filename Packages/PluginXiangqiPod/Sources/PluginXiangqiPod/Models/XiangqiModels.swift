import Foundation

enum XiangqiSide: String, Codable, Sendable, CaseIterable, Identifiable {
    case red
    case black

    var id: String { rawValue }
    var opponent: XiangqiSide { self == .red ? .black : .red }
    var title: String { self == .red ? "红方" : "黑方" }
    var kidTitle: String { self == .red ? "小红队" : "小黑队" }
}

enum XiangqiPieceKind: String, Codable, Sendable, CaseIterable {
    case general
    case advisor
    case elephant
    case horse
    case rook
    case cannon
    case soldier

    var kidName: String {
        switch self {
        case .general: "将帅"
        case .advisor: "士仕"
        case .elephant: "象相"
        case .horse: "马"
        case .rook: "车"
        case .cannon: "炮"
        case .soldier: "兵卒"
        }
    }
}

struct XiangqiPiece: Hashable, Codable, Sendable {
    let side: XiangqiSide
    let kind: XiangqiPieceKind

    var symbol: String {
        switch (side, kind) {
        case (.red, .general): "帅"
        case (.red, .advisor): "仕"
        case (.red, .elephant): "相"
        case (.red, .horse): "马"
        case (.red, .rook): "车"
        case (.red, .cannon): "炮"
        case (.red, .soldier): "兵"
        case (.black, .general): "将"
        case (.black, .advisor): "士"
        case (.black, .elephant): "象"
        case (.black, .horse): "馬"
        case (.black, .rook): "車"
        case (.black, .cannon): "砲"
        case (.black, .soldier): "卒"
        }
    }

    var value: Int {
        switch kind {
        case .general: 10_000
        case .rook: 900
        case .cannon: 480
        case .horse: 420
        case .elephant, .advisor: 220
        case .soldier: 120
        }
    }
}

struct XiangqiPoint: Hashable, Codable, Sendable {
    let row: Int
    let col: Int

    var notation: String { "\(col + 1),\(row + 1)" }
    var accessibilityTitle: String { "第\(row + 1)行，第\(col + 1)路" }
}

struct XiangqiMove: Hashable, Codable, Sendable, Identifiable {
    let from: XiangqiPoint
    let to: XiangqiPoint
    let piece: XiangqiPiece
    let captured: XiangqiPiece?

    var id: String { "\(piece.side.rawValue)-\(from.row)-\(from.col)-\(to.row)-\(to.col)" }
    var notation: String { "\(piece.symbol) \(from.notation)\(captured == nil ? "-" : "x")\(to.notation)" }
}

enum XiangqiMode: String, Codable, Sendable, CaseIterable, Identifiable {
    case humanVsAI
    case humanVsHuman
    case aiVsAI
    var id: String { rawValue }
    var title: String {
        switch self {
        case .humanVsAI: "和电脑玩"
        case .humanVsHuman: "朋友同玩"
        case .aiVsAI: "观看对局"
        }
    }
}

enum XiangqiAILevel: String, Codable, Sendable, CaseIterable, Identifiable {
    case casual
    case balanced
    case expert
    var id: String { rawValue }
    var title: String {
        switch self {
        case .casual: "新手"
        case .balanced: "开心"
        case .expert: "挑战"
        }
    }
}

struct XiangqiAIBudget: Equatable {
    let maxDecisionMilliseconds: Int
    let visibleDelayMilliseconds: Int

    static func budget(for level: XiangqiAILevel, mode: XiangqiMode) -> XiangqiAIBudget {
        XiangqiAIBudget(
            maxDecisionMilliseconds: maxDecisionMilliseconds(for: level),
            visibleDelayMilliseconds: mode == .aiVsAI ? 420 : 560
        )
    }

    private static func maxDecisionMilliseconds(for level: XiangqiAILevel) -> Int {
        switch level {
        case .casual: 250
        case .balanced: 350
        case .expert: 1_500
        }
    }
}

enum XiangqiStatus: String, Codable, Sendable, CaseIterable {
    case playing
    case won
    case stalemate
}

enum XiangqiRepetitionKind: String, CaseIterable {
    case longCheck
    case longChase

    var title: String {
        switch self {
        case .longCheck: "长将"
        case .longChase: "长捉"
        }
    }
}

struct XiangqiRepetitionViolation: Equatable {
    let side: XiangqiSide
    let kind: XiangqiRepetitionKind
    let repeatedPositionCount: Int

    var childMessage: String {
        switch kind {
        case .longCheck:
            "\(side.kidTitle)一直将军会重复绕圈，换一步观察新路线。"
        case .longChase:
            "\(side.kidTitle)一直追同一颗棋会重复绕圈，换一步更有意思。"
        }
    }
}

typealias XiangqiBoard = [[XiangqiPiece?]]

struct XiangqiSavedState: Codable, Equatable {
    static let currentSchemaVersion = 1

    let schemaVersion: Int
    let board: XiangqiBoard
    let sideToMove: XiangqiSide
    let status: XiangqiStatus
    let history: [XiangqiMove]
    let mode: XiangqiMode
    let aiLevel: XiangqiAILevel
    let selectedEndgamePuzzleID: String?

    var isSupportedSchema: Bool {
        schemaVersion <= Self.currentSchemaVersion
    }

    var isRestorable: Bool {
        isSupportedSchema
            && XiangqiEngine.isValidBoard(board)
            && hasPlausiblePieceInventory
            && hasKnownEndgamePuzzle
            && hasConsistentHistory
            && hasConsistentStatus
            && history.allSatisfy { move in
                Self.isInside(move.from)
                    && Self.isInside(move.to)
                    && move.captured?.side != move.piece.side
            }
    }

    init(
        schemaVersion: Int = Self.currentSchemaVersion,
        board: XiangqiBoard,
        sideToMove: XiangqiSide,
        status: XiangqiStatus,
        history: [XiangqiMove],
        mode: XiangqiMode,
        aiLevel: XiangqiAILevel,
        selectedEndgamePuzzleID: String? = nil
    ) {
        self.schemaVersion = schemaVersion
        self.board = board
        self.sideToMove = sideToMove
        self.status = status
        self.history = history
        self.mode = mode
        self.aiLevel = aiLevel
        self.selectedEndgamePuzzleID = selectedEndgamePuzzleID
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        schemaVersion = try container.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? 0
        board = try container.decode(XiangqiBoard.self, forKey: .board)
        sideToMove = try container.decode(XiangqiSide.self, forKey: .sideToMove)
        status = try container.decode(XiangqiStatus.self, forKey: .status)
        history = try container.decode([XiangqiMove].self, forKey: .history)
        mode = try container.decode(XiangqiMode.self, forKey: .mode)
        aiLevel = try container.decode(XiangqiAILevel.self, forKey: .aiLevel)
        selectedEndgamePuzzleID = try container.decodeIfPresent(String.self, forKey: .selectedEndgamePuzzleID)
    }

    private static func isInside(_ point: XiangqiPoint) -> Bool {
        (0..<10).contains(point.row) && (0..<9).contains(point.col)
    }

    private var hasKnownEndgamePuzzle: Bool {
        selectedEndgamePuzzleID.map { XiangqiEndgamePuzzleEngine.puzzle(id: $0) != nil } ?? true
    }

    private var hasConsistentHistory: Bool {
        let startBoard = selectedEndgamePuzzleID.flatMap { XiangqiEndgamePuzzleEngine.puzzle(id: $0)?.board } ?? XiangqiEngine.initialBoard()
        var replayBoard = startBoard
        var replaySide = selectedEndgamePuzzleID.flatMap { XiangqiEndgamePuzzleEngine.puzzle(id: $0)?.sideToMove } ?? XiangqiSide.red
        var replayHistory: [XiangqiMove] = []

        for move in history {
            guard
                Self.isInside(move.from),
                Self.isInside(move.to),
                replayBoard[move.from.row][move.from.col] == move.piece,
                replayBoard[move.to.row][move.to.col] == move.captured,
                move.piece.side == replaySide,
                XiangqiEngine.legalMoves(
                    from: move.from,
                    on: replayBoard,
                    side: replaySide,
                    history: replayHistory,
                    startingBoard: startBoard
                ).contains(move)
            else { return false }

            replayBoard = XiangqiEngine.apply(move, on: replayBoard)
            replayHistory.append(move)
            replaySide = replaySide.opponent
        }

        return replayBoard == board && replaySide == sideToMove
    }

    private var hasConsistentStatus: Bool {
        XiangqiEngine.status(on: board, sideToMove: sideToMove, history: history) == status
    }

    private var hasPlausiblePieceInventory: Bool {
        switch status {
        case .playing, .stalemate:
            guard count(side: .red, kind: .general) == 1, count(side: .black, kind: .general) == 1 else { return false }
        case .won:
            guard count(side: sideToMove.opponent, kind: .general) == 1 else { return false }
        }

        for side in XiangqiSide.allCases {
            for kind in XiangqiPieceKind.allCases where count(side: side, kind: kind) > Self.maximumCount(for: kind) {
                return false
            }
        }
        return true
    }

    private func count(side: XiangqiSide, kind: XiangqiPieceKind) -> Int {
        board.flatMap { $0 }.filter { $0 == XiangqiPiece(side: side, kind: kind) }.count
    }

    private static func maximumCount(for kind: XiangqiPieceKind) -> Int {
        switch kind {
        case .general: 1
        case .advisor, .elephant, .horse, .rook, .cannon: 2
        case .soldier: 5
        }
    }
}
