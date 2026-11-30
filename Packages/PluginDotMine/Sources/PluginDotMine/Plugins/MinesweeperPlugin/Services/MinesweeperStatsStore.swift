import Foundation

struct MinesweeperBadgeDefinition: Equatable {
    let id: String
    let title: String
    let encouragement: String
}

struct MinesweeperStats: Codable, Equatable {
    static let empty = MinesweeperStats(
        schemaVersion: 1,
        gamesPlayed: 0,
        wins: 0,
        bestWinTime: nil,
        winsByDifficulty: [:],
        challengeStars: 0,
        badgeIDs: [],
        unlockedThemeIDs: ["stars_grass"]
    )

    var schemaVersion: Int
    var gamesPlayed: Int
    var wins: Int
    var bestWinTime: Int?
    var winsByDifficulty: [Difficulty: Int]
    var challengeStars: Int
    var badgeIDs: Set<String>
    var unlockedThemeIDs: Set<String>

    static let badgeDefinitions: [MinesweeperBadgeDefinition] = [
        MinesweeperBadgeDefinition(
            id: "first_grass",
            title: "第一片草地",
            encouragement: "你开始观察数字朋友了"
        ),
        MinesweeperBadgeDefinition(
            id: "steady_observer",
            title: "稳定观察员",
            encouragement: "你练习得更耐心了"
        ),
        MinesweeperBadgeDefinition(
            id: "first_treasure",
            title: "第一份泡泡宝藏",
            encouragement: "你找到了第一份宝藏"
        ),
        MinesweeperBadgeDefinition(
            id: "bubble_helper",
            title: "泡泡小帮手",
            encouragement: "你帮矿场找到了更多宝藏"
        ),
        MinesweeperBadgeDefinition(
            id: "difficulty_sprout",
            title: "小芽探险徽章",
            encouragement: "你完成了小芽探险"
        ),
    ]

    var childSummary: String {
        guard gamesPlayed > 0 else { return "还没有完成对局" }
        if let bestWinTime {
            return "找到 \(wins) 次宝藏，\(challengeStars) 颗星星，最快 \(bestWinTime) 秒"
        }
        return "练习了 \(gamesPlayed) 局，继续观察数字朋友"
    }

    var badgeSummary: String {
        guard !badgeIDs.isEmpty else { return "徽章还在路上" }
        return "已获得 \(badgeIDs.count) 枚泡泡徽章"
    }

    var themeSummary: String {
        "解锁 \(unlockedThemeIDs.count) 个矿场主题"
    }

    var rewardSummary: String {
        if wins > 0 {
            return "获得 \(challengeStars) 颗星星，\(badgeIDs.count) 枚徽章"
        }
        if gamesPlayed > 0 {
            return "完成练习，继续观察数字朋友"
        }
        return "开始第一片草地就能收集星星"
    }

    mutating func record(win: Bool, difficulty: Difficulty, timeElapsed: Int) {
        gamesPlayed += 1
        unlockPracticeBadges()
        unlockThemes()
        guard win else { return }

        wins += 1
        challengeStars += stars(for: difficulty, timeElapsed: timeElapsed)
        winsByDifficulty[difficulty, default: 0] += 1
        if let bestWinTime {
            self.bestWinTime = min(bestWinTime, timeElapsed)
        } else {
            bestWinTime = timeElapsed
        }
        unlockWinBadges(difficulty: difficulty)
        unlockThemes()
    }

    private mutating func unlockPracticeBadges() {
        if gamesPlayed >= 1 {
            badgeIDs.insert("first_grass")
        }
        if gamesPlayed >= 5 {
            badgeIDs.insert("steady_observer")
        }
    }

    private mutating func unlockWinBadges(difficulty: Difficulty) {
        if wins >= 1 {
            badgeIDs.insert("first_treasure")
        }
        if wins >= 3 {
            badgeIDs.insert("bubble_helper")
        }
        if winsByDifficulty[difficulty, default: 0] >= 1 {
            badgeIDs.insert("difficulty_\(difficulty.rawValue)")
        }
    }

    private func stars(for difficulty: Difficulty, timeElapsed: Int) -> Int {
        let baseStars = difficulty == .trailblazer ? 3 : 2
        return timeElapsed <= 180 ? baseStars + 1 : baseStars
    }

    private mutating func unlockThemes() {
        unlockedThemeIDs.insert("stars_grass")
        if challengeStars >= 3 {
            unlockedThemeIDs.insert("bubble_shallow_mine")
        }
        if challengeStars >= 8 {
            unlockedThemeIDs.insert("rainbow_vein")
        }
        if winsByDifficulty[.trailblazer, default: 0] >= 1 {
            unlockedThemeIDs.insert("moonlight_cave")
        }
        if wins >= 5 {
            unlockedThemeIDs.insert("starlight_cart_station")
        }
    }
}

enum MinesweeperStatsStore {
    static let fileName = "bubble-mine-stats-v1.json"

    static var statsURL: URL {
        let baseURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return baseURL
            .appendingPathComponent("DotMine", isDirectory: true)
            .appendingPathComponent(fileName)
    }

    static func load() -> MinesweeperStats {
        do {
            let data = try Data(contentsOf: statsURL)
            return try decoder.decode(MinesweeperStats.self, from: data)
        } catch {
            return .empty
        }
    }

    @discardableResult
    static func record(win: Bool, difficulty: Difficulty, timeElapsed: Int) -> MinesweeperStats {
        var stats = load()
        stats.record(win: win, difficulty: difficulty, timeElapsed: timeElapsed)
        try? save(stats)
        return stats
    }

    static func save(_ stats: MinesweeperStats) throws {
        try FileManager.default.createDirectory(at: statsURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try encoder.encode(stats)
        try data.write(to: statsURL, options: [.atomic])
    }

    private static var encoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }

    private static var decoder: JSONDecoder {
        JSONDecoder()
    }
}
