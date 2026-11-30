import Foundation

enum HanziLearningMode: String, Codable, Sendable {
    case lesson
    case quiz
    case writing
    case completed
}

enum LessonStep: String, CaseIterable, Codable, Identifiable, Sendable {
    case shape
    case sound
    case words
    case sentence
    case game
    case writing

    var id: String { rawValue }

    var title: String {
        switch self {
        case .shape: "看一看"
        case .sound: "读一读"
        case .words: "组词"
        case .sentence: "放进句子"
        case .game: "选一选"
        case .writing: "描一描"
        }
    }

    var symbol: String {
        switch self {
        case .shape: "eye.fill"
        case .sound: "speaker.wave.2.fill"
        case .words: "textformat"
        case .sentence: "text.quote"
        case .game: "hand.tap.fill"
        case .writing: "pencil.tip.crop.circle.fill"
        }
    }
}

struct WordExample: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    let text: String
    let hint: String
}

struct HanziCharacter: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let character: String
    let pinyin: String
    let tone: Int
    let meaning: String
    let visualHint: String
    let imageSymbol: String
    let themeColorHex: String
    let words: [WordExample]
    let sentence: String
    let strokeCount: Int
    let difficulty: Int
}

struct HanziProgress: Identifiable, Hashable, Codable, Sendable {
    let id: String
    var seenCount = 0
    var correctCount = 0
    var writingCount = 0
    var mastery = 0
    var lastPracticedAt: Date?
    var reviewDueAt: Date?

    var accuracy: Double {
        guard seenCount > 0 else { return 0 }
        return Double(correctCount) / Double(seenCount)
    }
}

struct HanziQuizOption: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let character: String
}

struct HanziQuiz: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    let prompt: String
    let targetID: String
    let options: [HanziQuizOption]
}

struct HanziLearningStats: Hashable, Codable, Sendable {
    var stars = 0
    var lessonsCompleted = 0
    var quizzesAnswered = 0
    var correctAnswers = 0
    var writingPractices = 0
    var progress: [String: HanziProgress] = [:]

    var masteredCount: Int {
        progress.values.filter { $0.mastery >= 3 }.count
    }

    var accuracyText: String {
        guard quizzesAnswered > 0 else { return "0%" }
        return "\(Int((Double(correctAnswers) / Double(quizzesAnswered)) * 100))%"
    }

    mutating func recordLesson(characterID: String) {
        lessonsCompleted += 1
        stars += 2
        var item = progress[characterID] ?? HanziProgress(id: characterID)
        item.seenCount += 1
        item.mastery = min(4, item.mastery + 1)
        item.lastPracticedAt = Date()
        item.reviewDueAt = Calendar.current.date(byAdding: .day, value: max(1, 4 - item.mastery), to: Date())
        progress[characterID] = item
    }

    mutating func recordQuiz(characterID: String, isCorrect: Bool) {
        quizzesAnswered += 1
        if isCorrect {
            correctAnswers += 1
            stars += 1
        }
        var item = progress[characterID] ?? HanziProgress(id: characterID)
        item.seenCount += 1
        if isCorrect {
            item.correctCount += 1
            item.mastery = min(4, item.mastery + 1)
        } else {
            item.mastery = max(0, item.mastery - 1)
        }
        item.lastPracticedAt = Date()
        item.reviewDueAt = Calendar.current.date(byAdding: .day, value: isCorrect ? 2 : 1, to: Date())
        progress[characterID] = item
    }

    mutating func recordWriting(characterID: String) {
        writingPractices += 1
        stars += 1
        var item = progress[characterID] ?? HanziProgress(id: characterID)
        item.writingCount += 1
        item.lastPracticedAt = Date()
        progress[characterID] = item
    }

    mutating func reset() {
        self = HanziLearningStats()
    }
}
