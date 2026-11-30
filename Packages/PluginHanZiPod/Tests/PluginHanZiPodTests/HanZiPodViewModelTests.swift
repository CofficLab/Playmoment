import CoreGraphics
import Foundation
import Testing

@testable import PluginHanZiPod

/// 汉字识字插件：学习状态机（ViewModel）
@Suite("PluginHanZiPod / 学习状态机", .serialized)
@MainActor
struct HanZiPodViewModelTests {
    /// 与 `HanZiPodViewModel.statsKey` 一致的存档键。
    private let statsKey = "HanZiPod.stats.v1"

    /// 造一个干净的 ViewModel：先清掉持久化存档，避免用例之间互相污染。
    private func makeViewModel() -> (HanZiPodViewModel, RecordingSpeechService) {
        UserDefaults.standard.removeObject(forKey: statsKey)
        let speech = RecordingSpeechService()
        let viewModel = HanZiPodViewModel(speech: speech)
        return (viewModel, speech)
    }

    // MARK: - 初始状态

    @Test("初始状态是第一节课的第一个步骤")
    func initialStateIsFirstLessonStep() {
        let (viewModel, _) = makeViewModel()

        #expect(viewModel.mode == .lesson)
        #expect(viewModel.lessonStep == .shape)
        // 声明时的初始文案是「每天认识 5 个字」，但 init 末尾会调用 select(first)，
        // 把它覆盖成「先看字形，再听读音」，因此实际可见的是后者。
        #expect(viewModel.message == "先看字形，再听读音")
        #expect(viewModel.stats.lessonsCompleted == 0)
        #expect(viewModel.stats.progress.isEmpty)
        #expect(viewModel.drawingLines.isEmpty)
    }

    @Test("初始状态每日字表为五个字且已选中第一个")
    func initialDailyCharactersAreSelected() {
        let (viewModel, _) = makeViewModel()

        #expect(viewModel.dailyCharacters.count == 5)
        #expect(viewModel.currentIndex == 0)
        #expect(viewModel.progressText == "1 / 5")
        #expect(viewModel.selectedCharacter.id == viewModel.dailyCharacters.first?.id)
        // 初始测验针对当前选中的字。
        #expect(viewModel.quiz.targetID == viewModel.selectedCharacter.id)
    }

    @Test("未掌握的字符显示四颗空星")
    func masteryTextShowsFourEmptyStarsInitially() {
        let (viewModel, _) = makeViewModel()

        #expect(viewModel.masteryText == "☆☆☆☆")
    }

    // MARK: - 选择与朗读

    @Test("切换字会重置步骤、画布与提示语")
    func selectResetsLessonState() {
        let (viewModel, _) = makeViewModel()
        let target = HanziLibrary.characters[5]
        viewModel.nextStep()
        viewModel.drawingLines = [[CGPointValue(CGPoint(x: 1, y: 1))]]

        viewModel.select(target)

        #expect(viewModel.selectedCharacter.id == target.id)
        #expect(viewModel.lessonStep == .shape)
        #expect(viewModel.mode == .lesson)
        #expect(viewModel.message == "先看字形，再听读音")
        #expect(viewModel.drawingLines.isEmpty)
        #expect(viewModel.quiz.targetID == target.id)
    }

    @Test("开始今天会朗读第一个字")
    func startTodaySpeaksFirstCharacter() {
        let (viewModel, speech) = makeViewModel()

        viewModel.startToday()

        #expect(speech.spokenTexts.contains(viewModel.selectedCharacter.spokenLesson))
        #expect(viewModel.lessonStep == .shape)
        #expect(viewModel.mode == .lesson)
        #expect(viewModel.currentIndex == 0)
    }

    @Test("朗读当前字会播报带声调拼音的课文")
    func speakCurrentReadsSpokenLesson() {
        let (viewModel, speech) = makeViewModel()

        viewModel.speakCurrent()

        #expect(speech.spokenTexts == [viewModel.selectedCharacter.spokenLesson])
    }

    // MARK: - 步骤推进

    @Test("逐步推进会切换步骤、模式与提示语")
    func nextStepWalksThroughLesson() {
        let (viewModel, speech) = makeViewModel()

        viewModel.nextStep()
        #expect(viewModel.lessonStep == .sound)
        #expect(viewModel.mode == .lesson)
        #expect(viewModel.message == "跟着读一读")
        // 进入读音步骤时会自动朗读一次。
        #expect(speech.spokenTexts.contains(viewModel.selectedCharacter.spokenLesson))

        viewModel.nextStep()
        #expect(viewModel.lessonStep == .words)
        #expect(viewModel.mode == .lesson)
        #expect(viewModel.message == "看看它能组成哪些词")

        viewModel.nextStep()
        #expect(viewModel.lessonStep == .sentence)
        #expect(viewModel.mode == .lesson)
        #expect(viewModel.message == "把它放进一句话里")

        viewModel.nextStep()
        #expect(viewModel.lessonStep == .game)
        #expect(viewModel.mode == .quiz)
        #expect(viewModel.message == "听提示，选出正确的字")

        viewModel.nextStep()
        #expect(viewModel.lessonStep == .writing)
        #expect(viewModel.mode == .writing)
        #expect(viewModel.message == "用手指描一描")
    }

    @Test("走到最后一步后再推进会完成整节课")
    func nextStepOnLastStepCompletesLesson() {
        let (viewModel, speech) = makeViewModel()
        for _ in 0..<5 {
            viewModel.nextStep()
        }
        #expect(viewModel.lessonStep == .writing)

        viewModel.nextStep()

        #expect(viewModel.mode == .completed)
        #expect(viewModel.message == "今天又认识了一个新字")
        #expect(viewModel.stats.lessonsCompleted == 1)
        #expect(viewModel.stats.stars == 2)
        #expect(speech.spokenTexts.contains("完成啦，\(viewModel.selectedCharacter.character)"))
    }

    @Test("第一步不能再后退")
    func previousStepStaysAtFirstStep() {
        let (viewModel, _) = makeViewModel()

        viewModel.previousStep()

        #expect(viewModel.lessonStep == .shape)
        #expect(viewModel.mode == .lesson)
        #expect(viewModel.message == "先看字形，再听读音")
    }

    @Test("后退会回到上一个步骤并恢复课程模式")
    func previousStepGoesBackOneStep() {
        let (viewModel, _) = makeViewModel()
        viewModel.nextStep()
        viewModel.nextStep()
        #expect(viewModel.lessonStep == .words)

        viewModel.previousStep()

        #expect(viewModel.lessonStep == .sound)
        #expect(viewModel.mode == .lesson)
        #expect(viewModel.message == "跟着读一读")
    }

    // MARK: - 答题与描红

    @Test("答对会增加星星并播报鼓励")
    func answeringCorrectlyRewardsStar() {
        let (viewModel, speech) = makeViewModel()
        let target = viewModel.quiz.options.first { $0.id == viewModel.quiz.targetID }
        #expect(target != nil)

        if let target {
            viewModel.answer(target)
        }

        #expect(viewModel.stats.quizzesAnswered == 1)
        #expect(viewModel.stats.correctAnswers == 1)
        #expect(viewModel.stats.stars == 1)
        #expect(viewModel.message == "答对了，得到一颗星")
        #expect(speech.spokenTexts.contains("答对了，\(viewModel.selectedCharacter.character)"))
    }

    @Test("答错不加星星也不播报")
    func answeringWronglyDoesNotReward() {
        let (viewModel, speech) = makeViewModel()
        let wrong = viewModel.quiz.options.first { $0.id != viewModel.quiz.targetID }
        #expect(wrong != nil)

        if let wrong {
            viewModel.answer(wrong)
        }

        #expect(viewModel.stats.quizzesAnswered == 1)
        #expect(viewModel.stats.correctAnswers == 0)
        #expect(viewModel.stats.stars == 0)
        #expect(viewModel.message == "再试一次，慢慢看")
        #expect(speech.spokenTexts.isEmpty)
    }

    @Test("答对后掌握度星级随之上升")
    func answeringCorrectlyRaisesMasteryStars() {
        let (viewModel, _) = makeViewModel()
        let target = viewModel.quiz.options.first { $0.id == viewModel.quiz.targetID }

        if let target {
            viewModel.answer(target)
        }

        #expect(viewModel.masteryText == "★☆☆☆")
    }

    @Test("完成描红会计数并给出提示")
    func completingWritingPracticeCountsPractice() {
        let (viewModel, _) = makeViewModel()

        viewModel.completeWritingPractice()

        #expect(viewModel.stats.writingPractices == 1)
        #expect(viewModel.message == "描红完成，手指很稳")
    }

    @Test("清空画布会移除所有描红轨迹")
    func clearDrawingRemovesAllStrokes() {
        let (viewModel, _) = makeViewModel()
        viewModel.drawingLines = [
            [CGPointValue(CGPoint(x: 1, y: 1)), CGPointValue(CGPoint(x: 2, y: 2))],
            [CGPointValue(CGPoint(x: 3, y: 3))],
        ]

        viewModel.clearDrawing()

        #expect(viewModel.drawingLines.isEmpty)
    }

    // MARK: - 课程完成与翻页

    @Test("完成课程会记录课时并进入完成模式")
    func completeLessonRecordsProgress() {
        let (viewModel, speech) = makeViewModel()

        viewModel.completeLesson()

        #expect(viewModel.mode == .completed)
        #expect(viewModel.message == "今天又认识了一个新字")
        #expect(viewModel.stats.lessonsCompleted == 1)
        #expect(viewModel.stats.stars == 2)
        #expect(speech.spokenTexts.contains("完成啦，\(viewModel.selectedCharacter.character)"))
    }

    @Test("下一个字会推进到列表中的后一个字")
    func nextCharacterAdvancesWithinDailyList() {
        let (viewModel, _) = makeViewModel()
        let first = viewModel.selectedCharacter.id

        viewModel.nextCharacter()

        #expect(viewModel.selectedCharacter.id != first)
        #expect(viewModel.currentIndex == 1)
        #expect(viewModel.progressText == "2 / 5")
    }

    @Test("走完一轮后回到第一个字并提示可以复习")
    func nextCharacterWrapsAroundAfterLastCharacter() {
        let (viewModel, _) = makeViewModel()
        for _ in 0..<4 {
            viewModel.nextCharacter()
        }
        #expect(viewModel.currentIndex == 4)

        viewModel.nextCharacter()

        #expect(viewModel.currentIndex == 0)
        #expect(viewModel.message == "今日一轮完成，可以复习啦")
    }

    @Test("清空学习记录会重置统计与每日字表")
    func resetStatsClearsEverything() {
        let (viewModel, _) = makeViewModel()
        viewModel.completeLesson()
        viewModel.answer(viewModel.quiz.options[0])
        #expect(viewModel.stats.lessonsCompleted == 1)

        viewModel.resetStats()

        #expect(viewModel.stats.lessonsCompleted == 0)
        #expect(viewModel.stats.quizzesAnswered == 0)
        #expect(viewModel.stats.stars == 0)
        #expect(viewModel.stats.progress.isEmpty)
        #expect(viewModel.message == "学习记录已清空")
    }

    // MARK: - 存档

    @Test("学习记录会写入存档并被新实例读回")
    func statsArePersistedAcrossInstances() throws {
        let (viewModel, _) = makeViewModel()
        viewModel.completeLesson()

        let data = UserDefaults.standard.data(forKey: statsKey)
        #expect(data != nil)

        let decoded = data.flatMap { try? JSONDecoder().decode(HanziLearningStats.self, from: $0) }
        #expect(decoded?.lessonsCompleted == 1)

        let restored = HanZiPodViewModel(speech: RecordingSpeechService())
        #expect(restored.stats.lessonsCompleted == 1)
        #expect(restored.stats.progress[viewModel.selectedCharacter.id] != nil)
    }

    @Test("损坏的存档会被忽略并回退到默认统计")
    func corruptedArchiveFallsBackToDefaults() {
        UserDefaults.standard.set(Data([0x00, 0x01, 0x02, 0x03]), forKey: statsKey)

        let viewModel = HanZiPodViewModel(speech: RecordingSpeechService())

        #expect(viewModel.stats.lessonsCompleted == 0)
        #expect(viewModel.stats.stars == 0)
        #expect(viewModel.stats.progress.isEmpty)
    }
}

/// 记录朗读内容的替身，避免在测试中真的出声。
@MainActor
final class RecordingSpeechService: HanziSpeechService {
    private(set) var spokenTexts: [String] = []
    private(set) var stopCount = 0

    func speak(_ text: String) {
        spokenTexts.append(text)
    }

    func stop() {
        stopCount += 1
    }
}
