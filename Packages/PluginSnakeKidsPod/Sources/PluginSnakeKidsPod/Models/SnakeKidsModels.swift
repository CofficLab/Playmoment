import Foundation

enum SnakeGameStatus: String, Codable {
    case ready
    case playing
    case paused
    case gameOver
}

enum SnakeGameMode: String, Codable, CaseIterable, Identifiable {
    case classic
    case starlightRoute

    var id: String { rawValue }

    var title: String {
        switch self {
        case .classic: "练习"
        case .starlightRoute: "星光路线"
        }
    }
}

enum SnakeDifficulty: String, Codable, CaseIterable, Identifiable {
    case cozy
    case steady
    case brave

    var id: String { rawValue }

    var title: String {
        switch self {
        case .cozy: "轻松"
        case .steady: "标准"
        case .brave: "勇敢"
        }
    }

    var tickInterval: TimeInterval {
        switch self {
        case .cozy: 0.42
        case .steady: 0.30
        case .brave: 0.22
        }
    }

    var wrapsAroundWalls: Bool {
        self == .cozy
    }
}

enum SnakeDirection: String, Codable, CaseIterable {
    case up
    case down
    case left
    case right

    var opposite: SnakeDirection {
        switch self {
        case .up: .down
        case .down: .up
        case .left: .right
        case .right: .left
        }
    }
}

enum SnackKind: String, Codable, CaseIterable {
    case apple
    case berry
    case banana
    case star

    var icon: String {
        switch self {
        case .apple: "apple.logo"
        case .berry: "heart.fill"
        case .banana: "moon.fill"
        case .star: "star.fill"
        }
    }

    var title: String {
        switch self {
        case .apple: "苹果"
        case .berry: "莓果"
        case .banana: "香蕉"
        case .star: "星星点心"
        }
    }

    var points: Int {
        switch self {
        case .apple: 10
        case .berry: 12
        case .banana: 14
        case .star: 20
        }
    }
}

struct GridPoint: Hashable, Codable {
    var row: Int
    var col: Int
}

struct Snack: Hashable, Codable {
    let point: GridPoint
    let kind: SnackKind
}

enum SnakeObstacleKind: String, Codable, CaseIterable {
    case pebble
    case stump
    case puddle

    var title: String {
        switch self {
        case .pebble: "小石头"
        case .stump: "树桩"
        case .puddle: "水洼"
        }
    }

    var icon: String {
        switch self {
        case .pebble: "circle.hexagongrid.fill"
        case .stump: "tree.fill"
        case .puddle: "drop.fill"
        }
    }
}

struct SnakeObstacle: Identifiable, Hashable, Codable {
    var id: String { "\(kind.rawValue)-\(point.row)-\(point.col)" }
    let point: GridPoint
    let kind: SnakeObstacleKind
}

enum SnakeContentPackKind: String, Hashable, Codable {
    case core
    case seasonal
}

struct SnakeContentPack: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let kind: SnakeContentPackKind
    let huluPlanetVersionTag: String
    let releaseNote: String
}

struct SnakeSticker: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let subtitle: String
    let systemImage: String
}

struct SnakeStickerSet: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let area: String
    let stickerIDs: [String]
    let rewardTitle: String
    let rewardSystemImage: String
}

struct SnakeOrchardArea: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let subtitle: String
    let routeSkill: String
    let systemImage: String
}

struct SnakeRouteLevel: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let area: String
    let lesson: String
    let route: [GridPoint]
    let obstacles: [SnakeObstacle]
    let sticker: SnakeSticker
    let targetMinSeconds: Int
    let targetMaxSeconds: Int
    let isReplayable: Bool
    let contentPackID: String
    let huluPlanetVersionTag: String

    init(
        id: String,
        title: String,
        area: String,
        lesson: String,
        route: [GridPoint],
        obstacles: [SnakeObstacle],
        sticker: SnakeSticker,
        targetMinSeconds: Int = 30,
        targetMaxSeconds: Int = 120,
        isReplayable: Bool = true,
        contentPackID: String = SnakeKidsEngine.coreContentPackID,
        huluPlanetVersionTag: String = SnakeKidsEngine.huluPlanetIntegrationVersion
    ) {
        self.id = id
        self.title = title
        self.area = area
        self.lesson = lesson
        self.route = route
        self.obstacles = obstacles
        self.sticker = sticker
        self.targetMinSeconds = targetMinSeconds
        self.targetMaxSeconds = targetMaxSeconds
        self.isReplayable = isReplayable
        self.contentPackID = contentPackID
        self.huluPlanetVersionTag = huluPlanetVersionTag
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        area = try container.decode(String.self, forKey: .area)
        lesson = try container.decode(String.self, forKey: .lesson)
        route = try container.decode([GridPoint].self, forKey: .route)
        obstacles = try container.decode([SnakeObstacle].self, forKey: .obstacles)
        sticker = try container.decode(SnakeSticker.self, forKey: .sticker)
        targetMinSeconds = try container.decodeIfPresent(Int.self, forKey: .targetMinSeconds) ?? 30
        targetMaxSeconds = try container.decodeIfPresent(Int.self, forKey: .targetMaxSeconds) ?? 120
        isReplayable = try container.decodeIfPresent(Bool.self, forKey: .isReplayable) ?? true
        contentPackID = try container.decodeIfPresent(String.self, forKey: .contentPackID) ?? SnakeKidsEngine.coreContentPackID
        huluPlanetVersionTag = try container.decodeIfPresent(String.self, forKey: .huluPlanetVersionTag) ?? SnakeKidsEngine.huluPlanetIntegrationVersion
    }

    var hasChildFriendlyTargetDuration: Bool {
        targetMinSeconds >= 30 && targetMaxSeconds <= 120 && targetMinSeconds <= targetMaxSeconds
    }
}

struct SnakeRoundRecord: Identifiable, Hashable, Codable {
    let id: UUID
    let score: Int
    let length: Int
    let snacks: Int
    let difficulty: SnakeDifficulty
    let duration: TimeInterval
    let date: Date
}

struct SnakeStats: Hashable, Codable {
    var gamesPlayed = 0
    var bestScore = 0
    var bestLength = 0
    var totalSnacks = 0
    var records: [SnakeRoundRecord] = []

    mutating func append(_ record: SnakeRoundRecord) {
        gamesPlayed += 1
        bestScore = max(bestScore, record.score)
        bestLength = max(bestLength, record.length)
        totalSnacks += record.snacks
        records.insert(record, at: 0)
        records = Array(records.prefix(80))
    }

    mutating func reset() {
        self = SnakeStats()
    }
}

struct SnakeProgress: Hashable, Codable {
    var schemaVersion = 1
    var completedLevelIDs: Set<String> = []
    var collectedStickerIDs: Set<String> = []
    var unlockedAreaIDs: Set<String> = []
    var unlockedRewardIDs: Set<String> = []
    var starlightShards = 0

    init() {}

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        schemaVersion = try container.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? 1
        completedLevelIDs = try container.decodeIfPresent(Set<String>.self, forKey: .completedLevelIDs) ?? []
        collectedStickerIDs = try container.decodeIfPresent(Set<String>.self, forKey: .collectedStickerIDs) ?? []
        unlockedAreaIDs = try container.decodeIfPresent(Set<String>.self, forKey: .unlockedAreaIDs) ?? []
        unlockedRewardIDs = try container.decodeIfPresent(Set<String>.self, forKey: .unlockedRewardIDs) ?? []
        starlightShards = try container.decodeIfPresent(Int.self, forKey: .starlightShards) ?? 0
    }

    mutating func complete(level: SnakeRouteLevel) {
        completedLevelIDs.insert(level.id)
        collectedStickerIDs.insert(level.sticker.id)
    }

    mutating func unlockArea(_ areaID: String) {
        unlockedAreaIDs.insert(areaID)
    }

    mutating func unlockReward(_ rewardID: String) {
        unlockedRewardIDs.insert(rewardID)
    }

    mutating func addStarlightShard() {
        starlightShards += 1
    }

    mutating func reset() {
        self = SnakeProgress()
    }
}

struct SnakeSettings: Hashable, Codable {
    var schemaVersion = 1
    var soundEnabled = true
    var followsSystemMute = true
    var reduceMotion = false
    var lowReadingMode = false

    init() {}

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        schemaVersion = try container.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? 1
        soundEnabled = try container.decodeIfPresent(Bool.self, forKey: .soundEnabled) ?? true
        followsSystemMute = try container.decodeIfPresent(Bool.self, forKey: .followsSystemMute) ?? true
        reduceMotion = try container.decodeIfPresent(Bool.self, forKey: .reduceMotion) ?? false
        lowReadingMode = try container.decodeIfPresent(Bool.self, forKey: .lowReadingMode) ?? false
    }

    mutating func reset() {
        self = SnakeSettings()
    }
}

struct SnakeSessionSnapshot: Hashable, Codable {
    var schemaVersion = 1
    var gameMode: SnakeGameMode = .classic
    var levelID: String?
    var snake: [GridPoint] = []
    var snack: Snack?
    var direction: SnakeDirection = .right
    var pendingDirection: SnakeDirection = .right
    var score = 0
    var snacksEaten = 0
    var elapsed: TimeInterval = 0
    var savedAt = Date()

    init() {}

    init(
        gameMode: SnakeGameMode,
        levelID: String?,
        snake: [GridPoint],
        snack: Snack?,
        direction: SnakeDirection,
        pendingDirection: SnakeDirection,
        score: Int,
        snacksEaten: Int,
        elapsed: TimeInterval
    ) {
        self.gameMode = gameMode
        self.levelID = levelID
        self.snake = snake
        self.snack = snack
        self.direction = direction
        self.pendingDirection = pendingDirection
        self.score = score
        self.snacksEaten = snacksEaten
        self.elapsed = elapsed
        savedAt = Date()
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        schemaVersion = try container.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? 1
        gameMode = try container.decodeIfPresent(SnakeGameMode.self, forKey: .gameMode) ?? .classic
        levelID = try container.decodeIfPresent(String.self, forKey: .levelID)
        snake = try container.decodeIfPresent([GridPoint].self, forKey: .snake) ?? []
        snack = try container.decodeIfPresent(Snack.self, forKey: .snack)
        direction = try container.decodeIfPresent(SnakeDirection.self, forKey: .direction) ?? .right
        pendingDirection = try container.decodeIfPresent(SnakeDirection.self, forKey: .pendingDirection) ?? direction
        score = try container.decodeIfPresent(Int.self, forKey: .score) ?? 0
        snacksEaten = try container.decodeIfPresent(Int.self, forKey: .snacksEaten) ?? 0
        elapsed = try container.decodeIfPresent(TimeInterval.self, forKey: .elapsed) ?? 0
        savedAt = try container.decodeIfPresent(Date.self, forKey: .savedAt) ?? Date()
    }

    var isClassicPracticeRestorable: Bool {
        gameMode == .classic && !snake.isEmpty && snack != nil
    }
}
