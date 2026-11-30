import CoreGraphics
import Foundation

@MainActor
final class HanZiPodViewModel: ObservableObject {
    @Published private(set) var mode: HanziLearningMode = .lesson
    @Published private(set) var lessonStep: LessonStep = .shape
    @Published private(set) var dailyCharacters: [HanziCharacter] = []
    @Published private(set) var selectedCharacter: HanziCharacter
    @Published private(set) var quiz: HanziQuiz
    @Published private(set) var message = "每天认识 5 个字"
    @Published private(set) var stats = HanziLearningStats()
    @Published var drawingLines: [[CGPointValue]] = []

    private let speech: HanziSpeechService
    private let statsKey = "HanZiPod.stats.v1"

    var progressText: String {
        "\(currentIndex + 1) / \(max(dailyCharacters.count, 1))"
    }

    var currentIndex: Int {
        dailyCharacters.firstIndex(where: { $0.id == selectedCharacter.id }) ?? 0
    }

    var masteryText: String {
        let mastery = stats.progress[selectedCharacter.id]?.mastery ?? 0
        return String(repeating: "★", count: mastery) + String(repeating: "☆", count: max(0, 4 - mastery))
    }

    init(speech: HanziSpeechService = SystemHanziSpeechService()) {
        self.speech = speech
        let firstCharacter = HanziLibrary.characters[0]
        selectedCharacter = firstCharacter
        quiz = HanziLibrary.makeQuiz(for: firstCharacter)
        loadStats()
        reloadDailyCharacters()
        if let first = dailyCharacters.first {
            select(first)
        }
    }

    func select(_ character: HanziCharacter) {
        selectedCharacter = character
        quiz = HanziLibrary.makeQuiz(for: character)
        lessonStep = .shape
        mode = .lesson
        drawingLines = []
        message = "先看字形，再听读音"
    }

    func startToday() {
        reloadDailyCharacters()
        if let first = dailyCharacters.first {
            select(first)
            speakCurrent()
        }
    }

    func nextStep() {
        guard let index = LessonStep.allCases.firstIndex(of: lessonStep) else { return }
        if index + 1 < LessonStep.allCases.count {
            lessonStep = LessonStep.allCases[index + 1]
            mode = lessonStep == .game ? .quiz : (lessonStep == .writing ? .writing : .lesson)
            message = messageForCurrentStep()
            if lessonStep == .sound { speakCurrent() }
        } else {
            completeLesson()
        }
    }

    func previousStep() {
        guard let index = LessonStep.allCases.firstIndex(of: lessonStep), index > 0 else { return }
        lessonStep = LessonStep.allCases[index - 1]
        mode = .lesson
        message = messageForCurrentStep()
    }

    func speakCurrent() {
        speech.speak(selectedCharacter.spokenLesson)
    }

    func answer(_ option: HanziQuizOption) {
        let isCorrect = option.id == quiz.targetID
        stats.recordQuiz(characterID: selectedCharacter.id, isCorrect: isCorrect)
        saveStats()
        message = isCorrect ? "答对了，得到一颗星" : "再试一次，慢慢看"
        if isCorrect {
            speech.speak("答对了，\(selectedCharacter.character)")
        }
    }

    func completeWritingPractice() {
        stats.recordWriting(characterID: selectedCharacter.id)
        saveStats()
        message = "描红完成，手指很稳"
    }

    func completeLesson() {
        stats.recordLesson(characterID: selectedCharacter.id)
        saveStats()
        mode = .completed
        message = "今天又认识了一个新字"
        speech.speak("完成啦，\(selectedCharacter.character)")
    }

    func nextCharacter() {
        let nextIndex = currentIndex + 1
        if nextIndex < dailyCharacters.count {
            select(dailyCharacters[nextIndex])
        } else {
            reloadDailyCharacters()
            if let first = dailyCharacters.first {
                select(first)
            }
            message = "今日一轮完成，可以复习啦"
        }
    }

    func clearDrawing() {
        drawingLines = []
    }

    func resetStats() {
        stats.reset()
        saveStats()
        reloadDailyCharacters()
        message = "学习记录已清空"
    }

    private func reloadDailyCharacters() {
        dailyCharacters = HanziLibrary.dailyCharacters(stats: stats)
    }

    private func messageForCurrentStep() -> String {
        switch lessonStep {
        case .shape: "观察字形，想一想它像什么"
        case .sound: "跟着读一读"
        case .words: "看看它能组成哪些词"
        case .sentence: "把它放进一句话里"
        case .game: "听提示，选出正确的字"
        case .writing: "用手指描一描"
        }
    }

    private func loadStats() {
        guard let data = UserDefaults.standard.data(forKey: statsKey) else { return }
        do {
            stats = try JSONDecoder().decode(HanziLearningStats.self, from: data)
        } catch {
            stats = HanziLearningStats()
        }
    }

    private func saveStats() {
        guard let data = try? JSONEncoder().encode(stats) else { return }
        UserDefaults.standard.set(data, forKey: statsKey)
    }
}

struct CGPointValue: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    let x: Double
    let y: Double

    init(_ point: CGPoint) {
        id = UUID()
        x = point.x
        y = point.y
    }

    var point: CGPoint {
        CGPoint(x: x, y: y)
    }
}
