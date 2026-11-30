import Foundation

struct MinesweeperLevelResult: Codable, Equatable {
    let levelID: String
    let chapterID: String
    let completed: Bool
    let skipped: Bool
    let stars: Int
    let bestTime: Int?
    let updatedAt: Date

    init(
        levelID: String,
        chapterID: String,
        completed: Bool,
        skipped: Bool = false,
        stars: Int,
        bestTime: Int?,
        updatedAt: Date = Date()
    ) {
        self.levelID = levelID
        self.chapterID = chapterID
        self.completed = completed
        self.skipped = skipped
        self.stars = min(3, max(0, stars))
        self.bestTime = bestTime.map { max(0, $0) }
        self.updatedAt = updatedAt
    }
}

struct MinesweeperChapterProgress: Equatable {
    let chapterID: String
    let completedLevels: Int
    let skippedLevels: Int
    let stars: Int
    let bestTotalTime: Int
}

struct MinesweeperLevelListItem: Equatable {
    let levelID: String
    let chapterID: String
    let isCompleted: Bool
    let isSkipped: Bool
    let stars: Int
    let bestTime: Int?
}

struct MinesweeperLevelProgress: Codable, Equatable {
    static let currentSchemaVersion = 1

    static let empty = MinesweeperLevelProgress(
        schemaVersion: currentSchemaVersion,
        levelResults: [:]
    )

    var schemaVersion: Int
    var levelResults: [String: MinesweeperLevelResult]

    mutating func record(_ result: MinesweeperLevelResult) {
        guard result.completed || result.skipped else { return }
        guard let existing = levelResults[result.levelID] else {
            levelResults[result.levelID] = result
            return
        }

        levelResults[result.levelID] = merged(existing: existing, new: result)
    }

    func chapterProgress(chapterID: String) -> MinesweeperChapterProgress {
        let results = levelResults.values.filter { $0.chapterID == chapterID }
        let bestTotalTime = results.compactMap(\.bestTime).reduce(0, +)

        return MinesweeperChapterProgress(
            chapterID: chapterID,
            completedLevels: results.filter(\.completed).count,
            skippedLevels: results.filter(\.skipped).count,
            stars: results.reduce(0) { $0 + $1.stars },
            bestTotalTime: bestTotalTime
        )
    }

    var completedLevelCount: Int {
        levelResults.values.filter(\.completed).count
    }

    var skippedLevelCount: Int {
        levelResults.values.filter(\.skipped).count
    }

    func levelListItems(chapterID: String? = nil) -> [MinesweeperLevelListItem] {
        levelResults.values
            .filter { chapterID == nil || $0.chapterID == chapterID }
            .sorted {
                if $0.chapterID == $1.chapterID {
                    return $0.levelID < $1.levelID
                }
                return $0.chapterID < $1.chapterID
            }
            .map {
                MinesweeperLevelListItem(
                    levelID: $0.levelID,
                    chapterID: $0.chapterID,
                    isCompleted: $0.completed,
                    isSkipped: $0.skipped,
                    stars: $0.stars,
                    bestTime: $0.bestTime
                )
            }
    }

    private func merged(
        existing: MinesweeperLevelResult,
        new: MinesweeperLevelResult
    ) -> MinesweeperLevelResult {
        MinesweeperLevelResult(
            levelID: new.levelID,
            chapterID: new.chapterID,
            completed: existing.completed || new.completed,
            skipped: existing.skipped || new.skipped,
            stars: max(existing.stars, new.stars),
            bestTime: bestTime(existing.bestTime, new.bestTime),
            updatedAt: new.updatedAt
        )
    }

    private func bestTime(_ lhs: Int?, _ rhs: Int?) -> Int? {
        switch (lhs, rhs) {
        case let (lhs?, rhs?): return min(lhs, rhs)
        case let (lhs?, nil): return lhs
        case let (nil, rhs?): return rhs
        case (nil, nil): return nil
        }
    }
}

enum MinesweeperLevelProgressStore {
    static let fileName = "bubble-mine-level-progress-v1.json"

    static var progressURL: URL {
        let baseURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return baseURL
            .appendingPathComponent("DotMine", isDirectory: true)
            .appendingPathComponent(fileName)
    }

    static func load() -> MinesweeperLevelProgress {
        do {
            return try load(from: progressURL)
        } catch {
            return .empty
        }
    }

    static func load(from url: URL) throws -> MinesweeperLevelProgress {
        let data = try Data(contentsOf: url)
        let progress = try decoder.decode(MinesweeperLevelProgress.self, from: data)
        guard progress.schemaVersion <= MinesweeperLevelProgress.currentSchemaVersion else {
            return .empty
        }
        return progress
    }

    static func save(_ progress: MinesweeperLevelProgress) throws {
        try save(progress, to: progressURL)
    }

    static func save(_ progress: MinesweeperLevelProgress, to url: URL) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try encoder.encode(progress)
        try data.write(to: url, options: [.atomic])
    }

    @discardableResult
    static func record(_ result: MinesweeperLevelResult) -> MinesweeperLevelProgress {
        var progress = load()
        progress.record(result)
        try? save(progress)
        return progress
    }

    private static var encoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }

    private static var decoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
