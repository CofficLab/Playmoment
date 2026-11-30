import CoreGraphics
import Foundation
import Testing

@testable import PluginHanZiPod

/// 汉字识字插件：数据模型、字库与拼音扩展
@Suite("PluginHanZiPod / 模型与字库", .serialized)
struct HanziLearningModelTests {
    // MARK: - 枚举

    @Test("学习模式覆盖课程、测验、书写与完成")
    func learningModesCoverAllStages() {
        #expect(HanziLearningMode.lesson.rawValue == "lesson")
        #expect(HanziLearningMode.quiz.rawValue == "quiz")
        #expect(HanziLearningMode.writing.rawValue == "writing")
        #expect(HanziLearningMode.completed.rawValue == "completed")
    }

    @Test("课程共六步，各自有标题与图标")
    func lessonStepsHaveTitleAndSymbol() {
        #expect(LessonStep.allCases.count == 6)
        #expect(
            LessonStep.allCases.map(\.rawValue)
                == ["shape", "sound", "words", "sentence", "game", "writing"]
        )

        #expect(LessonStep.shape.title == "看一看")
        #expect(LessonStep.sound.title == "读一读")
        #expect(LessonStep.words.title == "组词")
        #expect(LessonStep.sentence.title == "放进句子")
        #expect(LessonStep.game.title == "选一选")
        #expect(LessonStep.writing.title == "描一描")

        #expect(LessonStep.shape.symbol == "eye.fill")
        #expect(LessonStep.sound.symbol == "speaker.wave.2.fill")
        #expect(LessonStep.words.symbol == "textformat")
        #expect(LessonStep.sentence.symbol == "text.quote")
        #expect(LessonStep.game.symbol == "hand.tap.fill")
        #expect(LessonStep.writing.symbol == "pencil.tip.crop.circle.fill")

        for step in LessonStep.allCases {
            #expect(step.id == step.rawValue)
        }
    }

    // MARK: - 字库

    @Test("字库收录二十个字，编号与字形一致")
    func libraryHasTwentyUniqueCharacters() {
        #expect(HanziLibrary.characters.count == 20)

        let ids = HanziLibrary.characters.map(\.id)
        #expect(Set(ids).count == 20)
        for character in HanziLibrary.characters {
            #expect(character.id == character.character)
            #expect(character.words.count == 3)
            #expect(character.strokeCount > 0)
            #expect(character.difficulty >= 1)
        }
    }

    @Test("每日字表默认取五个字，并按掌握度与难度排序")
    func dailyCharactersSortByMasteryThenDifficulty() {
        let empty = HanziLearningStats()
        let daily = HanziLibrary.dailyCharacters(stats: empty)

        #expect(daily.count == 5)
        #expect(Set(daily.map(\.id)).count == 5)
        // 全部未掌握时先按难度排，最前面五个都是难度 1 的字。
        #expect(daily.allSatisfy { $0.difficulty == 1 })
    }

    @Test("每日字表会剔除掌握度更高的字")
    func dailyCharactersSkipMasteredCharacters() {
        var stats = HanziLearningStats()
        var mastered = HanziProgress(id: "日")
        mastered.mastery = 4
        var halfway = HanziProgress(id: "月")
        halfway.mastery = 2
        stats.progress["日"] = mastered
        stats.progress["月"] = halfway

        let daily = HanziLibrary.dailyCharacters(limit: 5, stats: stats)

        #expect(daily.count == 5)
        #expect(daily.contains { $0.id == "日" } == false)
        #expect(daily.contains { $0.id == "月" } == false)
    }

    @Test("每日字表的数量上限可以被调用方指定")
    func dailyCharactersHonourLimit() {
        let empty = HanziLearningStats()

        #expect(HanziLibrary.dailyCharacters(limit: 0, stats: empty).isEmpty)
        #expect(HanziLibrary.dailyCharacters(limit: 3, stats: empty).count == 3)
        #expect(HanziLibrary.dailyCharacters(limit: 100, stats: empty).count == 20)
    }

    @Test("测验题含四个选项且目标字必然在内")
    func quizContainsTargetAndThreeDistractors() {
        let target = HanziLibrary.characters[3]
        let quiz = HanziLibrary.makeQuiz(for: target)

        #expect(quiz.targetID == target.id)
        #expect(quiz.options.count == 4)
        #expect(Set(quiz.options.map(\.id)).count == 4)
        #expect(quiz.options.filter { $0.id == target.id }.count == 1)
        #expect(quiz.options.contains { $0.character == target.character })
        #expect(quiz.prompt.contains(target.pinyinWithTone))
        #expect(quiz.prompt.contains(target.meaning))
    }

    @Test("带声调拼音与朗读文本按实现拼接")
    func pinyinExtensionsFollowImplementation() {
        let character = HanziLibrary.characters[0]

        #expect(character.pinyin == "ri")
        #expect(character.tone == 4)
        #expect(character.pinyinWithTone == "ri4")
        #expect(
            character.spokenLesson
                == "日，ri4。太阳，也表示一天。像圆圆的太阳，中间有一道光。"
        )
    }

    // MARK: - 进度与统计

    @Test("没有练习记录时正确率为零")
    func accuracyIsZeroWithoutPractice() {
        let progress = HanziProgress(id: "日")

        #expect(progress.seenCount == 0)
        #expect(progress.correctCount == 0)
        #expect(progress.accuracy == 0)
    }

    @Test("正确率按答对次数除以练习次数")
    func accuracyIsRatioOfCorrectToSeen() {
        var progress = HanziProgress(id: "日")
        progress.seenCount = 4
        progress.correctCount = 2

        #expect(progress.accuracy == 0.5)
    }

    @Test("掌握字数统计掌握度达到三及以上的字")
    func masteredCountCountsHighMasteryCharacters() {
        var stats = HanziLearningStats()
        var high = HanziProgress(id: "a")
        high.mastery = 3
        var mid = HanziProgress(id: "b")
        mid.mastery = 2
        var top = HanziProgress(id: "c")
        top.mastery = 4
        stats.progress = ["a": high, "b": mid, "c": top]

        #expect(stats.masteredCount == 2)
    }

    @Test("未答题时正确率文本为零百分比")
    func accuracyTextIsZeroPercentWithoutQuizzes() {
        #expect(HanziLearningStats().accuracyText == "0%")
    }

    @Test("正确率文本按整数百分比展示")
    func accuracyTextRoundsToIntegerPercent() {
        var stats = HanziLearningStats()
        stats.quizzesAnswered = 3
        stats.correctAnswers = 1

        #expect(stats.accuracyText == "33%")
    }

    @Test("完成一节课会增加课时与星星并写入进度")
    func recordLessonUpdatesCountersAndProgress() {
        var stats = HanziLearningStats()

        stats.recordLesson(characterID: "日")

        #expect(stats.lessonsCompleted == 1)
        #expect(stats.stars == 2)
        #expect(stats.quizzesAnswered == 0)

        let item = stats.progress["日"]
        #expect(item != nil)
        #expect(item?.seenCount == 1)
        #expect(item?.mastery == 1)
        #expect(item?.lastPracticedAt != nil)

        let due = item?.reviewDueAt
        #expect(due != nil)
        if let due {
            // 掌握度 1 时复习时间在三天后。
            let seconds = due.timeIntervalSinceNow
            #expect(abs(seconds - 3 * 24 * 60 * 60) < 120)
        }
    }

    @Test("连续完成课程时掌握度封顶为四")
    func recordLessonCapsMasteryAtFour() {
        var stats = HanziLearningStats()
        var progress = HanziProgress(id: "日")
        progress.mastery = 4
        stats.progress["日"] = progress

        stats.recordLesson(characterID: "日")

        #expect(stats.progress["日"]?.mastery == 4)
        #expect(stats.lessonsCompleted == 1)
    }

    @Test("答对会增加星星与掌握度")
    func recordQuizOnCorrectAnswer() {
        var stats = HanziLearningStats()

        stats.recordQuiz(characterID: "月", isCorrect: true)

        #expect(stats.quizzesAnswered == 1)
        #expect(stats.correctAnswers == 1)
        #expect(stats.stars == 1)
        #expect(stats.progress["月"]?.correctCount == 1)
        #expect(stats.progress["月"]?.seenCount == 1)
        #expect(stats.progress["月"]?.mastery == 1)
    }

    @Test("答错不加星星并降低掌握度")
    func recordQuizOnWrongAnswer() {
        var stats = HanziLearningStats()

        stats.recordQuiz(characterID: "月", isCorrect: false)

        #expect(stats.quizzesAnswered == 1)
        #expect(stats.correctAnswers == 0)
        #expect(stats.stars == 0)
        #expect(stats.progress["月"]?.correctCount == 0)
        #expect(stats.progress["月"]?.seenCount == 1)
        #expect(stats.progress["月"]?.mastery == 0)
    }

    @Test("掌握度不会低于零")
    func recordQuizKeepsMasteryNonNegative() {
        var stats = HanziLearningStats()
        var progress = HanziProgress(id: "月")
        progress.mastery = 0
        stats.progress["月"] = progress

        stats.recordQuiz(characterID: "月", isCorrect: false)

        #expect(stats.progress["月"]?.mastery == 0)
    }

    @Test("测验答对时掌握度同样封顶为四")
    func recordQuizCapsMasteryAtFour() {
        var stats = HanziLearningStats()
        var progress = HanziProgress(id: "日")
        progress.mastery = 4
        stats.progress["日"] = progress

        stats.recordQuiz(characterID: "日", isCorrect: true)

        #expect(stats.progress["日"]?.mastery == 4)
    }

    @Test("完成描红会计数但不影响掌握度")
    func recordWritingOnlyCountsPractice() {
        var stats = HanziLearningStats()

        stats.recordWriting(characterID: "水")

        #expect(stats.writingPractices == 1)
        #expect(stats.stars == 1)
        #expect(stats.progress["水"]?.writingCount == 1)
        #expect(stats.progress["水"]?.seenCount == 0)
        #expect(stats.progress["水"]?.mastery == 0)
        #expect(stats.progress["水"]?.lastPracticedAt != nil)
    }

    @Test("重置统计会清空所有计数与进度")
    func resetClearsEverything() {
        var stats = HanziLearningStats()
        stats.recordLesson(characterID: "日")
        stats.recordQuiz(characterID: "日", isCorrect: true)
        stats.recordWriting(characterID: "日")

        stats.reset()

        #expect(stats.lessonsCompleted == 0)
        #expect(stats.quizzesAnswered == 0)
        #expect(stats.correctAnswers == 0)
        #expect(stats.writingPractices == 0)
        #expect(stats.stars == 0)
        #expect(stats.progress.isEmpty)
    }

    // MARK: - 编解码

    @Test("汉字、测验与统计都能编码解码往返")
    func modelsRoundTripThroughCodable() throws {
        let character = HanziLibrary.characters[0]
        let characterData = try JSONEncoder().encode(character)
        let decodedCharacter = try JSONDecoder().decode(HanziCharacter.self, from: characterData)
        #expect(decodedCharacter == character)

        let quiz = HanziLibrary.makeQuiz(for: character)
        let quizData = try JSONEncoder().encode(quiz)
        let decodedQuiz = try JSONDecoder().decode(HanziQuiz.self, from: quizData)
        #expect(decodedQuiz == quiz)

        var stats = HanziLearningStats()
        stats.recordLesson(characterID: "日")
        stats.recordQuiz(characterID: "日", isCorrect: true)
        stats.recordWriting(characterID: "日")
        let statsData = try JSONEncoder().encode(stats)
        let decodedStats = try JSONDecoder().decode(HanziLearningStats.self, from: statsData)
        #expect(decodedStats == stats)
        #expect(decodedStats.progress["日"]?.mastery == 2)
    }

    @Test("描红坐标点可以由 CGPoint 构造并还原")
    func cgPointValueRoundTrips() {
        let value = CGPointValue(CGPoint(x: 12.5, y: -3.25))

        #expect(value.x == 12.5)
        #expect(value.y == -3.25)
        #expect(value.point == CGPoint(x: 12.5, y: -3.25))

        // 每个描红点都有独立身份。
        let other = CGPointValue(CGPoint(x: 0, y: 0))
        #expect(value.id != other.id)
    }
}
