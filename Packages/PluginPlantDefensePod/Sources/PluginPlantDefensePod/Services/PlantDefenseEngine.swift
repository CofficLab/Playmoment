import Foundation

enum PlantDefenseEngine {
    static let rows = 5
    static let columns = 9

    static func zombieKind(for wave: Int) -> ZombieKind {
        if wave > 9 && Int.random(in: 0..<4) == 0 { return .bucket }
        if wave > 4 && Int.random(in: 0..<3) == 0 { return .cone }
        return .basic
    }

    static func zombieSpawnInterval(for wave: Int) -> TimeInterval {
        max(1.15, 3.2 - Double(wave) * 0.16)
    }

    static func totalWaves(for difficulty: DefenseDifficulty) -> Int {
        switch difficulty {
        case .casual: 8
        case .normal: 12
        case .hard: 16
        }
    }

    static func scoreForZombie(_ zombie: ZombieUnit) -> Int {
        switch zombie.kind {
        case .basic: 25
        case .cone: 45
        case .bucket: 70
        }
    }
}

enum DefenseDifficulty: String, Codable, CaseIterable, Identifiable {
    case casual
    case normal
    case hard

    var id: String { rawValue }

    var title: String {
        switch self {
        case .casual: "轻松"
        case .normal: "标准"
        case .hard: "硬核"
        }
    }

    var speedMultiplier: Double {
        switch self {
        case .casual: 0.82
        case .normal: 1.0
        case .hard: 1.22
        }
    }
}
