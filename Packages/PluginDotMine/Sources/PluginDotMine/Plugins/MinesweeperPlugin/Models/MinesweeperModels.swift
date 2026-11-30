import Foundation

enum CellState: String, Codable {
    case hidden
    case revealed
    case flagged
}

struct Cell: Codable, Identifiable, Hashable {
    let row: Int
    let col: Int
    var isMine: Bool = false
    var state: CellState = .hidden
    var adjacentMines: Int = 0
    var isExploded: Bool = false

    var id: String { "\(row)-\(col)" }
}

struct MinesweeperHint: Equatable {
    enum Action {
        case openSafeTile
        case placeFlag
        case observeMore
        case startGame
    }

    let action: Action
    let row: Int?
    let col: Int?
    let message: String
    let explanationSteps: [String]
}

enum MinesweeperAudioCue: String, CaseIterable {
    case openGrass
    case placeFlag
    case treasure
    case levelComplete
    case gentleMiss
    case buttonTap

    var assetName: String {
        switch self {
        case .openGrass: return "MinesweeperOpenGrass"
        case .placeFlag: return "MinesweeperPlaceFlag"
        case .treasure: return "MinesweeperTreasure"
        case .levelComplete: return "MinesweeperLevelComplete"
        case .gentleMiss: return "MinesweeperGentleMiss"
        case .buttonTap: return "MinesweeperButtonTap"
        }
    }
}

enum MinesweeperAmbientCue: String, CaseIterable {
    case gentleMeadow
    case starGrass
    case bubbleMine
    case rainbowVein
    case moonCave
    case cartStation

    var assetName: String {
        switch self {
        case .gentleMeadow: return "MinesweeperGentleMeadowLoop"
        case .starGrass: return "MinesweeperStarGrassLoop"
        case .bubbleMine: return "MinesweeperBubbleMineLoop"
        case .rainbowVein: return "MinesweeperRainbowVeinLoop"
        case .moonCave: return "MinesweeperMoonCaveLoop"
        case .cartStation: return "MinesweeperCartStationLoop"
        }
    }
}

enum GameState: String, Codable {
    case notStarted
    case playing
    case won
    case lost
}

enum Difficulty: String, Codable, Hashable, CaseIterable {
    static let allCases: [Difficulty] = [.littleSprout, .sprout, .rainbow, .star, .trailblazer]

    case littleSprout
    case sprout
    case rainbow
    case star
    case trailblazer

    var title: String {
        switch self {
        case .littleSprout: return "小小芽"
        case .sprout: return "小芽探险"
        case .rainbow: return "彩虹挑战"
        case .star: return "星星高手"
        case .trailblazer: return "进阶推理"
        }
    }

    var subtitle: String {
        switch self {
        case .littleSprout: return "6x6，4 个惊喜点，2 个安全泡泡"
        case .sprout: return "8x8，8 个惊喜点"
        case .rainbow: return "9x9，12 个惊喜点"
        case .star: return "10x10，18 个惊喜点"
        case .trailblazer: return "10x10，22 个惊喜点，无安全泡泡"
        }
    }

    var config: (rows: Int, cols: Int, mines: Int) {
        switch self {
        case .littleSprout: return (6, 6, 4)
        case .sprout: return (8, 8, 8)
        case .rainbow: return (9, 9, 12)
        case .star: return (10, 10, 18)
        case .trailblazer: return (10, 10, 22)
        }
    }

    var safetyBubbleAllowance: Int {
        switch self {
        case .littleSprout: return 2
        case .sprout, .rainbow, .star: return 1
        case .trailblazer: return 0
        }
    }
}
