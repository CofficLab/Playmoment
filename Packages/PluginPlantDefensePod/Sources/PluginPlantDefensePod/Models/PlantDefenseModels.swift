import Foundation

enum PlantKind: String, Codable, CaseIterable, Identifiable {
    case sunflower
    case peaShooter
    case wallNut
    case cherryBomb

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sunflower: "向日葵"
        case .peaShooter: "豌豆射手"
        case .wallNut: "坚果墙"
        case .cherryBomb: "樱桃炸弹"
        }
    }

    var icon: String {
        switch self {
        case .sunflower: "☀︎"
        case .peaShooter: "●"
        case .wallNut: "⬤"
        case .cherryBomb: "✹"
        }
    }

    var cost: Int {
        switch self {
        case .sunflower: 50
        case .peaShooter: 100
        case .wallNut: 50
        case .cherryBomb: 150
        }
    }

    var maxHealth: Double {
        switch self {
        case .sunflower: 90
        case .peaShooter: 120
        case .wallNut: 520
        case .cherryBomb: 1
        }
    }

    var cooldown: TimeInterval {
        switch self {
        case .sunflower: 6
        case .peaShooter: 5
        case .wallNut: 10
        case .cherryBomb: 18
        }
    }
}

enum ZombieKind: String, Codable {
    case basic
    case cone
    case bucket

    var title: String {
        switch self {
        case .basic: "普通"
        case .cone: "路障"
        case .bucket: "铁桶"
        }
    }

    var maxHealth: Double {
        switch self {
        case .basic: 150
        case .cone: 260
        case .bucket: 420
        }
    }

    var speed: Double {
        switch self {
        case .basic: 0.34
        case .cone: 0.26
        case .bucket: 0.20
        }
    }
}

enum DefenseStatus: String, Codable {
    case ready
    case playing
    case won
    case lost
}

struct LawnPoint: Hashable, Codable {
    let row: Int
    let col: Int
}

struct PlantUnit: Identifiable, Hashable, Codable {
    let id: UUID
    let kind: PlantKind
    let row: Int
    let col: Int
    var health: Double
    var nextActionAt: TimeInterval
}

struct ZombieUnit: Identifiable, Hashable, Codable {
    let id: UUID
    let kind: ZombieKind
    let row: Int
    var x: Double
    var health: Double
    var biteCooldown: TimeInterval
}

struct ProjectileUnit: Identifiable, Hashable, Codable {
    let id: UUID
    let row: Int
    var x: Double
    let damage: Double
}

struct FloatingSun: Identifiable, Hashable, Codable {
    let id: UUID
    let row: Int
    let col: Int
    let value: Int
    let expiresAt: TimeInterval
}
