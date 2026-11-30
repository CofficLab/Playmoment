import Foundation

enum SpotGameStatus: String, Codable {
    case ready
    case playing
    case paused
    case completed
}

enum SpotDifficulty: String, Codable, CaseIterable, Identifiable {
    case easy
    case normal
    case hard

    var id: String { rawValue }

    var title: String {
        switch self {
        case .easy: "轻松"
        case .normal: "标准"
        case .hard: "挑战"
        }
    }
}

enum SceneSide: String, Codable {
    case left
    case right
}

enum DifferenceKind: String, Codable {
    case missing
    case color
    case size
    case position
    case shape

    var title: String {
        switch self {
        case .missing: "缺失"
        case .color: "颜色"
        case .size: "大小"
        case .position: "位置"
        case .shape: "形状"
        }
    }
}

enum SceneElementShape: String, Codable {
    case circle
    case rectangle
    case triangle
    case star
    case capsule
}

struct SceneElement: Identifiable, Hashable, Codable {
    let id: String
    let shape: SceneElementShape
    let label: String
    let x: Double
    let y: Double
    let width: Double
    let height: Double
    let colorHex: String
    let opacity: Double
}

struct DifferencePoint: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let kind: DifferenceKind
    let side: SceneSide
    let x: Double
    let y: Double
    let radius: Double
}

struct SpotLevel: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let theme: String
    let difficulty: SpotDifficulty
    let leftElements: [SceneElement]
    let rightElements: [SceneElement]
    let differences: [DifferencePoint]
}

struct FoundDifference: Identifiable, Hashable, Codable {
    let id: String
    let foundAt: TimeInterval
}

struct SpotRoundRecord: Identifiable, Hashable, Codable {
    let id: UUID
    let levelID: String
    let levelTitle: String
    let difficulty: SpotDifficulty
    let duration: TimeInterval
    let mistakes: Int
    let hintsUsed: Int
    let date: Date
}

struct SpotStats: Hashable, Codable {
    var completedRounds = 0
    var totalDuration: TimeInterval = 0
    var bestDuration: TimeInterval?
    var totalMistakes = 0
    var totalHints = 0
    var records: [SpotRoundRecord] = []

    var averageDuration: TimeInterval {
        guard completedRounds > 0 else { return 0 }
        return totalDuration / Double(completedRounds)
    }

    mutating func append(_ record: SpotRoundRecord) {
        completedRounds += 1
        totalDuration += record.duration
        totalMistakes += record.mistakes
        totalHints += record.hintsUsed
        if let bestDuration {
            self.bestDuration = min(bestDuration, record.duration)
        } else {
            bestDuration = record.duration
        }
        records.insert(record, at: 0)
        records = Array(records.prefix(80))
    }

    mutating func reset() {
        self = SpotStats()
    }
}
