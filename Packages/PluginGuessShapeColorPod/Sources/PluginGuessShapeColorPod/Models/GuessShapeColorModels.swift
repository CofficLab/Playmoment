import Foundation

enum GuessStatus: String, Codable {
    case ready
    case playing
    case paused
}

enum GuessMode: String, Codable, CaseIterable, Identifiable {
    case parentDescribes
    case childDescribes

    var id: String { rawValue }

    var title: String {
        switch self {
        case .parentDescribes: "家长描述"
        case .childDescribes: "孩子描述"
        }
    }

    var prompt: String {
        switch self {
        case .parentDescribes: "家长看关键词描述，孩子猜主体。"
        case .childDescribes: "孩子看关键词描述，家长猜主体。"
        }
    }
}

enum GuessOutcome: String, Codable, CaseIterable, Identifiable {
    case correct
    case missed
    case skipped

    var id: String { rawValue }

    var title: String {
        switch self {
        case .correct: "答对"
        case .missed: "不会"
        case .skipped: "跳过"
        }
    }
}

enum LearningFocus: String, Codable, CaseIterable, Identifiable {
    case observation
    case language
    case association

    var id: String { rawValue }

    var title: String {
        switch self {
        case .observation: "观察力"
        case .language: "表达"
        case .association: "联想"
        }
    }
}

struct GuessItem: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let icon: String
    let category: String
    let colorName: String
    let shapeName: String
    let useHint: String
    let keywords: [String]
    let focus: [LearningFocus]
    let bodyHex: String
    let accentHex: String
}

struct GuessRoundRecord: Identifiable, Hashable, Codable {
    let id: UUID
    let itemID: String
    let itemName: String
    let mode: GuessMode
    let outcome: GuessOutcome
    let duration: TimeInterval
    let date: Date
    let keywords: [String]
}

struct GuessStats: Hashable, Codable {
    var totalRounds = 0
    var correctRounds = 0
    var missedRounds = 0
    var skippedRounds = 0
    var currentStreak = 0
    var bestStreak = 0
    var totalCorrectDuration: TimeInterval = 0
    var records: [GuessRoundRecord] = []

    var accuracy: Double {
        guard totalRounds > 0 else { return 0 }
        return Double(correctRounds) / Double(totalRounds)
    }

    var averageCorrectDuration: TimeInterval {
        guard correctRounds > 0 else { return 0 }
        return totalCorrectDuration / Double(correctRounds)
    }

    mutating func append(_ record: GuessRoundRecord) {
        totalRounds += 1
        records.insert(record, at: 0)
        records = Array(records.prefix(80))

        switch record.outcome {
        case .correct:
            correctRounds += 1
            currentStreak += 1
            bestStreak = max(bestStreak, currentStreak)
            totalCorrectDuration += record.duration
        case .missed:
            missedRounds += 1
            currentStreak = 0
        case .skipped:
            skippedRounds += 1
            currentStreak = 0
        }
    }

    mutating func reset() {
        self = GuessStats()
    }
}
