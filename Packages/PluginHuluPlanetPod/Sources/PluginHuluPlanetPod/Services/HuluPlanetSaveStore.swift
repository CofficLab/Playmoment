import Foundation

struct HuluPlanetSaveGame: Codable {
    static let currentSchemaVersion = 14

    var schemaVersion: Int
    var savedAt: Date
    var tiles: [PlanetTile]
    var buildingUpgrades: [BuildingUpgradeState]
    var unlockedRegions: Set<RegionKind>
    var claimedThemeCollectionIDs: Set<String>
    var wallet: ResourceWallet
    var quests: [Quest]
    var dailyTasks: [DailyTask]
    var dailyTaskDateKey: String
    var weeklyTasks: [WeeklyTask]
    var weeklyTaskWeekKey: String
    var residents: [Resident]
    var selectedTool: BuildTool
    var selectedCoordinate: PlanetCoordinate?
    var movingBuilding: BuildingKind?
    var movingFromCoordinate: PlanetCoordinate?
    var undoStack: [CitySnapshot]
    var tutorialStep: TutorialStep
    var chapterOneStoryStep: ChapterOneStoryStep
    var chapterTwoStoryStep: ChapterTwoStoryStep
    var chapterThreeStoryStep: ChapterThreeStoryStep
    var chapterFourStoryStep: ChapterFourStoryStep
    var chapterFiveStoryStep: ChapterFiveStoryStep
    var chapterSixStoryStep: ChapterSixStoryStep
    var message: String

    enum CodingKeys: String, CodingKey {
        case schemaVersion
        case savedAt
        case tiles
        case buildingUpgrades
        case unlockedRegions
        case claimedThemeCollectionIDs
        case wallet
        case quests
        case dailyTasks
        case dailyTaskDateKey
        case weeklyTasks
        case weeklyTaskWeekKey
        case residents
        case selectedTool
        case selectedCoordinate
        case movingBuilding
        case movingFromCoordinate
        case undoStack
        case tutorialStep
        case chapterOneStoryStep
        case chapterTwoStoryStep
        case chapterThreeStoryStep
        case chapterFourStoryStep
        case chapterFiveStoryStep
        case chapterSixStoryStep
        case message
    }

    init(
        tiles: [PlanetTile],
        buildingUpgrades: [BuildingUpgradeState] = [],
        unlockedRegions: Set<RegionKind>? = nil,
        claimedThemeCollectionIDs: Set<String> = [],
        wallet: ResourceWallet,
        quests: [Quest],
        dailyTasks: [DailyTask],
        dailyTaskDateKey: String,
        weeklyTasks: [WeeklyTask],
        weeklyTaskWeekKey: String,
        residents: [Resident],
        selectedTool: BuildTool,
        selectedCoordinate: PlanetCoordinate?,
        movingBuilding: BuildingKind?,
        movingFromCoordinate: PlanetCoordinate?,
        undoStack: [CitySnapshot],
        tutorialStep: TutorialStep,
        chapterOneStoryStep: ChapterOneStoryStep,
        chapterTwoStoryStep: ChapterTwoStoryStep,
        chapterThreeStoryStep: ChapterThreeStoryStep,
        chapterFourStoryStep: ChapterFourStoryStep,
        chapterFiveStoryStep: ChapterFiveStoryStep,
        chapterSixStoryStep: ChapterSixStoryStep,
        message: String
    ) {
        self.schemaVersion = Self.currentSchemaVersion
        self.savedAt = Date()
        self.tiles = tiles
        self.buildingUpgrades = buildingUpgrades
        self.unlockedRegions = unlockedRegions ?? GrowthCatalog.inferredUnlockedRegions(from: tiles)
        self.claimedThemeCollectionIDs = claimedThemeCollectionIDs
        self.wallet = wallet
        self.quests = quests
        self.dailyTasks = dailyTasks
        self.dailyTaskDateKey = dailyTaskDateKey
        self.weeklyTasks = weeklyTasks
        self.weeklyTaskWeekKey = weeklyTaskWeekKey
        self.residents = residents
        self.selectedTool = selectedTool
        self.selectedCoordinate = selectedCoordinate
        self.movingBuilding = movingBuilding
        self.movingFromCoordinate = movingFromCoordinate
        self.undoStack = undoStack
        self.tutorialStep = tutorialStep
        self.chapterOneStoryStep = chapterOneStoryStep
        self.chapterTwoStoryStep = chapterTwoStoryStep
        self.chapterThreeStoryStep = chapterThreeStoryStep
        self.chapterFourStoryStep = chapterFourStoryStep
        self.chapterFiveStoryStep = chapterFiveStoryStep
        self.chapterSixStoryStep = chapterSixStoryStep
        self.message = message
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        schemaVersion = try container.decode(Int.self, forKey: .schemaVersion)
        savedAt = try container.decode(Date.self, forKey: .savedAt)
        tiles = try container.decode([PlanetTile].self, forKey: .tiles)
        buildingUpgrades = try container.decodeIfPresent([BuildingUpgradeState].self, forKey: .buildingUpgrades) ?? []
        unlockedRegions = try container.decodeIfPresent(Set<RegionKind>.self, forKey: .unlockedRegions)
            ?? GrowthCatalog.inferredUnlockedRegions(from: tiles)
        claimedThemeCollectionIDs = try container.decodeIfPresent(Set<String>.self, forKey: .claimedThemeCollectionIDs) ?? []
        wallet = try container.decode(ResourceWallet.self, forKey: .wallet)
        quests = try container.decode([Quest].self, forKey: .quests)
        dailyTasks = try container.decodeIfPresent([DailyTask].self, forKey: .dailyTasks) ?? []
        dailyTaskDateKey = try container.decodeIfPresent(String.self, forKey: .dailyTaskDateKey) ?? "legacy"
        weeklyTasks = try container.decodeIfPresent([WeeklyTask].self, forKey: .weeklyTasks) ?? []
        weeklyTaskWeekKey = try container.decodeIfPresent(String.self, forKey: .weeklyTaskWeekKey) ?? "legacy"
        residents = try container.decode([Resident].self, forKey: .residents)
        selectedTool = try container.decodeIfPresent(BuildTool.self, forKey: .selectedTool) ?? .road
        selectedCoordinate = try container.decodeIfPresent(PlanetCoordinate.self, forKey: .selectedCoordinate)
        movingBuilding = try container.decodeIfPresent(BuildingKind.self, forKey: .movingBuilding)
        movingFromCoordinate = try container.decodeIfPresent(PlanetCoordinate.self, forKey: .movingFromCoordinate)
        undoStack = try container.decodeIfPresent([CitySnapshot].self, forKey: .undoStack) ?? []
        tutorialStep = try container.decodeIfPresent(TutorialStep.self, forKey: .tutorialStep) ?? .buildFirstRoad
        chapterOneStoryStep = try container.decodeIfPresent(ChapterOneStoryStep.self, forKey: .chapterOneStoryStep) ?? .landing
        chapterTwoStoryStep = try container.decodeIfPresent(ChapterTwoStoryStep.self, forKey: .chapterTwoStoryStep)
            ?? (chapterOneStoryStep == .completed ? .buildEnergyStation : .locked)
        chapterThreeStoryStep = try container.decodeIfPresent(ChapterThreeStoryStep.self, forKey: .chapterThreeStoryStep)
            ?? (chapterTwoStoryStep == .completed ? .buildMarketRoad : .locked)
        chapterFourStoryStep = try container.decodeIfPresent(ChapterFourStoryStep.self, forKey: .chapterFourStoryStep)
            ?? (chapterThreeStoryStep == .completed ? .buildBubbleBridge : .locked)
        chapterFiveStoryStep = try container.decodeIfPresent(ChapterFiveStoryStep.self, forKey: .chapterFiveStoryStep)
            ?? (chapterFourStoryStep == .completed ? .inspectRainbowForest : .locked)
        chapterSixStoryStep = try container.decodeIfPresent(ChapterSixStoryStep.self, forKey: .chapterSixStoryStep)
            ?? (chapterFiveStoryStep == .completed ? .buildStarlightPort : .locked)
        message = try container.decodeIfPresent(String.self, forKey: .message) ?? "欢迎回到呼噜星球。"
    }
}

enum HuluPlanetSaveStore {
    enum SaveError: Error {
        case unsupportedSchema(Int)
    }

    private static let legacyFileName = "hulu-planet-save-v1.json"
    private static let activeSlotKey = "HuluPlanetPod.activeSaveSlot"

    static var saveURL: URL {
        saveURL(for: activeSlot)
    }

    static var legacySaveURL: URL {
        let baseURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return baseURL
            .appendingPathComponent("HuluPlanetPod", isDirectory: true)
            .appendingPathComponent(legacyFileName)
    }

    static var backupSaveURL: URL {
        backupURL(for: saveURL)
    }

    static var activeSlot: SaveSlot {
        get {
            guard let rawValue = UserDefaults.standard.string(forKey: activeSlotKey),
                  let slot = SaveSlot(rawValue: rawValue) else {
                return .slotOne
            }
            return slot
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: activeSlotKey)
        }
    }

    static func saveURL(for slot: SaveSlot) -> URL {
        let baseURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return baseURL
            .appendingPathComponent("HuluPlanetPod", isDirectory: true)
            .appendingPathComponent("hulu-planet-save-v1-\(slot.fileSuffix).json")
    }

    static func backupSaveURL(for slot: SaveSlot) -> URL {
        backupURL(for: saveURL(for: slot))
    }

    static func load() throws -> HuluPlanetSaveGame? {
        try load(slot: activeSlot)
    }

    static func load(slot: SaveSlot) throws -> HuluPlanetSaveGame? {
        let url = saveURL(for: slot)
        let backupURL = backupSaveURL(for: slot)

        if FileManager.default.fileExists(atPath: url.path)
            || FileManager.default.fileExists(atPath: backupURL.path) {
            return try load(from: url, backupURL: backupURL)
        }

        guard slot == .slotOne else { return nil }
        return try load(from: legacySaveURL, backupURL: Self.backupURL(for: legacySaveURL))
    }

    static func load(from url: URL, backupURL: URL? = nil) throws -> HuluPlanetSaveGame? {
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

    static func save(_ saveGame: HuluPlanetSaveGame) throws {
        try save(saveGame, slot: activeSlot)
    }

    static func save(_ saveGame: HuluPlanetSaveGame, slot: SaveSlot) throws {
        try save(saveGame, to: saveURL(for: slot), backupURL: backupSaveURL(for: slot))
    }

    static func save(_ saveGame: HuluPlanetSaveGame, to url: URL, backupURL: URL? = nil) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        if let backupURL, FileManager.default.fileExists(atPath: url.path) {
            try? FileManager.default.removeItem(at: backupURL)
            try FileManager.default.copyItem(at: url, to: backupURL)
        }
        let data = try encoder.encode(saveGame)
        try data.write(to: url, options: [.atomic])
    }

    static func deleteSave() throws {
        try deleteSave(slot: activeSlot)
    }

    static func deleteSave(slot: SaveSlot) throws {
        var urls = [saveURL(for: slot), backupSaveURL(for: slot)]
        if slot == .slotOne {
            urls.append(contentsOf: [legacySaveURL, backupURL(for: legacySaveURL)])
        }
        for url in urls where FileManager.default.fileExists(atPath: url.path) {
            try FileManager.default.removeItem(at: url)
        }
    }

    static func summaries() -> [SaveSlotSummary] {
        SaveSlot.allCases.map { summary(for: $0) }
    }

    static func summary(for slot: SaveSlot) -> SaveSlotSummary {
        guard let save = try? load(slot: slot) else {
            return SaveSlotSummary(slot: slot, savedAt: nil, buildingCount: 0, completedQuestCount: 0)
        }
        return SaveSlotSummary(
            slot: slot,
            savedAt: save.savedAt,
            buildingCount: save.tiles.filter { $0.building != nil }.count,
            completedQuestCount: save.quests.filter(\.isCompleted).count
        )
    }

    static func backupURL(for url: URL) -> URL {
        url.appendingPathExtension("backup")
    }

    private static func decodeSave(at url: URL) throws -> HuluPlanetSaveGame {
        let data = try Data(contentsOf: url)
        let save = try decoder.decode(HuluPlanetSaveGame.self, from: data)
        guard save.schemaVersion <= HuluPlanetSaveGame.currentSchemaVersion else {
            throw SaveError.unsupportedSchema(save.schemaVersion)
        }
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
