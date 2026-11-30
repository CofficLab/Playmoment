import Foundation

enum EmotionGameStatus: String, Codable {
    case ready
    case playing
    case completed
}

enum EmotionKind: String, Codable, CaseIterable, Identifiable {
    case happy
    case sad
    case angry
    case surprised
    case scared
    case sleepy
    case proud
    case calm

    var id: String { rawValue }

    var title: String {
        switch self {
        case .happy: "开心"
        case .sad: "难过"
        case .angry: "生气"
        case .surprised: "惊讶"
        case .scared: "害怕"
        case .sleepy: "困了"
        case .proud: "自豪"
        case .calm: "平静"
        }
    }

    var symbol: String {
        switch self {
        case .happy: "sun.max.fill"
        case .sad: "cloud.rain.fill"
        case .angry: "flame.fill"
        case .surprised: "sparkles"
        case .scared: "bolt.fill"
        case .sleepy: "moon.zzz.fill"
        case .proud: "star.fill"
        case .calm: "leaf.fill"
        }
    }

    var colorHex: String {
        switch self {
        case .happy: "F4B942"
        case .sad: "5B8DEF"
        case .angry: "E45858"
        case .surprised: "9B6BDF"
        case .scared: "6D7893"
        case .sleepy: "7D8CC4"
        case .proud: "E59E32"
        case .calm: "50A878"
        }
    }
}

struct EmotionCard: Identifiable, Hashable, Codable {
    let id: String
    let emotion: EmotionKind
}

struct ScenarioCard: Identifiable, Hashable, Codable {
    let id: String
    let emotion: EmotionKind
    let title: String
    let detail: String
    let icon: String
}

struct EmotionRound: Identifiable, Hashable, Codable {
    let id: UUID
    let scenarios: [ScenarioCard]
    let emotions: [EmotionCard]
}

struct EmotionMatchRecord: Identifiable, Hashable, Codable {
    let id: UUID
    let correctPairs: Int
    let mistakes: Int
    let duration: TimeInterval
    let date: Date
}

struct EmotionMatchStats: Hashable, Codable {
    var roundsPlayed = 0
    var totalCorrectPairs = 0
    var totalMistakes = 0
    var bestRoundPairs = 0
    var records: [EmotionMatchRecord] = []

    mutating func append(_ record: EmotionMatchRecord) {
        roundsPlayed += 1
        totalCorrectPairs += record.correctPairs
        totalMistakes += record.mistakes
        bestRoundPairs = max(bestRoundPairs, record.correctPairs)
        records.insert(record, at: 0)
        records = Array(records.prefix(80))
    }

    mutating func reset() {
        self = EmotionMatchStats()
    }
}
