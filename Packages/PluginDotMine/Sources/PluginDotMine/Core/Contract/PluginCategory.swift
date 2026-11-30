import Foundation

enum PluginCategory: String, CaseIterable, Codable {
    case general
    case game

    var displayName: String {
        switch self {
        case .general: return "通用"
        case .game: return "游戏"
        }
    }

    var systemImage: String {
        switch self {
        case .general: return "puzzlepiece"
        case .game: return "gamecontroller"
        }
    }

    var sortOrder: Int {
        switch self {
        case .game: return 200
        case .general: return 900
        }
    }
}
