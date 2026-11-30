import Foundation

enum ChessSide: String, Codable, CaseIterable, Identifiable {
    case white
    case black

    var id: String { rawValue }
    var opponent: ChessSide { self == .white ? .black : .white }
    var title: String { self == .white ? "白方" : "黑方" }
}

enum ChessPieceKind: String, Codable {
    case king
    case queen
    case rook
    case bishop
    case knight
    case pawn
}

struct ChessPiece: Hashable, Codable {
    let side: ChessSide
    let kind: ChessPieceKind

    var symbol: String {
        switch (side, kind) {
        case (.white, .king): "♔"
        case (.white, .queen): "♕"
        case (.white, .rook): "♖"
        case (.white, .bishop): "♗"
        case (.white, .knight): "♘"
        case (.white, .pawn): "♙"
        case (.black, .king): "♚"
        case (.black, .queen): "♛"
        case (.black, .rook): "♜"
        case (.black, .bishop): "♝"
        case (.black, .knight): "♞"
        case (.black, .pawn): "♟"
        }
    }

    var value: Int {
        switch kind {
        case .king: 10_000
        case .queen: 900
        case .rook: 500
        case .bishop, .knight: 320
        case .pawn: 100
        }
    }
}

struct ChessSquare: Hashable, Codable {
    let row: Int
    let col: Int

    var algebraic: String {
        let files = Array("abcdefgh")
        return "\(files[col])\(8 - row)"
    }
}

struct ChessMove: Hashable, Codable, Identifiable {
    let from: ChessSquare
    let to: ChessSquare
    let piece: ChessPiece
    let captured: ChessPiece?
    let promotion: ChessPieceKind?
    var isEnPassant = false
    var isCastling = false

    var id: String {
        "\(piece.side.rawValue)-\(from.row)-\(from.col)-\(to.row)-\(to.col)-\(promotion?.rawValue ?? "")-\(isEnPassant)-\(isCastling)"
    }

    var notation: String {
        if isCastling { return to.col == 6 ? "O-O" : "O-O-O" }
        let capture = captured == nil ? "-" : "x"
        let promo = promotion.map { "=\($0.rawValue.prefix(1).uppercased())" } ?? ""
        return "\(piece.symbol) \(from.algebraic)\(capture)\(to.algebraic)\(promo)"
    }
}

enum ChessMode: String, Codable, CaseIterable, Identifiable {
    case humanVsAI
    case humanVsHuman
    case aiVsAI

    var id: String { rawValue }

    var title: String {
        switch self {
        case .humanVsAI: "人机"
        case .humanVsHuman: "双人"
        case .aiVsAI: "电脑"
        }
    }
}

enum ChessAILevel: String, Codable, CaseIterable, Identifiable {
    case casual
    case balanced
    case expert

    var id: String { rawValue }

    var title: String {
        switch self {
        case .casual: "轻松"
        case .balanced: "均衡"
        case .expert: "专家"
        }
    }
}

enum ChessStatus: String, Codable {
    case playing
    case checkmate
    case stalemate
}

typealias ChessBoard = [[ChessPiece?]]
