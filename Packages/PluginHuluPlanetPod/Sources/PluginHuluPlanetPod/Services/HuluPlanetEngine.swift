import Foundation

enum HuluPlanetEngine {
    static let mapSize = 10
    static let dailyTaskVariantDefaultsKey = "HuluPlanet.dailyTaskVariantID"
    static let defaultDailyTaskVariantID = "default"
    private static let dailyTaskPackResourceName = "daily-task-pack"
    private static let weeklyTaskPackResourceName = "weekly-task-pack"
    static let rainbowForestEntrance = PlanetCoordinate(row: 5, column: 7)
    static let starlightPortCoordinate = PlanetCoordinate(row: 8, column: 8)
    static let rainbowForestCoordinates: Set<PlanetCoordinate> = [
        PlanetCoordinate(row: 4, column: 7),
        PlanetCoordinate(row: 4, column: 8),
        PlanetCoordinate(row: 5, column: 7),
        PlanetCoordinate(row: 5, column: 8),
        PlanetCoordinate(row: 6, column: 7),
        PlanetCoordinate(row: 6, column: 8)
    ]
    static let starlightCoastCoordinates: Set<PlanetCoordinate> = [
        PlanetCoordinate(row: 7, column: 7),
        PlanetCoordinate(row: 7, column: 8),
        PlanetCoordinate(row: 8, column: 7),
        PlanetCoordinate(row: 8, column: 8),
        PlanetCoordinate(row: 9, column: 7),
        PlanetCoordinate(row: 9, column: 8)
    ]

    static func makeInitialTiles() -> [PlanetTile] {
        (0..<mapSize).flatMap { row in
            (0..<mapSize).map { column in
                let coordinate = PlanetCoordinate(row: row, column: column)
                return PlanetTile(
                    coordinate: coordinate,
                    terrain: terrain(for: coordinate),
                    building: starterBuilding(at: coordinate),
                    isUnlocked: row < 7 && column < 7
                )
            }
        }
    }

    static func makeInitialQuests() -> [Quest] {
        [
            Quest(
                id: "first-road",
                title: "铺 5 格星路，让飞船和营地连起来",
                requirement: .build(.road, count: 5),
                reward: ResourceWallet(coins: 12, hearts: 1)
            ),
            Quest(
                id: "first-home",
                title: "建 2 间小房子，邀请呼噜居民入住",
                requirement: .build(.house, count: 2),
                reward: ResourceWallet(coins: 16, hearts: 2)
            ),
            Quest(
                id: "bakery-connected",
                title: "建一间面包店，并用星路连接广场",
                requirement: .connect(.bakery),
                reward: ResourceWallet(coins: 24, energy: 2, hearts: 2)
            ),
            Quest(
                id: "happy-city",
                title: "收集 8 颗爱心，让呼噜星球热闹起来",
                requirement: .collectHearts(8),
                reward: ResourceWallet(coins: 30, energy: 2)
            )
        ]
    }

    static func dailyTaskDateKey(for date: Date, calendar: Calendar = .current) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return String(
            format: "%04d-%02d-%02d",
            components.year ?? 0,
            components.month ?? 0,
            components.day ?? 0
        )
    }

    static func weeklyTaskWeekKey(for date: Date, calendar: Calendar = .current) -> String {
        let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        return String(
            format: "%04d-W%02d",
            components.yearForWeekOfYear ?? 0,
            components.weekOfYear ?? 0
        )
    }

    static func selectedDailyTaskVariantID(defaults: UserDefaults = .standard) -> String {
        guard let value = defaults.string(forKey: dailyTaskVariantDefaultsKey)?
            .trimmingCharacters(in: .whitespacesAndNewlines),
              !value.isEmpty else {
            return defaultDailyTaskVariantID
        }
        return value
    }

    static func setDailyTaskVariantID(_ variantID: String?, defaults: UserDefaults = .standard) {
        guard let variantID = variantID?.trimmingCharacters(in: .whitespacesAndNewlines),
              !variantID.isEmpty else {
            defaults.removeObject(forKey: dailyTaskVariantDefaultsKey)
            return
        }
        defaults.set(variantID, forKey: dailyTaskVariantDefaultsKey)
    }

    static func makeDailyTasks(for date: Date, calendar: Calendar = .current, variantID: String? = nil) -> [DailyTask] {
        let dateKey = dailyTaskDateKey(for: date, calendar: calendar)
        let day = calendar.component(.day, from: date)
        let selectedVariantID = variantID ?? selectedDailyTaskVariantID()
        if let tasks = bundledDailyTasks(for: dateKey, day: day, variantID: selectedVariantID) {
            return tasks
        }
        return fallbackDailyTasks(for: dateKey, day: day)
    }

    static func makeDailyTasks(
        fromTaskPackData data: Data,
        for date: Date,
        calendar: Calendar = .current,
        variantID: String = defaultDailyTaskVariantID
    ) throws -> [DailyTask] {
        let dateKey = dailyTaskDateKey(for: date, calendar: calendar)
        let day = calendar.component(.day, from: date)
        return try dailyTasks(fromTaskPackData: data, dateKey: dateKey, day: day, variantID: variantID)
    }

    static func validateDailyTaskPack(_ data: Data) throws -> [DailyTaskPackValidationIssue] {
        let pack = try JSONDecoder().decode(DailyTaskPack.self, from: data)
        var issues: [DailyTaskPackValidationIssue] = []

        if pack.version <= 0 {
            issues.append(DailyTaskPackValidationIssue(path: "version", message: "版本号必须大于 0。"))
        }

        if pack.variants.isEmpty {
            issues.append(DailyTaskPackValidationIssue(path: "variants", message: "至少需要一个任务 variant。"))
        }

        for variant in pack.variants {
            if variant.sets.isEmpty {
                issues.append(DailyTaskPackValidationIssue(path: "variants.\(variant.id).sets", message: "variant 至少需要一个任务组。"))
            }

            let sortedSets = variant.sets.sorted { $0.offset < $1.offset }
            var previousAverageDifficulty = 0
            for taskSet in sortedSets {
                if taskSet.tasks.isEmpty {
                    issues.append(DailyTaskPackValidationIssue(path: "variants.\(variant.id).sets.\(taskSet.offset)", message: "任务组不能为空。"))
                }

                let totalDifficulty = taskSet.tasks.reduce(0) { $0 + $1.difficulty }
                let averageDifficulty = taskSet.tasks.isEmpty ? 0 : Int(ceil(Double(totalDifficulty) / Double(taskSet.tasks.count)))
                if averageDifficulty < previousAverageDifficulty {
                    issues.append(DailyTaskPackValidationIssue(
                        path: "variants.\(variant.id).sets.\(taskSet.offset).difficulty",
                        message: "任务难度曲线不能低于前一个任务组。"
                    ))
                }
                let requiredMinimumDifficulty = previousAverageDifficulty
                previousAverageDifficulty = max(previousAverageDifficulty, averageDifficulty)

                for item in taskSet.tasks {
                    if item.difficulty < requiredMinimumDifficulty {
                        issues.append(DailyTaskPackValidationIssue(
                            path: "variants.\(variant.id).sets.\(taskSet.offset).difficulty",
                            message: "单个任务难度不能低于当前任务组前的曲线水平。"
                        ))
                    }

                    let rewardValue = item.reward.balanceValue
                    let rewardRange = DailyTaskRewardRange(difficulty: item.difficulty)
                    if !rewardRange.contains(rewardValue) {
                        issues.append(DailyTaskPackValidationIssue(
                            path: "variants.\(variant.id).sets.\(taskSet.offset).tasks.\(item.suffix).reward",
                            message: "奖励价值 \(rewardValue) 不在难度 \(item.difficulty) 的平衡区间 \(rewardRange.minimum)-\(rewardRange.maximum)。"
                        ))
                    }
                }
            }
        }

        return issues
    }

    static func makeWeeklyTasks(for date: Date, calendar: Calendar = .current, variantID: String? = nil) -> [WeeklyTask] {
        let weekKey = weeklyTaskWeekKey(for: date, calendar: calendar)
        let week = calendar.component(.weekOfYear, from: date)
        let selectedVariantID = variantID ?? selectedDailyTaskVariantID()
        if let tasks = bundledWeeklyTasks(for: weekKey, week: week, variantID: selectedVariantID) {
            return tasks
        }
        return fallbackWeeklyTasks(for: weekKey, week: week)
    }

    static func makeWeeklyTasks(
        fromTaskPackData data: Data,
        for date: Date,
        calendar: Calendar = .current,
        variantID: String = defaultDailyTaskVariantID
    ) throws -> [WeeklyTask] {
        let weekKey = weeklyTaskWeekKey(for: date, calendar: calendar)
        let week = calendar.component(.weekOfYear, from: date)
        return try weeklyTasks(fromTaskPackData: data, weekKey: weekKey, week: week, variantID: variantID)
    }

    static func makeParentCoopTasks() -> [ParentCoopTask] {
        [
            ParentCoopTask(
                id: "family-garden-plan",
                title: "亲子规划：一起建 2 座花园",
                prompt: "和家长一起看看花园是否靠近居民区，再由家长确认协作完成。",
                requirement: .build(.garden, count: 2),
                reward: ResourceWallet(coins: 18, energy: 1, hearts: 3)
            ),
            ParentCoopTask(
                id: "family-shop-route",
                title: "亲子路线：让面包店连上广场",
                prompt: "和家长一起检查星路是否能从广场走到面包店，再由家长确认协作完成。",
                requirement: .connect(.bakery),
                reward: ResourceWallet(coins: 22, energy: 2, hearts: 2)
            )
        ]
    }

    private static func bundledDailyTasks(for dateKey: String, day: Int, variantID: String) -> [DailyTask]? {
        guard let url = Bundle.main.url(forResource: dailyTaskPackResourceName, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let tasks = try? dailyTasks(fromTaskPackData: data, dateKey: dateKey, day: day, variantID: variantID) else {
            return nil
        }
        return tasks
    }

    private static func bundledWeeklyTasks(for weekKey: String, week: Int, variantID: String) -> [WeeklyTask]? {
        guard let url = Bundle.main.url(forResource: weeklyTaskPackResourceName, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let tasks = try? weeklyTasks(fromTaskPackData: data, weekKey: weekKey, week: week, variantID: variantID) else {
            return nil
        }
        return tasks
    }

    private static func dailyTasks(fromTaskPackData data: Data, dateKey: String, day: Int, variantID: String) throws -> [DailyTask] {
        let pack = try JSONDecoder().decode(DailyTaskPack.self, from: data)
        guard let variant = pack.variants.first(where: { $0.id == variantID })
                ?? pack.variants.first(where: { $0.id == defaultDailyTaskVariantID })
                ?? pack.variants.first,
              !variant.sets.isEmpty else {
            return []
        }

        let normalizedOffset = day % variant.sets.count
        let taskSet = variant.sets.first { $0.offset == normalizedOffset }
            ?? variant.sets[normalizedOffset]
        return taskSet.tasks.map { item in
            DailyTask(
                id: "\(dateKey)-\(item.suffix)",
                title: item.title,
                requirement: item.requirement.questRequirement,
                reward: item.reward.resourceWallet
            )
        }
    }

    private static func weeklyTasks(fromTaskPackData data: Data, weekKey: String, week: Int, variantID: String) throws -> [WeeklyTask] {
        let pack = try JSONDecoder().decode(WeeklyTaskPack.self, from: data)
        guard let variant = pack.variants.first(where: { $0.id == variantID })
                ?? pack.variants.first(where: { $0.id == defaultDailyTaskVariantID })
                ?? pack.variants.first,
              !variant.sets.isEmpty else {
            return []
        }

        let normalizedOffset = week % variant.sets.count
        let taskSet = variant.sets.first { $0.offset == normalizedOffset }
            ?? variant.sets[normalizedOffset]
        return taskSet.tasks.map { item in
            WeeklyTask(
                id: "\(weekKey)-\(item.suffix)",
                themeTitle: taskSet.themeTitle,
                title: item.title,
                requirement: item.requirement.questRequirement,
                reward: item.reward.resourceWallet
            )
        }
    }

    private static func fallbackDailyTasks(for dateKey: String, day: Int) -> [DailyTask] {
        let taskSets: [[DailyTask]] = [
            [
                DailyTask(
                    id: "\(dateKey)-road",
                    title: "今日铺路：新增 3 格星路",
                    requirement: .build(.road, count: 3),
                    reward: ResourceWallet(coins: 8, hearts: 1)
                ),
                DailyTask(
                    id: "\(dateKey)-garden",
                    title: "今日绿化：建 1 座花园",
                    requirement: .build(.garden, count: 1),
                    reward: ResourceWallet(coins: 10, hearts: 2)
                ),
                DailyTask(
                    id: "\(dateKey)-hearts",
                    title: "今日微笑：收集 6 颗爱心",
                    requirement: .collectHearts(6),
                    reward: ResourceWallet(coins: 12, energy: 1)
                )
            ],
            [
                DailyTask(
                    id: "\(dateKey)-homes",
                    title: "今日安家：建 2 间小房子",
                    requirement: .build(.house, count: 2),
                    reward: ResourceWallet(coins: 12, hearts: 2)
                ),
                DailyTask(
                    id: "\(dateKey)-shop",
                    title: "今日商店：建 1 间面包店",
                    requirement: .build(.bakery, count: 1),
                    reward: ResourceWallet(coins: 14, energy: 1, hearts: 1)
                ),
                DailyTask(
                    id: "\(dateKey)-connection",
                    title: "今日连通：让面包店连上广场",
                    requirement: .connect(.bakery),
                    reward: ResourceWallet(coins: 18, energy: 1)
                )
            ],
            [
                DailyTask(
                    id: "\(dateKey)-energy",
                    title: "今日点亮：建 1 座能量站",
                    requirement: .build(.energyStation, count: 1),
                    reward: ResourceWallet(coins: 10, energy: 2)
                ),
                DailyTask(
                    id: "\(dateKey)-bridge",
                    title: "今日探索：建 1 座泡泡桥",
                    requirement: .build(.bridge, count: 1),
                    reward: ResourceWallet(coins: 16, hearts: 2)
                ),
                DailyTask(
                    id: "\(dateKey)-happy",
                    title: "今日快乐：收集 10 颗爱心",
                    requirement: .collectHearts(10),
                    reward: ResourceWallet(coins: 20, energy: 1)
                )
            ]
        ]
        return taskSets[day % taskSets.count]
    }

    private static func fallbackWeeklyTasks(for weekKey: String, week: Int) -> [WeeklyTask] {
        let taskSets: [[WeeklyTask]] = [
            [
                WeeklyTask(
                    id: "\(weekKey)-green-city",
                    themeTitle: "绿色星球周",
                    title: "本周建 3 座花园，让城市更清新",
                    requirement: .build(.garden, count: 3),
                    reward: ResourceWallet(coins: 28, energy: 2, hearts: 4)
                ),
                WeeklyTask(
                    id: "\(weekKey)-happy-city",
                    themeTitle: "绿色星球周",
                    title: "本周收集 18 颗爱心",
                    requirement: .collectHearts(18),
                    reward: ResourceWallet(coins: 34, energy: 2, hearts: 2)
                )
            ],
            [
                WeeklyTask(
                    id: "\(weekKey)-market-road",
                    themeTitle: "热闹商店周",
                    title: "本周让面包店连上广场",
                    requirement: .connect(.bakery),
                    reward: ResourceWallet(coins: 36, energy: 2, hearts: 3)
                ),
                WeeklyTask(
                    id: "\(weekKey)-family-homes",
                    themeTitle: "热闹商店周",
                    title: "本周建 4 间小房子",
                    requirement: .build(.house, count: 4),
                    reward: ResourceWallet(coins: 30, energy: 2, hearts: 4)
                )
            ]
        ]
        return taskSets[week % taskSets.count]
    }

    static func makeInitialResidents() -> [Resident] {
        [
            Resident(name: "噜噜", favoritePlace: .garden, happiness: 60),
            Resident(name: "咕咕", favoritePlace: .bakery, happiness: 54),
            Resident(name: "泡泡", favoritePlace: .plaza, happiness: 58)
        ]
    }

    static func count(_ kind: BuildingKind, in tiles: [PlanetTile]) -> Int {
        tiles.filter { $0.building == kind }.count
    }

    static func summary(for tiles: [PlanetTile]) -> CitySummary {
        CitySummary(
            roads: count(.road, in: tiles) + count(.bridge, in: tiles),
            houses: count(.house, in: tiles),
            shops: count(.bakery, in: tiles),
            gardens: count(.garden, in: tiles),
            connectedBuildings: connectedBuildingCoordinates(in: tiles).count
        )
    }

    static func connectedBuildingCoordinates(in tiles: [PlanetTile]) -> Set<PlanetCoordinate> {
        let tileByCoordinate = Dictionary(uniqueKeysWithValues: tiles.map { ($0.coordinate, $0) })
        let plazaCoordinates = tiles
            .filter { $0.building == .plaza }
            .map(\.coordinate)
        var visited = Set<PlanetCoordinate>()
        var frontier = plazaCoordinates

        while let coordinate = frontier.popLast() {
            guard !visited.contains(coordinate) else { continue }
            visited.insert(coordinate)

            for neighbor in neighbors(of: coordinate) {
                guard let tile = tileByCoordinate[neighbor], tile.isUnlocked else { continue }
                guard tile.building == .road || tile.building == .bridge || tile.building == .plaza else { continue }
                frontier.append(neighbor)
            }
        }

        var connected = Set<PlanetCoordinate>()
        for tile in tiles where tile.building != nil && tile.building != .road && tile.building != .plaza {
            if neighbors(of: tile.coordinate).contains(where: { visited.contains($0) }) {
                connected.insert(tile.coordinate)
            }
        }
        return connected
    }

    static func isQuestComplete(_ quest: Quest, tiles: [PlanetTile], wallet: ResourceWallet) -> Bool {
        isRequirementComplete(quest.requirement, tiles: tiles, wallet: wallet)
    }

    static func isDailyTaskComplete(_ task: DailyTask, tiles: [PlanetTile], wallet: ResourceWallet) -> Bool {
        isRequirementComplete(task.requirement, tiles: tiles, wallet: wallet)
    }

    static func isWeeklyTaskComplete(_ task: WeeklyTask, tiles: [PlanetTile], wallet: ResourceWallet) -> Bool {
        isRequirementComplete(task.requirement, tiles: tiles, wallet: wallet)
    }

    static func isParentCoopTaskReady(_ task: ParentCoopTask, tiles: [PlanetTile], wallet: ResourceWallet) -> Bool {
        isRequirementComplete(task.requirement, tiles: tiles, wallet: wallet)
    }

    static func isRequirementComplete(_ requirement: QuestRequirement, tiles: [PlanetTile], wallet: ResourceWallet) -> Bool {
        switch requirement {
        case let .build(kind, requiredCount):
            return count(kind, in: tiles) >= requiredCount
        case let .connect(kind):
            let connected = connectedBuildingCoordinates(in: tiles)
            return tiles.contains { $0.building == kind && connected.contains($0.coordinate) }
        case let .collectHearts(count):
            return wallet.hearts >= count
        }
    }

    static func neighbors(of coordinate: PlanetCoordinate) -> [PlanetCoordinate] {
        [
            PlanetCoordinate(row: coordinate.row - 1, column: coordinate.column),
            PlanetCoordinate(row: coordinate.row + 1, column: coordinate.column),
            PlanetCoordinate(row: coordinate.row, column: coordinate.column - 1),
            PlanetCoordinate(row: coordinate.row, column: coordinate.column + 1)
        ].filter { $0.row >= 0 && $0.column >= 0 && $0.row < mapSize && $0.column < mapSize }
    }

    private static func terrain(for coordinate: PlanetCoordinate) -> TerrainKind {
        if rainbowForestCoordinates.contains(coordinate) { return .forest }
        if starlightCoastCoordinates.contains(coordinate) { return .sand }
        if coordinate.row >= 7 || coordinate.column >= 7 { return .dust }
        if coordinate.row == 2 && coordinate.column >= 6 { return .lake }
        if coordinate.row >= 5 && coordinate.column <= 2 { return .crystal }
        return .meadow
    }

    private static func starterBuilding(at coordinate: PlanetCoordinate) -> BuildingKind? {
        coordinate == PlanetCoordinate(row: 3, column: 3) ? .plaza : nil
    }
}

private struct DailyTaskPack: Decodable {
    let version: Int
    let variants: [DailyTaskPackVariant]
}

private struct WeeklyTaskPack: Decodable {
    let version: Int
    let variants: [WeeklyTaskPackVariant]
}

private struct DailyTaskPackVariant: Decodable {
    let id: String
    let sets: [DailyTaskPackSet]
}

private struct WeeklyTaskPackVariant: Decodable {
    let id: String
    let sets: [WeeklyTaskPackSet]
}

private struct DailyTaskPackSet: Decodable {
    let offset: Int
    let stage: String?
    let tasks: [DailyTaskPackItem]
}

private struct WeeklyTaskPackSet: Decodable {
    let offset: Int
    let themeTitle: String
    let tasks: [WeeklyTaskPackItem]
}

private struct DailyTaskPackItem: Decodable {
    let suffix: String
    let title: String
    let difficulty: Int
    let requirement: DailyTaskPackRequirement
    let reward: DailyTaskPackReward
}

private struct WeeklyTaskPackItem: Decodable {
    let suffix: String
    let title: String
    let requirement: DailyTaskPackRequirement
    let reward: DailyTaskPackReward
}

private struct DailyTaskPackRequirement: Decodable {
    let type: String
    let building: BuildingKind?
    let count: Int?

    var questRequirement: QuestRequirement {
        switch type {
        case "build":
            guard let building else { return .collectHearts(Int.max) }
            return .build(building, count: count ?? 1)
        case "connect":
            guard let building else { return .collectHearts(Int.max) }
            return .connect(building)
        case "collectHearts":
            return .collectHearts(count ?? 1)
        default:
            return .collectHearts(Int.max)
        }
    }
}

private struct DailyTaskPackReward: Decodable {
    let coins: Int
    let energy: Int
    let hearts: Int
    let materials: Int

    enum CodingKeys: String, CodingKey {
        case coins
        case energy
        case hearts
        case materials
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        coins = try container.decodeIfPresent(Int.self, forKey: .coins) ?? 0
        energy = try container.decodeIfPresent(Int.self, forKey: .energy) ?? 0
        hearts = try container.decodeIfPresent(Int.self, forKey: .hearts) ?? 0
        materials = try container.decodeIfPresent(Int.self, forKey: .materials) ?? 0
    }

    var balanceValue: Int {
        coins + energy * 6 + hearts * 4 + materials * 3
    }

    var resourceWallet: ResourceWallet {
        ResourceWallet(coins: coins, energy: energy, hearts: hearts, materials: materials)
    }
}

struct DailyTaskPackValidationIssue: Equatable {
    let path: String
    let message: String
}

private struct DailyTaskRewardRange {
    let difficulty: Int

    var minimum: Int {
        switch difficulty {
        case 1: 8
        case 2: 14
        case 3: 20
        case 4: 28
        default: 36
        }
    }

    var maximum: Int {
        switch difficulty {
        case 1: 18
        case 2: 28
        case 3: 38
        case 4: 48
        default: 60
        }
    }

    func contains(_ value: Int) -> Bool {
        value >= minimum && value <= maximum
    }
}
