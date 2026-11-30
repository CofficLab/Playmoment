import Foundation
import Testing

@testable import PluginGuessShapeColorPod

/// 成绩统计：连胜、命中率、平均用时与记录上限
@Suite("GuessStats / 成绩统计")
struct GuessStatsTests {
    private func record(
        outcome: GuessOutcome,
        duration: TimeInterval = 10,
        date: Date = Date(timeIntervalSince1970: 0)
    ) -> GuessRoundRecord {
        GuessRoundRecord(
            id: UUID(),
            itemID: "apple",
            itemName: "苹果",
            mode: .parentDescribes,
            outcome: outcome,
            duration: duration,
            date: date,
            keywords: ["红色"]
        )
    }

    @Test("初始状态为空，命中率与平均用时为 0")
    func initialStateIsEmpty() {
        let stats = GuessStats()
        #expect(stats.totalRounds == 0)
        #expect(stats.correctRounds == 0)
        #expect(stats.missedRounds == 0)
        #expect(stats.skippedRounds == 0)
        #expect(stats.currentStreak == 0)
        #expect(stats.bestStreak == 0)
        #expect(stats.records.isEmpty)
        #expect(stats.accuracy == 0)
        #expect(stats.averageCorrectDuration == 0)
    }

    @Test("答对会累计总数、连胜与最佳连胜")
    func correctRoundAccumulatesStreak() {
        var stats = GuessStats()
        stats.append(record(outcome: .correct, duration: 8))
        stats.append(record(outcome: .correct, duration: 12))

        #expect(stats.totalRounds == 2)
        #expect(stats.correctRounds == 2)
        #expect(stats.currentStreak == 2)
        #expect(stats.bestStreak == 2)
        #expect(stats.accuracy == 1.0)
        #expect(stats.averageCorrectDuration == 10)
    }

    @Test("不会与跳过都会中断当前连胜，但保留最佳连胜")
    func missedAndSkippedResetCurrentStreak() {
        var stats = GuessStats()
        stats.append(record(outcome: .correct))
        stats.append(record(outcome: .correct))
        stats.append(record(outcome: .missed))

        #expect(stats.currentStreak == 0)
        #expect(stats.bestStreak == 2)
        #expect(stats.missedRounds == 1)
        #expect(stats.totalRounds == 3)
        #expect(abs(stats.accuracy - 2.0 / 3.0) < 0.0001, "命中率计算异常：\(stats.accuracy)")

        stats.append(record(outcome: .skipped))
        #expect(stats.currentStreak == 0)
        #expect(stats.bestStreak == 2)
        #expect(stats.skippedRounds == 1)
    }

    @Test("未答对的回合不计入平均用时")
    func averageDurationOnlyCountsCorrectRounds() {
        var stats = GuessStats()
        stats.append(record(outcome: .correct, duration: 10))
        stats.append(record(outcome: .missed, duration: 100))

        #expect(stats.averageCorrectDuration == 10)
        #expect(stats.totalCorrectDuration == 10)
    }

    @Test("新记录插在队首，最多保留 80 条")
    func recordsAreNewestFirstAndCapped() {
        var stats = GuessStats()
        for index in 0..<90 {
            stats.append(
                record(
                    outcome: .correct,
                    date: Date(timeIntervalSince1970: TimeInterval(index))
                )
            )
        }

        #expect(stats.totalRounds == 90, "总轮次不受记录上限影响")
        #expect(stats.records.count == 80, "记录列表应被裁剪到 80 条")
        #expect(stats.records.first?.date == Date(timeIntervalSince1970: 89))
        #expect(stats.records.last?.date == Date(timeIntervalSince1970: 10))
    }

    @Test("重置成绩清空全部统计")
    func resetClearsEverything() {
        var stats = GuessStats()
        stats.append(record(outcome: .correct))
        stats.append(record(outcome: .missed))
        stats.reset()

        #expect(stats.totalRounds == 0)
        #expect(stats.correctRounds == 0)
        #expect(stats.missedRounds == 0)
        #expect(stats.skippedRounds == 0)
        #expect(stats.currentStreak == 0)
        #expect(stats.bestStreak == 0)
        #expect(stats.totalCorrectDuration == 0)
        #expect(stats.records.isEmpty)
    }

    @Test("成绩可完整编解码往返")
    func statsSurviveCodableRoundTrip() throws {
        var stats = GuessStats()
        stats.append(record(outcome: .correct, duration: 6))
        stats.append(record(outcome: .skipped, duration: 3))

        let data = try JSONEncoder().encode(stats)
        let decoded = try JSONDecoder().decode(GuessStats.self, from: data)

        #expect(decoded == stats)
    }
}
