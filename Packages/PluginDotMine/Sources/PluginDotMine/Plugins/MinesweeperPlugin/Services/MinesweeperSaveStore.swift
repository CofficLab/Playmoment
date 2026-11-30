import Foundation

struct MinesweeperSaveGame: Codable {
    static let currentSchemaVersion = 2

    var schemaVersion: Int
    var savedAt: Date
    var difficulty: Difficulty
    var gameState: GameState
    var timeElapsed: Int
    var minesRemaining: Int
    var safetyBubblesRemaining: Int?
    var grid: [[Cell]]

    init(
        difficulty: Difficulty,
        gameState: GameState,
        timeElapsed: Int,
        minesRemaining: Int,
        safetyBubblesRemaining: Int,
        grid: [[Cell]]
    ) {
        self.schemaVersion = Self.currentSchemaVersion
        self.savedAt = Date()
        self.difficulty = difficulty
        self.gameState = gameState
        self.timeElapsed = timeElapsed
        self.minesRemaining = minesRemaining
        self.safetyBubblesRemaining = safetyBubblesRemaining
        self.grid = grid
    }

    var resolvedSafetyBubblesRemaining: Int {
        let migratedDefault = min(1, difficulty.safetyBubbleAllowance)
        return min(difficulty.safetyBubbleAllowance, max(0, safetyBubblesRemaining ?? migratedDefault))
    }

    func validate() throws {
        guard schemaVersion <= Self.currentSchemaVersion else {
            throw MinesweeperSaveStore.SaveError.unsupportedSchema(schemaVersion)
        }

        let config = difficulty.config
        guard grid.count == config.rows else {
            throw MinesweeperSaveStore.SaveError.invalidGrid
        }

        var mineCount = 0
        var flagCount = 0
        for rowIndex in 0..<grid.count {
            guard grid[rowIndex].count == config.cols else {
                throw MinesweeperSaveStore.SaveError.invalidGrid
            }

            for colIndex in 0..<grid[rowIndex].count {
                let cell = grid[rowIndex][colIndex]
                guard cell.row == rowIndex, cell.col == colIndex else {
                    throw MinesweeperSaveStore.SaveError.invalidGrid
                }
                if cell.isMine {
                    mineCount += 1
                }
                if cell.state == .flagged {
                    flagCount += 1
                }
            }
        }

        if gameState != .notStarted, mineCount != config.mines {
            throw MinesweeperSaveStore.SaveError.invalidMineCount
        }

        guard timeElapsed >= 0, minesRemaining == config.mines - flagCount else {
            throw MinesweeperSaveStore.SaveError.invalidCounters
        }

        guard (0...difficulty.safetyBubbleAllowance).contains(resolvedSafetyBubblesRemaining) else {
            throw MinesweeperSaveStore.SaveError.invalidSafetyBubbles
        }
    }
}

enum MinesweeperSaveStore {
    enum SaveError: Error {
        case unsupportedSchema(Int)
        case invalidGrid
        case invalidMineCount
        case invalidCounters
        case invalidSafetyBubbles
    }

    static let fileName = "bubble-mine-save-v1.json"

    static var saveURL: URL {
        let baseURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return baseURL
            .appendingPathComponent("DotMine", isDirectory: true)
            .appendingPathComponent(fileName)
    }

    static var backupSaveURL: URL {
        backupURL(for: saveURL)
    }

    static func load() -> MinesweeperSaveGame? {
        do {
            return try load(from: saveURL, backupURL: backupSaveURL)
        } catch {
            try? deleteSave()
            return nil
        }
    }

    static func load(from url: URL, backupURL: URL? = nil) throws -> MinesweeperSaveGame? {
        guard FileManager.default.fileExists(atPath: url.path) else {
            guard let backupURL, FileManager.default.fileExists(atPath: backupURL.path) else { return nil }
            return try decodeSave(at: backupURL)
        }

        do {
            return try decodeSave(at: url)
        } catch {
            guard let backupURL, FileManager.default.fileExists(atPath: backupURL.path) else {
                throw error
            }
            return try decodeSave(at: backupURL)
        }
    }

    static func save(_ saveGame: MinesweeperSaveGame) throws {
        try save(saveGame, to: saveURL, backupURL: backupSaveURL)
    }

    static func save(_ saveGame: MinesweeperSaveGame, to url: URL, backupURL: URL? = nil) throws {
        try saveGame.validate()
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        if let backupURL, FileManager.default.fileExists(atPath: url.path) {
            try? FileManager.default.removeItem(at: backupURL)
            try FileManager.default.copyItem(at: url, to: backupURL)
        }

        let data = try encoder.encode(saveGame)
        try data.write(to: url, options: [.atomic])
    }

    static func deleteSave() throws {
        for url in [saveURL, backupSaveURL] where FileManager.default.fileExists(atPath: url.path) {
            try FileManager.default.removeItem(at: url)
        }
    }

    static func backupURL(for url: URL) -> URL {
        url.appendingPathExtension("backup")
    }

    private static func decodeSave(at url: URL) throws -> MinesweeperSaveGame {
        let data = try Data(contentsOf: url)
        let save = try decoder.decode(MinesweeperSaveGame.self, from: data)
        try save.validate()
        return save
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
