import Foundation

struct XiangqiLocalStats: Codable, Equatable {
    var gamesPlayed: Int
    var gamesWon: Int
    var lessonsCompleted: Int
    var puzzlesCompleted: Int

    init(gamesPlayed: Int = 0, gamesWon: Int = 0, lessonsCompleted: Int = 0, puzzlesCompleted: Int = 0) {
        self.gamesPlayed = gamesPlayed
        self.gamesWon = gamesWon
        self.lessonsCompleted = lessonsCompleted
        self.puzzlesCompleted = puzzlesCompleted
    }
}

struct XiangqiChapterProgress: Equatable, Identifiable {
    let area: XiangqiAcademyArea
    let completedCount: Int
    let totalCount: Int

    var id: XiangqiAcademyArea { area }
    var title: String { area.title }
    var isComplete: Bool { totalCount > 0 && completedCount == totalCount }
    var summary: String { "\(completedCount)/\(totalCount)" }
}

struct XiangqiProgressSummaryItem: Equatable, Identifiable {
    let id: String
    let title: String
    let value: String
    let detail: String
    let systemImage: String
}

struct XiangqiAcademyMapNode: Equatable, Identifiable {
    let visual: XiangqiAcademyAreaVisual
    let completedCount: Int
    let totalCount: Int
    let isSelected: Bool

    var id: XiangqiAcademyArea { visual.area }
    var title: String { visual.area.title }
    var progressText: String { "\(completedCount)/\(totalCount)" }
    var isComplete: Bool { totalCount > 0 && completedCount >= totalCount }
}

struct XiangqiAcademyProgress: Codable, Equatable {
    static let currentSchemaVersion = 2

    var schemaVersion: Int
    var completedLessonIDs: Set<String>
    var completedPuzzleIDs: Set<String>
    var earnedBadgeIDs: Set<String>
    var unlockedThemeIDs: Set<String>
    var selectedLessonID: String?
    var starCount: Int
    var localStats: XiangqiLocalStats
    var lastEncouragement: String?

    var isSupportedSchema: Bool {
        schemaVersion <= Self.currentSchemaVersion
    }

    var hasValidTotals: Bool {
        schemaVersion >= 0 &&
            starCount >= 0 &&
            localStats.gamesPlayed >= 0 &&
            localStats.gamesWon >= 0 &&
            localStats.lessonsCompleted >= 0 &&
            localStats.puzzlesCompleted >= 0 &&
            localStats.gamesWon <= localStats.gamesPlayed &&
            localStats.lessonsCompleted == completedLessonIDs.count &&
            localStats.puzzlesCompleted == completedPuzzleIDs.count &&
            unlockedThemeIDs.contains("xiangqi.playroom")
    }

    init(
        schemaVersion: Int = Self.currentSchemaVersion,
        completedLessonIDs: Set<String> = [],
        completedPuzzleIDs: Set<String> = [],
        earnedBadgeIDs: Set<String> = [],
        unlockedThemeIDs: Set<String> = ["xiangqi.playroom"],
        selectedLessonID: String? = nil,
        starCount: Int = 0,
        localStats: XiangqiLocalStats = XiangqiLocalStats(),
        lastEncouragement: String? = nil
    ) {
        self.schemaVersion = schemaVersion
        self.completedLessonIDs = completedLessonIDs
        self.completedPuzzleIDs = completedPuzzleIDs
        self.earnedBadgeIDs = earnedBadgeIDs
        self.unlockedThemeIDs = unlockedThemeIDs
        self.selectedLessonID = selectedLessonID
        self.starCount = starCount
        self.localStats = localStats
        self.lastEncouragement = lastEncouragement
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        schemaVersion = try container.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? 0
        completedLessonIDs = try container.decodeIfPresent(Set<String>.self, forKey: .completedLessonIDs) ?? []
        completedPuzzleIDs = try container.decodeIfPresent(Set<String>.self, forKey: .completedPuzzleIDs) ?? []
        earnedBadgeIDs = try container.decodeIfPresent(Set<String>.self, forKey: .earnedBadgeIDs) ?? []
        unlockedThemeIDs = try container.decodeIfPresent(Set<String>.self, forKey: .unlockedThemeIDs) ?? ["xiangqi.playroom"]
        selectedLessonID = try container.decodeIfPresent(String.self, forKey: .selectedLessonID)
        starCount = try container.decodeIfPresent(Int.self, forKey: .starCount) ?? 0
        localStats = try container.decodeIfPresent(XiangqiLocalStats.self, forKey: .localStats)
            ?? XiangqiLocalStats(
                lessonsCompleted: completedLessonIDs.count,
                puzzlesCompleted: completedPuzzleIDs.count
            )
        lastEncouragement = try container.decodeIfPresent(String.self, forKey: .lastEncouragement)
    }
}
