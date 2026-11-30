import Foundation

enum XiangqiAcademyProgressStore {
    static let defaultKey = "XiangqiPod.academyProgress"

    static func load(defaults: UserDefaults = .standard, key: String = defaultKey) -> XiangqiAcademyProgress {
        guard let data = defaults.data(forKey: key) else {
            return XiangqiAcademyProgress()
        }
        guard let progress = try? JSONDecoder().decode(XiangqiAcademyProgress.self, from: data),
              progress.isSupportedSchema,
              progress.hasValidTotals,
              hasKnownContentIDs(progress) else {
            defaults.removeObject(forKey: key)
            return XiangqiAcademyProgress()
        }
        var normalized = progress
        normalized.schemaVersion = XiangqiAcademyProgress.currentSchemaVersion
        if normalized != progress {
            save(normalized, defaults: defaults, key: key)
        }
        return normalized
    }

    static func save(_ progress: XiangqiAcademyProgress, defaults: UserDefaults = .standard, key: String = defaultKey) {
        guard let data = try? JSONEncoder().encode(progress) else { return }
        defaults.set(data, forKey: key)
    }

    static func complete(
        _ lesson: XiangqiAcademyLesson,
        in progress: inout XiangqiAcademyProgress,
        stars: Int = 1
    ) {
        let isFirstCompletion = progress.completedLessonIDs.insert(lesson.id).inserted
        progress.earnedBadgeIDs.insert(lesson.rewardBadgeID)
        progress.selectedLessonID = lesson.id
        if isFirstCompletion {
            progress.starCount = addingReward(stars, to: progress.starCount)
        }
        progress.localStats.lessonsCompleted = progress.completedLessonIDs.count
        progress.lastEncouragement = lesson.successMessage
    }

    static func complete(
        _ puzzle: XiangqiEndgamePuzzle,
        in progress: inout XiangqiAcademyProgress,
        stars: Int = 1
    ) -> Bool {
        let isFirstCompletion = progress.completedPuzzleIDs.insert(puzzle.id).inserted
        progress.earnedBadgeIDs.insert("galaxy-puzzle")
        if isFirstCompletion {
            progress.starCount = addingReward(stars, to: progress.starCount)
        }
        progress.localStats.puzzlesCompleted = progress.completedPuzzleIDs.count
        progress.lastEncouragement = puzzle.successMessage
        return isFirstCompletion
    }

    static func recordGameResult(won: Bool, in progress: inout XiangqiAcademyProgress) {
        progress.localStats.gamesPlayed = incrementing(progress.localStats.gamesPlayed)
        if won {
            progress.localStats.gamesWon = incrementing(progress.localStats.gamesWon)
            progress.lastEncouragement = "你完成了一次精彩复盘。"
        } else {
            progress.lastEncouragement = "再观察一次会更清楚。"
        }
    }

    static func chapterProgress(
        in progress: XiangqiAcademyProgress,
        lessons: [XiangqiAcademyLesson] = XiangqiAcademyEngine.lessons
    ) -> [XiangqiChapterProgress] {
        XiangqiAcademyArea.allCases.map { area in
            let areaLessons = lessons.filter { $0.area == area }
            let completedCount = areaLessons.filter { progress.completedLessonIDs.contains($0.id) }.count
            return XiangqiChapterProgress(
                area: area,
                completedCount: completedCount,
                totalCount: areaLessons.count
            )
        }
    }

    static func unlockTheme(_ themeID: String, in progress: inout XiangqiAcademyProgress) {
        guard !themeID.isEmpty else { return }
        progress.unlockedThemeIDs.insert(themeID)
    }

    private static func hasKnownContentIDs(_ progress: XiangqiAcademyProgress) -> Bool {
        let lessonIDs = Set(XiangqiAcademyEngine.lessons.map(\.id))
        let puzzleIDs = Set(XiangqiEndgamePuzzleEngine.puzzles.map(\.id))
        let badgeIDs = Set(XiangqiAcademyEngine.badges.map(\.id))
        let themeIDs = Set(XiangqiThemePalettes.all.map(\.id))
        return progress.completedLessonIDs.isSubset(of: lessonIDs) &&
            progress.completedPuzzleIDs.isSubset(of: puzzleIDs) &&
            progress.earnedBadgeIDs.isSubset(of: badgeIDs) &&
            progress.unlockedThemeIDs.isSubset(of: themeIDs) &&
            progress.selectedLessonID.map(lessonIDs.contains) ?? true
    }

    private static func addingReward(_ stars: Int, to current: Int) -> Int {
        let added = current.addingReportingOverflow(max(0, stars))
        return added.overflow ? Int.max : max(0, added.partialValue)
    }

    private static func incrementing(_ value: Int) -> Int {
        value == Int.max ? Int.max : value + 1
    }
}
