import Foundation

enum LinkGameDifficulty: String, CaseIterable, Codable {
    case easy = "简单"
    case normal = "普通"
    case hard = "困难"
    
    var rows: Int {
        switch self {
        case .easy: return 8
        case .normal: return 10
        case .hard: return 12
        }
    }
    
    var columns: Int {
        switch self {
        case .easy: return 8
        case .normal: return 10
        case .hard: return 12
        }
    }
    
    var timeLimit: TimeInterval {
        switch self {
        case .easy: return 120
        case .normal: return 300
        case .hard: return 480
        }
    }
    
    var iconSetSize: Int {
        switch self {
        case .easy: return 10
        case .normal: return 15
        case .hard: return 20
        }
    }
}

struct LinkGameTile: Identifiable, Equatable, Hashable, Codable {
    let id: UUID
    let content: String // Emoji
    var isMatched: Bool = false
    var isSelected: Bool = false
    
    // Grid coordinates
    let row: Int
    let col: Int
}

struct LinkGameScore: Codable {
    var score: Int
    var date: Date
    var difficulty: LinkGameDifficulty
}

struct GridPoint: Hashable, Equatable, CustomStringConvertible {
    let r: Int
    let c: Int
    
    var description: String {
        return "(\(r), \(c))"
    }
}
