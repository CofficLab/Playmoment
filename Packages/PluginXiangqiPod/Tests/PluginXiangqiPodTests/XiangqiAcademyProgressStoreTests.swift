import Foundation
import Testing

@testable import PluginXiangqiPod

/// 学习进度存储：课程/残局完成、对局统计、章节进度与主题解锁
@Suite("XiangqiAcademyProgressStore / 进度存储")
struct XiangqiAcademyProgressStoreTests {
    /// 每个用例使用独立 suite，避免共享 UserDefaults 互相污染。
    private func makeDefaults(_ name: String) -> UserDefaults {
        let defaults = UserDefaults(suiteName: "XiangqiTests.\(name)")!
        defaults.removePersistentDomain(forName: "XiangqiTests.\(name)")
        return defaults
    }

    // MARK: - 完成课程

    @Test("首次完成课程加星、记录徽章并更新统计")
    func firstLessonCompletionRewards() throws {
        let defaults = makeDefaults("lessonFirst")
        var progress = XiangqiAcademyProgress()
        let lesson = try #require(XiangqiAcademyEngine.lesson(id: "lesson-01"))

        XiangqiAcademyProgressStore.complete(lesson, in: &progress, stars: 1)

        #expect(progress.completedLessonIDs == [lesson.id])
        #expect(progress.earnedBadgeIDs.contains(lesson.rewardBadgeID))
        #expect(progress.starCount == 1)
        #expect(progress.localStats.lessonsCompleted == 1)
        #expect(progress.selectedLessonID == lesson.id)
        #expect(progress.lastEncouragement == lesson.successMessage)
    }

    @Test("重复完成同一课程不重复加星")
    func repeatedLessonCompletionDoesNotDoubleReward() throws {
        _ = makeDefaults("lessonRepeat")
        var progress = XiangqiAcademyProgress()
        let lesson = try #require(XiangqiAcademyEngine.lesson(id: "lesson-01"))

        XiangqiAcademyProgressStore.complete(lesson, in: &progress, stars: 2)
        let starsAfterFirst = progress.starCount
        XiangqiAcademyProgressStore.complete(lesson, in: &progress, stars: 2)

        #expect(progress.starCount == starsAfterFirst)
        #expect(progress.localStats.lessonsCompleted == 1)
    }

    @Test("负数星数不会把总星数拉为负值")
    func negativeStarsAreClampedToZero() throws {
        _ = makeDefaults("lessonNegative")
        var progress = XiangqiAcademyProgress()
        let lesson = try #require(XiangqiAcademyEngine.lesson(id: "lesson-01"))

        XiangqiAcademyProgressStore.complete(lesson, in: &progress, stars: -5)

        #expect(progress.starCount == 0)
    }

    // MARK: - 完成残局

    @Test("首次完成残局加星并授予星河徽章，返回 true")
    func firstPuzzleCompletionReturnsTrue() throws {
        _ = makeDefaults("puzzleFirst")
        var progress = XiangqiAcademyProgress()
        let puzzle = try #require(XiangqiEndgamePuzzleEngine.puzzle(id: "endgame-01"))

        let isFirst = XiangqiAcademyProgressStore.complete(puzzle, in: &progress)

        #expect(isFirst)
        #expect(progress.completedPuzzleIDs == [puzzle.id])
        #expect(progress.earnedBadgeIDs.contains("galaxy-puzzle"))
        #expect(progress.starCount == 1)
        #expect(progress.localStats.puzzlesCompleted == 1)
    }

    @Test("重复完成同一残局不重复加星，返回 false")
    func repeatedPuzzleCompletionReturnsFalse() throws {
        _ = makeDefaults("puzzleRepeat")
        var progress = XiangqiAcademyProgress()
        let puzzle = try #require(XiangqiEndgamePuzzleEngine.puzzle(id: "endgame-01"))

        #expect(XiangqiAcademyProgressStore.complete(puzzle, in: &progress))
        #expect(XiangqiAcademyProgressStore.complete(puzzle, in: &progress) == false)
        #expect(progress.starCount == 1)
    }

    // MARK: - 对局统计

    @Test("胜利与失败分别累加 gamesWon 与 gamesPlayed")
    func recordGameResultTracksWinsAndLosses() {
        _ = makeDefaults("gameResult")
        var progress = XiangqiAcademyProgress()

        XiangqiAcademyProgressStore.recordGameResult(won: true, in: &progress)
        #expect(progress.localStats.gamesPlayed == 1)
        #expect(progress.localStats.gamesWon == 1)

        XiangqiAcademyProgressStore.recordGameResult(won: false, in: &progress)
        #expect(progress.localStats.gamesPlayed == 2)
        #expect(progress.localStats.gamesWon == 1)
        #expect(progress.lastEncouragement == "再观察一次会更清楚。")
    }

    @Test("胜负统计在 Int.max 处饱和而不溢出")
    func gameStatsSaturateAtIntMax() {
        _ = makeDefaults("gameOverflow")
        var progress = XiangqiAcademyProgress()
        progress.localStats.gamesPlayed = Int.max
        progress.localStats.gamesWon = Int.max

        XiangqiAcademyProgressStore.recordGameResult(won: true, in: &progress)

        #expect(progress.localStats.gamesPlayed == Int.max)
        #expect(progress.localStats.gamesWon == Int.max)
    }

    // MARK: - 章节进度

    @Test("章节进度按区域汇总已完成课程")
    func chapterProgressAggregatesByArea() {
        let progress = XiangqiAcademyProgress()
        let chapters = XiangqiAcademyProgressStore.chapterProgress(in: progress)

        #expect(chapters.count == XiangqiAcademyArea.allCases.count)
        for chapter in chapters {
            #expect(chapter.totalCount == XiangqiAcademyEngine.lessons.filter { $0.area == chapter.area }.count)
            #expect(chapter.completedCount == 0)
            #expect(chapter.summary == "0/\(chapter.totalCount)")
            #expect(chapter.isComplete == false)
        }
        // 全部课程数与区域汇总一致
        #expect(chapters.reduce(0) { $0 + $1.totalCount } == XiangqiAcademyEngine.lessons.count)
    }

    @Test("完成某区域全部课程后该章节标记完成")
    func chapterCompletesWhenAllLessonsDone() throws {
        _ = makeDefaults("chapterDone")
        var progress = XiangqiAcademyProgress()
        let chapters = XiangqiAcademyProgressStore.chapterProgress(in: progress)
        let target = try #require(chapters.first)

        for lesson in XiangqiAcademyEngine.lessons where lesson.area == target.area {
            XiangqiAcademyProgressStore.complete(lesson, in: &progress)
        }

        let updated = try #require(
            XiangqiAcademyProgressStore.chapterProgress(in: progress).first { $0.area == target.area }
        )
        #expect(updated.completedCount == target.totalCount)
        #expect(updated.isComplete)
    }

    // MARK: - 主题解锁

    @Test("解锁主题需非空字符串，空串被忽略")
    func unlockThemeIgnoresEmptyID() {
        _ = makeDefaults("themeUnlock")
        var progress = XiangqiAcademyProgress()
        let before = progress.unlockedThemeIDs

        XiangqiAcademyProgressStore.unlockTheme("", in: &progress)
        #expect(progress.unlockedThemeIDs == before)

        XiangqiAcademyProgressStore.unlockTheme("xiangqi.classic", in: &progress)
        #expect(progress.unlockedThemeIDs.contains("xiangqi.classic"))
    }

    @Test("重复解锁同一主题幂等")
    func unlockThemeIsIdempotent() {
        _ = makeDefaults("themeIdempotent")
        var progress = XiangqiAcademyProgress()

        XiangqiAcademyProgressStore.unlockTheme("xiangqi.night", in: &progress)
        let count = progress.unlockedThemeIDs.count
        XiangqiAcademyProgressStore.unlockTheme("xiangqi.night", in: &progress)

        #expect(progress.unlockedThemeIDs.count == count)
    }

    // MARK: - 持久化

    @Test("保存后读取得到相同进度")
    func saveAndLoadRoundTrips() throws {
        let defaults = makeDefaults("roundTrip")
        var progress = XiangqiAcademyProgress()
        let lesson = try #require(XiangqiAcademyEngine.lesson(id: "lesson-02"))
        XiangqiAcademyProgressStore.complete(lesson, in: &progress, stars: 3)
        XiangqiAcademyProgressStore.unlockTheme("xiangqi.playroom", in: &progress)

        XiangqiAcademyProgressStore.save(progress, defaults: defaults)

        let loaded = XiangqiAcademyProgressStore.load(defaults: defaults)
        #expect(loaded.completedLessonIDs == progress.completedLessonIDs)
        #expect(loaded.starCount == progress.starCount)
        #expect(loaded.earnedBadgeIDs == progress.earnedBadgeIDs)
        #expect(loaded.selectedLessonID == progress.selectedLessonID)
    }

    @Test("无数据时返回带默认主题的全新进度")
    func loadWithoutDataReturnsFreshProgress() {
        let defaults = makeDefaults("fresh")
        let progress = XiangqiAcademyProgressStore.load(defaults: defaults)

        #expect(progress.completedLessonIDs.isEmpty)
        #expect(progress.starCount == 0)
        #expect(progress.unlockedThemeIDs == ["xiangqi.playroom"])
        #expect(progress.isSupportedSchema)
    }

    @Test("损坏数据被清除并回退到全新进度")
    func loadDiscardsCorruptedData() {
        let defaults = makeDefaults("corrupt")
        defaults.set(Data("not-json".utf8), forKey: XiangqiAcademyProgressStore.defaultKey)

        let progress = XiangqiAcademyProgressStore.load(defaults: defaults)

        #expect(progress == XiangqiAcademyProgress())
        #expect(defaults.data(forKey: XiangqiAcademyProgressStore.defaultKey) == nil)
    }

    @Test("未知内容 ID 的存档被判为无效并回退")
    func loadDiscardsUnknownContentIDs() throws {
        let defaults = makeDefaults("unknownIDs")
        var bogus = XiangqiAcademyProgress()
        bogus.completedLessonIDs = ["lesson-999"]
        bogus.localStats.lessonsCompleted = 1
        let data = try JSONEncoder().encode(bogus)
        defaults.set(data, forKey: XiangqiAcademyProgressStore.defaultKey)

        let progress = XiangqiAcademyProgressStore.load(defaults: defaults)

        #expect(progress == XiangqiAcademyProgress())
    }

    @Test("统计与集合数量不一致的存档被判为无效")
    func loadDiscardsInconsistentStats() {
        let defaults = makeDefaults("inconsistent")
        var progress = XiangqiAcademyProgress()
        progress.completedLessonIDs = ["lesson-01", "lesson-02"]
        progress.localStats.lessonsCompleted = 1  // 与集合数量不符
        if let data = try? JSONEncoder().encode(progress) {
            defaults.set(data, forKey: XiangqiAcademyProgressStore.defaultKey)
        }

        let loaded = XiangqiAcademyProgressStore.load(defaults: defaults)

        #expect(loaded.completedLessonIDs.isEmpty)
        #expect(loaded.localStats.lessonsCompleted == 0)
    }

    @Test("胜场数超过总场次的存档被判为无效")
    func loadDiscardsImpossibleWinRatio() {
        let defaults = makeDefaults("winRatio")
        var progress = XiangqiAcademyProgress()
        progress.localStats.gamesPlayed = 1
        progress.localStats.gamesWon = 5
        if let data = try? JSONEncoder().encode(progress) {
            defaults.set(data, forKey: XiangqiAcademyProgressStore.defaultKey)
        }

        let loaded = XiangqiAcademyProgressStore.load(defaults: defaults)

        #expect(loaded.localStats.gamesPlayed == 0)
        #expect(loaded.localStats.gamesWon == 0)
    }

    @Test("缺少默认主题的存档被判为无效")
    func loadDiscardsMissingDefaultTheme() {
        let defaults = makeDefaults("noTheme")
        var progress = XiangqiAcademyProgress()
        progress.unlockedThemeIDs = []
        if let data = try? JSONEncoder().encode(progress) {
            defaults.set(data, forKey: XiangqiAcademyProgressStore.defaultKey)
        }

        let loaded = XiangqiAcademyProgressStore.load(defaults: defaults)

        #expect(loaded.unlockedThemeIDs == ["xiangqi.playroom"])
    }

    @Test("旧版本 schema 会被归一化到当前版本")
    func loadNormalizesOutdatedSchema() throws {
        let defaults = makeDefaults("oldSchema")
        let lesson = try #require(XiangqiAcademyEngine.lesson(id: "lesson-01"))
        var legacy = XiangqiAcademyProgress()
        legacy.schemaVersion = 1
        legacy.completedLessonIDs = [lesson.id]
        legacy.localStats.lessonsCompleted = 1
        legacy.starCount = 2
        let data = try JSONEncoder().encode(legacy)
        defaults.set(data, forKey: XiangqiAcademyProgressStore.defaultKey)

        let loaded = XiangqiAcademyProgressStore.load(defaults: defaults)

        #expect(loaded.schemaVersion == XiangqiAcademyProgress.currentSchemaVersion)
        #expect(loaded.completedLessonIDs == [lesson.id])
        #expect(loaded.starCount == 2)
    }

    @Test("高于当前版本的 schema 被拒绝")
    func loadDiscardsFutureSchema() {
        let defaults = makeDefaults("futureSchema")
        var future = XiangqiAcademyProgress()
        future.schemaVersion = XiangqiAcademyProgress.currentSchemaVersion + 1
        if let data = try? JSONEncoder().encode(future) {
            defaults.set(data, forKey: XiangqiAcademyProgressStore.defaultKey)
        }

        let loaded = XiangqiAcademyProgressStore.load(defaults: defaults)

        #expect(loaded == XiangqiAcademyProgress())
    }

    @Test("自定义 key 的存档互不干扰")
    func customKeysAreIsolated() throws {
        let defaults = makeDefaults("keys")
        let lesson = try #require(XiangqiAcademyEngine.lesson(id: "lesson-03"))
        var progress = XiangqiAcademyProgress()
        XiangqiAcademyProgressStore.complete(lesson, in: &progress)

        XiangqiAcademyProgressStore.save(progress, defaults: defaults, key: "custom.key")

        #expect(XiangqiAcademyProgressStore.load(defaults: defaults, key: "custom.key").starCount == 1)
        #expect(XiangqiAcademyProgressStore.load(defaults: defaults, key: "other.key") == XiangqiAcademyProgress())
    }
}
