import Foundation

struct PlanetCoordinate: Hashable, Identifiable, Codable {
    let row: Int
    let column: Int

    var id: String { "\(row)-\(column)" }
}

enum TerrainKind: String, CaseIterable, Identifiable, Codable {
    case meadow
    case crystal
    case lake
    case forest
    case sand
    case dust
    case mountain
    case ruins

    var id: String { rawValue }

    var title: String {
        switch self {
        case .meadow: "草地区"
        case .crystal: "水晶地"
        case .lake: "泡泡湖"
        case .forest: "彩虹森林"
        case .sand: "星砂海岸"
        case .dust: "星尘地"
        case .mountain: "云山"
        case .ruins: "遗迹地"
        }
    }
}

enum RoadKind: String, CaseIterable, Identifiable, Codable {
    case starRoad
    case rainbowRoad
    case bridge
    case tunnel
    case walkway

    var id: String { rawValue }
}

enum BuildingCategory: String, CaseIterable, Codable {
    case residential
    case shop
    case publicService
    case nature
    case entertainment
    case production
    case wonder
}

enum BuildingFootprint: String, CaseIterable, Codable {
    case oneByOne
    case oneByTwo
    case twoByTwo
}

enum BuildingOrientation: String, CaseIterable, Codable {
    case north
    case east
    case south
    case west
}

enum BuildingTheme: String, CaseIterable, Codable {
    case candy
    case forest
    case space
    case ocean
    case mechanical
    case festival
}

enum BuildingMaintenanceState: String, CaseIterable, Codable {
    case normal
    case needsCleaning
    case needsSupply
}

enum DecorationKind: String, CaseIterable, Identifiable, Codable {
    case streetLamp
    case bench
    case flowerBed
    case fountain
    case balloon
    case flag

    var id: String { rawValue }
}

struct TerrainRuleDefinition: Equatable, Identifiable {
    let terrain: TerrainKind
    let allowedRoads: [RoadKind]
    let protectedFromRegularBuildings: Bool
    let note: String

    var id: TerrainKind { terrain }
}

struct RoadSystemDefinition: Equatable, Identifiable {
    let kind: RoadKind
    let title: String
    let allowedTerrains: [TerrainKind]
    let connectsBuildings: Bool
    let note: String

    var id: RoadKind { kind }
}

struct BuildingConstructionDefinition: Equatable, Identifiable {
    let building: BuildingKind
    let category: BuildingCategory
    let footprint: BuildingFootprint
    let allowedOrientations: [BuildingOrientation]
    let supportedThemes: [BuildingTheme]
    let maintenanceStates: [BuildingMaintenanceState]
    let recycleRefundRatio: Double

    var id: BuildingKind { building }
}

struct DecorationDefinition: Equatable, Identifiable {
    let kind: DecorationKind
    let title: String
    let supportedThemes: [BuildingTheme]

    var id: DecorationKind { kind }
}

struct BlueprintModePolicy: Equatable {
    let allowsBatchPlanning: Bool
    let requiresConfirmBeforeBuild: Bool
    let previewShowsCostAndConflicts: Bool
    let maxPlannedItemsForChildren: Int
}

struct RoadCleanupHintPolicy: Equatable {
    let detectsDeadEnds: Bool
    let detectsDisconnectedBuildings: Bool
    let givesOneTapSuggestion: Bool
}

struct ConstructionConflictDefinition: Equatable, Identifiable {
    let id: String
    let title: String
    let childFriendlyMessage: String
    let recoveryAction: String
}

struct AppIconAssetDefinition: Equatable {
    let assetName: String
    let requiredVariants: Int
    let purpose: String
    let childSafetyNote: String
}

struct LaunchExperienceDefinition: Equatable {
    let backgroundColorAssetName: String
    let artworkAssetName: String
    let maxVisibleSeconds: Int
    let supportsReducedMotion: Bool
    let childSafetyNote: String
}

struct BuildingIllustrationAssetDefinition: Equatable, Identifiable {
    let id: String
    let building: BuildingKind
    let assetName: String
    let requiredVariants: Int
    let purpose: String
    let childSafetyNote: String
}

enum ReleaseAssetCatalog {
    static let appIcon = AppIconAssetDefinition(
        assetName: "AppIcon",
        requiredVariants: 28,
        purpose: "App Store、macOS、iPhone 和 iPad 的统一发布图标。",
        childSafetyNote: "图标只展示呼噜星球的建设主题，不包含广告、外部社交或购买诱导。"
    )

    static let launchExperience = LaunchExperienceDefinition(
        backgroundColorAssetName: "LaunchBackground",
        artworkAssetName: "LaunchArtwork",
        maxVisibleSeconds: 2,
        supportsReducedMotion: true,
        childSafetyNote: "启动体验保持安静、短时、低刺激，适合儿童快速进入城市。"
    )

    static let buildingIllustrations: [BuildingIllustrationAssetDefinition] = BuildingKind.allCases.map { building in
        BuildingIllustrationAssetDefinition(
            id: "building-\(building.rawValue)",
            building: building,
            assetName: "BuildingIllustrations/\(building.rawValue)",
            requiredVariants: 3,
            purpose: "\(building.title) 的最终发布插画资源。",
            childSafetyNote: "插画使用清晰、圆润、无压力的儿童友好视觉语言。"
        )
    }
}

enum MilestonePhase: Int, CaseIterable {
    case childTest = 1
    case beta = 2
    case launch = 3

    func isIncluded(through phase: MilestonePhase) -> Bool {
        rawValue <= phase.rawValue
    }
}

struct MilestoneRegionDefinition: Equatable, Identifiable {
    let id: String
    let title: String
    let phase: MilestonePhase
}

struct MilestoneTaskDefinition: Equatable, Identifiable {
    let id: String
    let title: String
    let phase: MilestonePhase
}

struct MilestoneBuildingDefinition: Equatable, Identifiable {
    let id: String
    let title: String
    let phase: MilestonePhase
}

struct MilestoneResidentDefinition: Equatable, Identifiable {
    let id: String
    let title: String
    let phase: MilestonePhase
}

struct AudioCueDefinition: Equatable, Identifiable {
    let id: String
    let title: String
    let canBeMuted: Bool
}

struct ThemePackDefinition: Equatable, Identifiable {
    let id: String
    let title: String
    let parentGateRequired: Bool
    let changesCoreProgression: Bool
}

struct CrashRateReadinessDefinition: Equatable {
    let targetCrashRatePercent: Double
    let minimumSessionCount: Int
}

struct LongTermGoalDefinition: Equatable, Identifiable {
    let id: String
    let title: String
    let targetDay: Int
}

struct ChildTestingPlanDefinition: Equatable {
    let targetParticipantCount: Int
    let requiresParentConsent: Bool
    let capturesPersonalData: Bool
}

struct RetentionContentDefinition: Equatable {
    let dailyTaskCount: Int
    let allowsOfflineCompletion: Bool
}

enum CommercialMilestoneCatalog {
    static let regions: [MilestoneRegionDefinition] = [
        MilestoneRegionDefinition(id: "starter-plaza", title: "星球广场", phase: .childTest),
        MilestoneRegionDefinition(id: "bubble-lake", title: "泡泡湖", phase: .beta),
        MilestoneRegionDefinition(id: "rainbow-forest", title: "彩虹森林", phase: .beta),
        MilestoneRegionDefinition(id: "crystal-hills", title: "水晶山丘", phase: .launch),
        MilestoneRegionDefinition(id: "starlight-port", title: "星光港", phase: .launch)
    ]

    static let tasks: [MilestoneTaskDefinition] = (1...60).map { index in
        MilestoneTaskDefinition(
            id: "task-\(index)",
            title: "城市成长任务 \(index)",
            phase: phase(for: index, childTestLimit: 12, betaLimit: 30)
        )
    }

    static let buildings: [MilestoneBuildingDefinition] = (1...40).map { index in
        MilestoneBuildingDefinition(
            id: "building-plan-\(index)",
            title: "发布建筑 \(index)",
            phase: phase(for: index, childTestLimit: 10, betaLimit: 25)
        )
    }

    static let residents: [MilestoneResidentDefinition] = (1...30).map { index in
        MilestoneResidentDefinition(
            id: "resident-\(index)",
            title: "呼噜居民 \(index)",
            phase: phase(for: index, childTestLimit: 8, betaLimit: 20)
        )
    }

    static let audioCues: [AudioCueDefinition] = [
        AudioCueDefinition(id: "build", title: "建造完成", canBeMuted: true),
        AudioCueDefinition(id: "upgrade", title: "建筑升级", canBeMuted: true),
        AudioCueDefinition(id: "quest", title: "任务完成", canBeMuted: true),
        AudioCueDefinition(id: "reward", title: "奖励获得", canBeMuted: true)
    ]

    static let sevenDayRetention = RetentionContentDefinition(
        dailyTaskCount: 7,
        allowsOfflineCompletion: true
    )

    static let crashReadiness = CrashRateReadinessDefinition(
        targetCrashRatePercent: 0.5,
        minimumSessionCount: 1_000
    )

    static let longTermGoals: [LongTermGoalDefinition] = [
        LongTermGoalDefinition(id: "day-7", title: "完成第一周城市计划", targetDay: 7),
        LongTermGoalDefinition(id: "day-14", title: "解锁第二个主题区域", targetDay: 14),
        LongTermGoalDefinition(id: "day-30", title: "完成 30 天长期目标", targetDay: 30)
    ]

    static let themePacks: [ThemePackDefinition] = [
        ThemePackDefinition(id: "candy-town", title: "糖果小镇", parentGateRequired: true, changesCoreProgression: false),
        ThemePackDefinition(id: "ocean-holiday", title: "海洋假日", parentGateRequired: true, changesCoreProgression: false),
        ThemePackDefinition(id: "space-builder", title: "太空工坊", parentGateRequired: true, changesCoreProgression: false)
    ]

    static let childTestingPlan = ChildTestingPlanDefinition(
        targetParticipantCount: 10,
        requiresParentConsent: true,
        capturesPersonalData: false
    )

    static func countTasks(through phase: MilestonePhase) -> Int {
        tasks.filter { $0.phase.isIncluded(through: phase) }.count
    }

    static func countBuildings(through phase: MilestonePhase) -> Int {
        buildings.filter { $0.phase.isIncluded(through: phase) }.count
    }

    static func countResidents(through phase: MilestonePhase) -> Int {
        residents.filter { $0.phase.isIncluded(through: phase) }.count
    }

    private static func phase(for index: Int, childTestLimit: Int, betaLimit: Int) -> MilestonePhase {
        if index <= childTestLimit { return .childTest }
        if index <= betaLimit { return .beta }
        return .launch
    }
}

enum BuildingKind: String, CaseIterable, Identifiable, Codable {
    case road
    case bridge
    case house
    case bakery
    case garden
    case energyStation
    case plaza
    case starlightPort

    var id: String { rawValue }

    var title: String {
        switch self {
        case .road: "星路"
        case .bridge: "泡泡桥"
        case .house: "小房子"
        case .bakery: "面包店"
        case .garden: "花园"
        case .energyStation: "能量站"
        case .plaza: "星球广场"
        case .starlightPort: "星光港口"
        }
    }

    var symbol: String {
        switch self {
        case .road: "road.lanes"
        case .bridge: "water.waves"
        case .house: "house.fill"
        case .bakery: "birthday.cake.fill"
        case .garden: "leaf.fill"
        case .energyStation: "bolt.fill"
        case .plaza: "star.circle.fill"
        case .starlightPort: "sailboat.fill"
        }
    }

    var cost: ResourceWallet {
        switch self {
        case .road: ResourceWallet(coins: 2)
        case .bridge: ResourceWallet(coins: 18, energy: 2)
        case .house: ResourceWallet(coins: 12, energy: 1)
        case .bakery: ResourceWallet(coins: 20, energy: 2)
        case .garden: ResourceWallet(coins: 10)
        case .energyStation: ResourceWallet(coins: 24)
        case .plaza: ResourceWallet(coins: 36, energy: 3, hearts: 2)
        case .starlightPort: ResourceWallet(coins: 34, energy: 3, hearts: 1)
        }
    }

    var reward: ResourceWallet {
        switch self {
        case .road: ResourceWallet()
        case .bridge: ResourceWallet(hearts: 1)
        case .house: ResourceWallet(hearts: 1)
        case .bakery: ResourceWallet(coins: 4, hearts: 1)
        case .garden: ResourceWallet(hearts: 2)
        case .energyStation: ResourceWallet(energy: 2)
        case .plaza: ResourceWallet(coins: 8, hearts: 3)
        case .starlightPort: ResourceWallet(coins: 6, energy: 1, hearts: 3)
        }
    }
}

enum ResourceKind: String, CaseIterable, Identifiable, Codable {
    case coins
    case energy
    case hearts
    case materials

    var id: String { rawValue }

    var title: String {
        switch self {
        case .coins: "星星币"
        case .energy: "能量"
        case .hearts: "爱心"
        case .materials: "材料"
        }
    }
}

struct ResourceWallet: Equatable, Codable {
    var coins: Int = 0
    var energy: Int = 0
    var hearts: Int = 0
    var materials: Int = 0

    enum CodingKeys: String, CodingKey {
        case coins
        case energy
        case hearts
        case materials
    }

    init(coins: Int = 0, energy: Int = 0, hearts: Int = 0, materials: Int = 0) {
        self.coins = coins
        self.energy = energy
        self.hearts = hearts
        self.materials = materials
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        coins = try container.decodeIfPresent(Int.self, forKey: .coins) ?? 0
        energy = try container.decodeIfPresent(Int.self, forKey: .energy) ?? 0
        hearts = try container.decodeIfPresent(Int.self, forKey: .hearts) ?? 0
        materials = try container.decodeIfPresent(Int.self, forKey: .materials) ?? 0
    }

    func canPay(_ cost: ResourceWallet) -> Bool {
        coins >= cost.coins
            && energy >= cost.energy
            && hearts >= cost.hearts
            && materials >= cost.materials
    }

    mutating func pay(_ cost: ResourceWallet) {
        coins -= cost.coins
        energy -= cost.energy
        hearts -= cost.hearts
        materials -= cost.materials
    }

    mutating func add(_ reward: ResourceWallet) {
        coins += reward.coins
        energy += reward.energy
        hearts += reward.hearts
        materials += reward.materials
    }

    func multiplied(by factor: Int) -> ResourceWallet {
        ResourceWallet(
            coins: coins * factor,
            energy: energy * factor,
            hearts: hearts * factor,
            materials: materials * factor
        )
    }

    func capped(at maximum: ResourceWallet) -> ResourceWallet {
        ResourceWallet(
            coins: min(coins, maximum.coins),
            energy: min(energy, maximum.energy),
            hearts: min(hearts, maximum.hearts),
            materials: min(materials, maximum.materials)
        )
    }

    func deficit(toPay cost: ResourceWallet) -> ResourceWallet {
        ResourceWallet(
            coins: max(0, cost.coins - coins),
            energy: max(0, cost.energy - energy),
            hearts: max(0, cost.hearts - hearts),
            materials: max(0, cost.materials - materials)
        )
    }

    func amount(for resource: ResourceKind) -> Int {
        switch resource {
        case .coins: coins
        case .energy: energy
        case .hearts: hearts
        case .materials: materials
        }
    }

    var isEmpty: Bool {
        ResourceKind.allCases.allSatisfy { amount(for: $0) == 0 }
    }
}

struct ResourceFlow: Equatable, Identifiable {
    let id: String
    let title: String
    let wallet: ResourceWallet
    let cadence: String
    let note: String

    func includes(_ resource: ResourceKind) -> Bool {
        wallet.amount(for: resource) > 0
    }
}

enum CommercialResourceKind: String, CaseIterable, Identifiable, Codable {
    case cosmeticTicket
    case familyPassEntitlement

    var id: String { rawValue }

    var title: String {
        switch self {
        case .cosmeticTicket: "装饰券"
        case .familyPassEntitlement: "家庭权益"
        }
    }
}

struct CommercialResourceWallet: Equatable, Codable {
    var cosmeticTickets: Int = 0
    var familyPassEntitlements: Int = 0

    init(cosmeticTickets: Int = 0, familyPassEntitlements: Int = 0) {
        self.cosmeticTickets = cosmeticTickets
        self.familyPassEntitlements = familyPassEntitlements
    }

    func amount(for resource: CommercialResourceKind) -> Int {
        switch resource {
        case .cosmeticTicket: cosmeticTickets
        case .familyPassEntitlement: familyPassEntitlements
        }
    }

    var isEmpty: Bool {
        CommercialResourceKind.allCases.allSatisfy { amount(for: $0) == 0 }
    }
}

enum BaseResourceCommercialPolicy: String, Codable {
    case neverSellForMoney
}

enum MonetizationModel: String, CaseIterable, Codable {
    case paidApp
    case nonConsumableThemePack
    case storyExpansion
}

enum PurchaseGateKind: String, CaseIterable, Codable {
    case parentGate
    case restorePurchases
    case refundSupport
    case familySharing
    case privacyReview
}

struct CommercialResourcePolicy: Equatable {
    let baseResourcePolicy: BaseResourceCommercialPolicy
    let purchasableResources: Set<CommercialResourceKind>
    let notes: [String]

    func permitsBaseResourcePurchase(_ resource: ResourceKind) -> Bool {
        switch baseResourcePolicy {
        case .neverSellForMoney:
            return false
        }
    }
}

struct MonetizationPolicy: Equatable {
    let chosenModels: [MonetizationModel]
    let prohibitsPressureResourceSales: Bool
    let requiresParentGateForPurchases: Bool
    let requiresRestorePurchases: Bool
    let requiresRefundSupport: Bool
    let requiredComplianceGates: [PurchaseGateKind]
}

struct MonetizationProduct: Equatable, Identifiable {
    let id: String
    let title: String
    let model: MonetizationModel
    let priceTier: String
    let familySharingEligible: Bool
    let affectsBaseProgression: Bool
    let note: String
}

struct HuluPlanetPlaybackSettings: Equatable {
    var isMuted: Bool
    var volume: Double
    var reduceMotionEnabled: Bool
    var lowReadingModeEnabled: Bool

    init(
        isMuted: Bool = false,
        volume: Double = 0.65,
        reduceMotionEnabled: Bool = false,
        lowReadingModeEnabled: Bool = false
    ) {
        self.isMuted = isMuted
        self.volume = min(max(volume, 0), 1)
        self.reduceMotionEnabled = reduceMotionEnabled
        self.lowReadingModeEnabled = lowReadingModeEnabled
    }
}

struct BuildingProductionCycle: Equatable, Identifiable {
    let building: BuildingKind
    let intervalSeconds: TimeInterval
    let reward: ResourceWallet
    let maxStoredCycles: Int

    var id: String { building.id }
}

enum RegionKind: String, CaseIterable, Identifiable, Codable {
    case centralMeadow
    case rainbowForest
    case starlightCoast

    var id: String { rawValue }

    var title: String {
        switch self {
        case .centralMeadow: "中心草地区"
        case .rainbowForest: "彩虹森林"
        case .starlightCoast: "星砂海岸"
        }
    }
}

struct BuildingUpgradeTier: Equatable, Identifiable {
    let building: BuildingKind
    let level: Int
    let title: String
    let cost: ResourceWallet
    let productionMultiplier: Int
    let note: String

    var id: String { "\(building.id)-level-\(level)" }
}

struct RegionUnlockDefinition: Equatable, Identifiable {
    let region: RegionKind
    let coordinates: Set<PlanetCoordinate>
    let requirements: [QuestRequirement]
    let reward: ResourceWallet
    let note: String

    var id: String { region.id }
}

struct ThemeCollectionDefinition: Equatable, Identifiable {
    let id: String
    let title: String
    let requiredBuildings: [BuildingKind]
    let reward: ResourceWallet
    let note: String

    func isComplete(tiles: [PlanetTile]) -> Bool {
        let builtBuildings = Set(tiles.compactMap(\.building))
        return requiredBuildings.allSatisfy { builtBuildings.contains($0) }
    }
}

struct ThemeCollectionProgress: Equatable, Identifiable {
    let collection: ThemeCollectionDefinition
    let builtCount: Int
    let requiredCount: Int
    let isRewardClaimed: Bool

    var id: String { collection.id }
    var isComplete: Bool { builtCount >= requiredCount }
    var canClaimReward: Bool { isComplete && !isRewardClaimed }
}

struct BuildingUpgradeState: Equatable, Codable {
    var coordinate: PlanetCoordinate
    var level: Int
}

struct OfflineEarningsPolicy: Equatable {
    let maxElapsedSeconds: TimeInterval
    let maxReward: ResourceWallet

    func cappedElapsedSeconds(from elapsedSeconds: TimeInterval) -> TimeInterval {
        min(max(0, elapsedSeconds), maxElapsedSeconds)
    }
}

struct StarterResourceProtectionPolicy: Equatable {
    func grant(for wallet: ResourceWallet, cost: ResourceWallet, building: BuildingKind, tutorialStep: TutorialStep) -> ResourceWallet {
        switch (tutorialStep, building) {
        case (.buildFirstRoad, .road),
             (.buildFirstHouse, .house):
            wallet.deficit(toPay: cost)
        default:
            ResourceWallet()
        }
    }
}

struct RecoverySupplyPolicy: Equatable {
    let baseGrant: ResourceWallet
    let fallbackBuild: BuildingKind

    func supply(for wallet: ResourceWallet) -> ResourceWallet {
        let deficit = wallet.deficit(toPay: fallbackBuild.cost)
        return ResourceWallet(
            coins: max(baseGrant.coins, deficit.coins),
            energy: max(baseGrant.energy, deficit.energy),
            hearts: max(baseGrant.hearts, deficit.hearts),
            materials: max(baseGrant.materials, deficit.materials)
        )
    }

    func canRecover(_ wallet: ResourceWallet) -> Bool {
        var recoveredWallet = wallet
        recoveredWallet.add(supply(for: wallet))
        return recoveredWallet.canPay(fallbackBuild.cost)
    }
}

enum PerformanceTier: String, CaseIterable, Identifiable {
    case minimumMac
    case standardMac
    case futureIPad
    case futureIPhone

    var id: String { rawValue }

    var title: String {
        switch self {
        case .minimumMac:
            return "Minimum Mac"
        case .standardMac:
            return "Standard Mac"
        case .futureIPad:
            return "Future iPad"
        case .futureIPhone:
            return "Future iPhone"
        }
    }
}

enum AnimationLoadLevel: String, CaseIterable, Identifiable {
    case full
    case reduced
    case staticOnly

    var id: String { rawValue }
}

struct MapScalePerformanceBudget: Equatable, Identifiable {
    let mapSize: Int
    let maxVisibleTiles: Int
    let maxLayoutMilliseconds: Int
    let requiresLocalRefresh: Bool

    var id: String { "map-\(mapSize)" }
}

struct ResidentScalePerformanceBudget: Equatable, Identifiable {
    let residentCount: Int
    let maxSimulationMilliseconds: Int
    let maxVisibleBubbles: Int

    var id: String { "residents-\(residentCount)" }
}

struct MemoryStartupBudget: Equatable {
    let tier: PerformanceTier
    let maxResidentMemoryMegabytes: Int
    let maxColdStartMilliseconds: Int
    let maxWarmStartMilliseconds: Int
}

struct AssetCachePolicy: Equatable {
    let maxDecodedImageMegabytes: Int
    let maxAudioMegabytes: Int
    let evictsUnusedAssetsAfterSeconds: TimeInterval
    let preloadsCriticalAssetsOnly: Bool
}

struct LocalRefreshPolicy: Equatable {
    let baseMapSize: Int
    let largeMapThreshold: Int
    let visiblePaddingTiles: Int

    func shouldUseLocalRefresh(mapSize: Int) -> Bool {
        mapSize >= largeMapThreshold
    }
}

struct AnimationDegradationPolicy: Equatable {
    let defaultLevel: AnimationLoadLevel
    let reduceMotionLevel: AnimationLoadLevel
    let lowPowerLevel: AnimationLoadLevel
    let maxConcurrentCelebrations: Int
    let maxParticleBurstsPerSecond: Int
}

struct StabilityMetricPolicy: Equatable {
    let maxCrashRate: Double
    let maxHangRate: Double
    let maxSlowFrameRate: Double
    let privacyNote: String
}

struct RegressionBuildDefinition: Equatable, Identifiable {
    let id: String
    let configuration: String
    let destination: String
    let commandSummary: String
}

enum PerformanceCatalog {
    static let mapBudgets: [MapScalePerformanceBudget] = [
        MapScalePerformanceBudget(
            mapSize: 10,
            maxVisibleTiles: 100,
            maxLayoutMilliseconds: 12,
            requiresLocalRefresh: false
        ),
        MapScalePerformanceBudget(
            mapSize: 20,
            maxVisibleTiles: 160,
            maxLayoutMilliseconds: 16,
            requiresLocalRefresh: true
        ),
        MapScalePerformanceBudget(
            mapSize: 40,
            maxVisibleTiles: 196,
            maxLayoutMilliseconds: 24,
            requiresLocalRefresh: true
        )
    ]

    static let residentBudgets: [ResidentScalePerformanceBudget] = [
        ResidentScalePerformanceBudget(
            residentCount: 10,
            maxSimulationMilliseconds: 4,
            maxVisibleBubbles: 6
        ),
        ResidentScalePerformanceBudget(
            residentCount: 50,
            maxSimulationMilliseconds: 8,
            maxVisibleBubbles: 8
        ),
        ResidentScalePerformanceBudget(
            residentCount: 100,
            maxSimulationMilliseconds: 12,
            maxVisibleBubbles: 10
        ),
        ResidentScalePerformanceBudget(
            residentCount: 300,
            maxSimulationMilliseconds: 20,
            maxVisibleBubbles: 12
        )
    ]

    static let memoryStartupBudgets: [MemoryStartupBudget] = [
        MemoryStartupBudget(
            tier: .minimumMac,
            maxResidentMemoryMegabytes: 360,
            maxColdStartMilliseconds: 2_500,
            maxWarmStartMilliseconds: 1_200
        ),
        MemoryStartupBudget(
            tier: .standardMac,
            maxResidentMemoryMegabytes: 300,
            maxColdStartMilliseconds: 1_800,
            maxWarmStartMilliseconds: 900
        ),
        MemoryStartupBudget(
            tier: .futureIPad,
            maxResidentMemoryMegabytes: 280,
            maxColdStartMilliseconds: 2_200,
            maxWarmStartMilliseconds: 1_100
        ),
        MemoryStartupBudget(
            tier: .futureIPhone,
            maxResidentMemoryMegabytes: 240,
            maxColdStartMilliseconds: 2_200,
            maxWarmStartMilliseconds: 1_100
        )
    ]

    static let assetCachePolicy = AssetCachePolicy(
        maxDecodedImageMegabytes: 96,
        maxAudioMegabytes: 48,
        evictsUnusedAssetsAfterSeconds: 120,
        preloadsCriticalAssetsOnly: true
    )

    static let localRefreshPolicy = LocalRefreshPolicy(
        baseMapSize: 10,
        largeMapThreshold: 20,
        visiblePaddingTiles: 2
    )

    static let animationDegradationPolicy = AnimationDegradationPolicy(
        defaultLevel: .full,
        reduceMotionLevel: .staticOnly,
        lowPowerLevel: .reduced,
        maxConcurrentCelebrations: 2,
        maxParticleBurstsPerSecond: 4
    )

    static let stabilityMetricPolicy = StabilityMetricPolicy(
        maxCrashRate: 0.005,
        maxHangRate: 0.01,
        maxSlowFrameRate: 0.03,
        privacyNote: "Only aggregate crash and hang signals are allowed; no child profile text or city names."
    )

    static let regressionBuilds: [RegressionBuildDefinition] = [
        RegressionBuildDefinition(
            id: "macos-debug-build-for-testing",
            configuration: "Debug",
            destination: "platform=macOS",
            commandSummary: "xcodebuild build-for-testing"
        ),
        RegressionBuildDefinition(
            id: "macos-release-build",
            configuration: "Release",
            destination: "platform=macOS",
            commandSummary: "xcodebuild build"
        ),
        RegressionBuildDefinition(
            id: "ios-simulator-debug-build",
            configuration: "Debug",
            destination: "iOS Simulator",
            commandSummary: "pending iOS target support"
        )
    ]
}

enum AnalyticsEventKind: String, CaseIterable, Identifiable {
    case appInstalled
    case firstLaunch
    case firstRoadBuilt
    case firstHouseBuilt
    case firstShopBuilt
    case firstChapterCompleted
    case economySnapshot
    case taskCompleted
    case crashSummary

    var id: String { rawValue }
}

enum AnalyticsMetricKind: String, CaseIterable, Identifiable {
    case dayOneRetention
    case daySevenRetention
    case dayThirtyRetention
    case firstBuildCompletion
    case firstChapterCompletion
    case economyHealth
    case taskCompletionRate
    case crashRate

    var id: String { rawValue }
}

struct AnalyticsEventDefinition: Equatable, Identifiable {
    let kind: AnalyticsEventKind
    let title: String
    let allowedFields: [String]
    let disallowedFields: [String]
    let note: String

    var id: String { kind.id }
}

struct AnalyticsFunnelStep: Equatable, Identifiable {
    let order: Int
    let event: AnalyticsEventKind
    let title: String

    var id: String { "\(order)-\(event.id)" }
}

struct AnalyticsMetricDefinition: Equatable, Identifiable {
    let kind: AnalyticsMetricKind
    let title: String
    let sourceEvents: [AnalyticsEventKind]
    let target: String

    var id: String { kind.id }
}

struct AnalyticsPrivacyPolicy: Equatable {
    let allowedCollectionScope: String
    let forbiddenFields: [String]
    let requiresParentGateForDiagnosticsUpload: Bool
    let allowsAdvertisingIdentifier: Bool
    let allowsPreciseLocation: Bool
}

struct RemoteConfigurationPolicy: Equatable {
    let evaluatedUseCases: [String]
    let forbiddenUseCases: [String]
    let rolloutSteps: [Int]
    let requiresOfflineFallback: Bool
    let requiresKillSwitch: Bool
}

enum AnalyticsCatalog {
    static let privacyPolicy = AnalyticsPrivacyPolicy(
        allowedCollectionScope: "Aggregate gameplay, economy, task, crash, and performance counters only.",
        forbiddenFields: [
            "childName",
            "birthday",
            "school",
            "contact",
            "preciseLocation",
            "advertisingIdentifier",
            "freeText",
            "cityName"
        ],
        requiresParentGateForDiagnosticsUpload: true,
        allowsAdvertisingIdentifier: false,
        allowsPreciseLocation: false
    )

    static let eventDefinitions: [AnalyticsEventDefinition] = [
        AnalyticsEventDefinition(
            kind: .appInstalled,
            title: "安装",
            allowedFields: ["appVersion", "buildNumber", "platform"],
            disallowedFields: privacyPolicy.forbiddenFields,
            note: "只用于安装到留存漏斗起点，不关联儿童身份。"
        ),
        AnalyticsEventDefinition(
            kind: .firstLaunch,
            title: "首次进入",
            allowedFields: ["appVersion", "platform", "locale"],
            disallowedFields: privacyPolicy.forbiddenFields,
            note: "用于判断首屏和新手引导是否顺利。"
        ),
        AnalyticsEventDefinition(
            kind: .firstRoadBuilt,
            title: "第一条路",
            allowedFields: ["chapterID", "tutorialStep", "elapsedBucket"],
            disallowedFields: privacyPolicy.forbiddenFields,
            note: "衡量空间规划第一步是否自然完成。"
        ),
        AnalyticsEventDefinition(
            kind: .firstHouseBuilt,
            title: "第一座房子",
            allowedFields: ["chapterID", "tutorialStep", "elapsedBucket"],
            disallowedFields: privacyPolicy.forbiddenFields,
            note: "衡量 3 分钟 MVP 目标。"
        ),
        AnalyticsEventDefinition(
            kind: .firstShopBuilt,
            title: "第一家商店",
            allowedFields: ["chapterID", "buildingKind", "elapsedBucket"],
            disallowedFields: privacyPolicy.forbiddenFields,
            note: "连接商业街章节和早期经济理解。"
        ),
        AnalyticsEventDefinition(
            kind: .firstChapterCompleted,
            title: "第一章完成",
            allowedFields: ["chapterID", "elapsedBucket", "taskCount"],
            disallowedFields: privacyPolicy.forbiddenFields,
            note: "核心新手漏斗完成事件。"
        ),
        AnalyticsEventDefinition(
            kind: .economySnapshot,
            title: "经济系统快照",
            allowedFields: ["resourceBucket", "chapterID", "buildingCount", "supplyUsed"],
            disallowedFields: privacyPolicy.forbiddenFields,
            note: "只记录区间和计数，不上传具体城市布局。"
        ),
        AnalyticsEventDefinition(
            kind: .taskCompleted,
            title: "任务完成",
            allowedFields: ["taskID", "taskType", "chapterID", "rewardBucket"],
            disallowedFields: privacyPolicy.forbiddenFields,
            note: "用于任务完成率和难度调整。"
        ),
        AnalyticsEventDefinition(
            kind: .crashSummary,
            title: "崩溃摘要",
            allowedFields: ["appVersion", "buildNumber", "platform", "exceptionType"],
            disallowedFields: privacyPolicy.forbiddenFields,
            note: "只能上传聚合崩溃信号，诊断详情需要单独授权。"
        )
    ]

    static let coreMetrics: [AnalyticsMetricDefinition] = [
        AnalyticsMetricDefinition(
            kind: .dayOneRetention,
            title: "D1 留存",
            sourceEvents: [.firstLaunch],
            target: "Monitor by install cohort."
        ),
        AnalyticsMetricDefinition(
            kind: .daySevenRetention,
            title: "D7 留存",
            sourceEvents: [.firstLaunch],
            target: "Validate weekly task and theme loop."
        ),
        AnalyticsMetricDefinition(
            kind: .dayThirtyRetention,
            title: "D30 留存",
            sourceEvents: [.firstLaunch],
            target: "Validate long-term city goals."
        ),
        AnalyticsMetricDefinition(
            kind: .firstBuildCompletion,
            title: "完成第一建造",
            sourceEvents: [.firstRoadBuilt, .firstHouseBuilt],
            target: "Most children should complete it in the first session."
        ),
        AnalyticsMetricDefinition(
            kind: .firstChapterCompletion,
            title: "完成第一章",
            sourceEvents: [.firstChapterCompleted],
            target: "Core onboarding completion metric."
        ),
        AnalyticsMetricDefinition(
            kind: .economyHealth,
            title: "经济系统监控",
            sourceEvents: [.economySnapshot],
            target: "Find resource stalls without selling base resources."
        ),
        AnalyticsMetricDefinition(
            kind: .taskCompletionRate,
            title: "任务完成率监控",
            sourceEvents: [.taskCompleted],
            target: "Tune task difficulty by chapter and task type."
        ),
        AnalyticsMetricDefinition(
            kind: .crashRate,
            title: "崩溃率监控",
            sourceEvents: [.crashSummary],
            target: "Keep commercial release below 0.5% crash rate."
        )
    ]

    static let onboardingFunnel: [AnalyticsFunnelStep] = [
        AnalyticsFunnelStep(order: 1, event: .appInstalled, title: "安装"),
        AnalyticsFunnelStep(order: 2, event: .firstLaunch, title: "首次进入"),
        AnalyticsFunnelStep(order: 3, event: .firstRoadBuilt, title: "第一条路"),
        AnalyticsFunnelStep(order: 4, event: .firstHouseBuilt, title: "第一座房子"),
        AnalyticsFunnelStep(order: 5, event: .firstShopBuilt, title: "第一家商店"),
        AnalyticsFunnelStep(order: 6, event: .firstChapterCompleted, title: "第一章完成")
    ]

    static let remoteConfigurationPolicy = RemoteConfigurationPolicy(
        evaluatedUseCases: [
            "任务奖励表",
            "章节开放节奏",
            "节日活动内容包",
            "非强制 UI 文案"
        ],
        forbiddenUseCases: [
            "儿童个人资料",
            "付费压力数值",
            "陌生人社交",
            "基础玩法开关"
        ],
        rolloutSteps: [1, 5, 25, 50, 100],
        requiresOfflineFallback: true,
        requiresKillSwitch: true
    )
}

enum GrowthCatalog {
    static let upgradeTiers: [BuildingUpgradeTier] = [
        BuildingUpgradeTier(
            building: .house,
            level: 2,
            title: "温暖小房子",
            cost: ResourceWallet(coins: 16, hearts: 2, materials: 3),
            productionMultiplier: 1,
            note: "提高居民长期目标，不改变早期建造压力。"
        ),
        BuildingUpgradeTier(
            building: .bakery,
            level: 2,
            title: "甜甜面包店",
            cost: ResourceWallet(coins: 20, energy: 1, materials: 4),
            productionMultiplier: 2,
            note: "让商业街在中期获得更明确的金币成长。"
        ),
        BuildingUpgradeTier(
            building: .garden,
            level: 2,
            title: "彩虹花园",
            cost: ResourceWallet(coins: 14, hearts: 2, materials: 4),
            productionMultiplier: 2,
            note: "把爱心和材料循环接入长期装饰目标。"
        ),
        BuildingUpgradeTier(
            building: .energyStation,
            level: 2,
            title: "闪闪能量站",
            cost: ResourceWallet(coins: 24, energy: 2, materials: 5),
            productionMultiplier: 2,
            note: "支持后续区域扩张，但仍需要材料投入。"
        ),
        BuildingUpgradeTier(
            building: .starlightPort,
            level: 2,
            title: "热闹星光港口",
            cost: ResourceWallet(coins: 30, energy: 2, hearts: 3, materials: 6),
            productionMultiplier: 2,
            note: "作为后期城市外联目标，提供更高材料回流。"
        )
    ]

    static let regionUnlocks: [RegionUnlockDefinition] = [
        RegionUnlockDefinition(
            region: .centralMeadow,
            coordinates: [],
            requirements: [],
            reward: ResourceWallet(),
            note: "新城市默认开放的安全建设区。"
        ),
        RegionUnlockDefinition(
            region: .rainbowForest,
            coordinates: [
                PlanetCoordinate(row: 4, column: 7),
                PlanetCoordinate(row: 4, column: 8),
                PlanetCoordinate(row: 5, column: 7),
                PlanetCoordinate(row: 5, column: 8),
                PlanetCoordinate(row: 6, column: 7),
                PlanetCoordinate(row: 6, column: 8)
            ],
            requirements: [.connect(.bridge)],
            reward: ResourceWallet(coins: 18, hearts: 4),
            note: "通过泡泡桥章节开放，承接探索和自然主题收集。"
        ),
        RegionUnlockDefinition(
            region: .starlightCoast,
            coordinates: [
                PlanetCoordinate(row: 7, column: 7),
                PlanetCoordinate(row: 7, column: 8),
                PlanetCoordinate(row: 8, column: 7),
                PlanetCoordinate(row: 8, column: 8),
                PlanetCoordinate(row: 9, column: 7),
                PlanetCoordinate(row: 9, column: 8)
            ],
            requirements: [.build(.starlightPort, count: 1)],
            reward: ResourceWallet(coins: 24, energy: 2, materials: 3),
            note: "后期港口区域，为商业化前的长线留存目标铺路。"
        )
    ]

    static let themeCollections: [ThemeCollectionDefinition] = [
        ThemeCollectionDefinition(
            id: "cozy-neighborhood",
            title: "温暖社区",
            requiredBuildings: [.road, .house, .garden],
            reward: ResourceWallet(coins: 12, hearts: 3, materials: 1),
            note: "鼓励儿童把道路、居住和自然照料组合起来。"
        ),
        ThemeCollectionDefinition(
            id: "busy-market",
            title: "热闹商业街",
            requiredBuildings: [.road, .bakery, .energyStation],
            reward: ResourceWallet(coins: 18, energy: 1, hearts: 2),
            note: "把商业街和基础公共设施绑定成中期目标。"
        ),
        ThemeCollectionDefinition(
            id: "explorer-route",
            title: "探险路线",
            requiredBuildings: [.bridge, .starlightPort],
            reward: ResourceWallet(coins: 24, energy: 2, hearts: 3, materials: 3),
            note: "覆盖跨区域探索，给后期地图扩张一个清晰收集目标。"
        )
    ]

    static func upgradeLevel(for coordinate: PlanetCoordinate, in states: [BuildingUpgradeState]) -> Int {
        states.first { $0.coordinate == coordinate }?.level ?? 1
    }

    static func nextUpgradeTier(
        for building: BuildingKind,
        currentLevel: Int
    ) -> BuildingUpgradeTier? {
        upgradeTiers
            .filter { $0.building == building && $0.level > currentLevel }
            .sorted { $0.level < $1.level }
            .first
    }

    static func themeCollectionProgress(
        for collection: ThemeCollectionDefinition,
        tiles: [PlanetTile],
        claimedThemeCollectionIDs: Set<String>
    ) -> ThemeCollectionProgress {
        let builtBuildings = Set(tiles.compactMap(\.building))
        let builtCount = collection.requiredBuildings.filter { builtBuildings.contains($0) }.count
        return ThemeCollectionProgress(
            collection: collection,
            builtCount: builtCount,
            requiredCount: collection.requiredBuildings.count,
            isRewardClaimed: claimedThemeCollectionIDs.contains(collection.id)
        )
    }

    static func inferredUnlockedRegions(from tiles: [PlanetTile]) -> Set<RegionKind> {
        var regions: Set<RegionKind> = [.centralMeadow]
        for definition in regionUnlocks where definition.region != .centralMeadow {
            if !definition.coordinates.isEmpty,
               definition.coordinates.allSatisfy({ coordinate in
                   tiles.first { $0.coordinate == coordinate }?.isUnlocked == true
               }) {
                regions.insert(definition.region)
            }
        }
        return regions
    }
}

enum CommercialCatalog {
    static let launchWallet = CommercialResourceWallet()
    static let policy = CommercialResourcePolicy(
        baseResourcePolicy: .neverSellForMoney,
        purchasableResources: [.cosmeticTicket, .familyPassEntitlement],
        notes: [
            "基础资源只通过游玩获得，不作为付费消耗品出售。",
            "商业化资源只能用于外观表达、家长权益或非进度型功能。",
            "主线、区域、升级和任务不得依赖商业化资源。"
        ]
    )
}

enum CityConstructionCatalog {
    static let terrainRules: [TerrainRuleDefinition] = [
        TerrainRuleDefinition(
            terrain: .meadow,
            allowedRoads: [.starRoad, .rainbowRoad, .walkway],
            protectedFromRegularBuildings: false,
            note: "基础建造地块，适合新手道路和住宅。"
        ),
        TerrainRuleDefinition(
            terrain: .crystal,
            allowedRoads: [.starRoad, .rainbowRoad, .walkway],
            protectedFromRegularBuildings: false,
            note: "适合公共服务和奇观，引导中期扩张。"
        ),
        TerrainRuleDefinition(
            terrain: .lake,
            allowedRoads: [.bridge],
            protectedFromRegularBuildings: true,
            note: "泡泡湖需要桥梁通行，避免普通建筑覆盖水面。"
        ),
        TerrainRuleDefinition(
            terrain: .forest,
            allowedRoads: [.walkway, .rainbowRoad],
            protectedFromRegularBuildings: true,
            note: "森林优先保护自然景观，只允许轻量路径。"
        ),
        TerrainRuleDefinition(
            terrain: .sand,
            allowedRoads: [.starRoad, .walkway],
            protectedFromRegularBuildings: false,
            note: "星砂海岸支持轻量商业和装饰。"
        ),
        TerrainRuleDefinition(
            terrain: .dust,
            allowedRoads: [.starRoad, .rainbowRoad],
            protectedFromRegularBuildings: false,
            note: "星尘地用于后期生产和港口扩展。"
        ),
        TerrainRuleDefinition(
            terrain: .mountain,
            allowedRoads: [.tunnel],
            protectedFromRegularBuildings: true,
            note: "山地需要隧道连接，避免儿童误以为道路可直接穿越。"
        ),
        TerrainRuleDefinition(
            terrain: .ruins,
            allowedRoads: [.walkway],
            protectedFromRegularBuildings: true,
            note: "遗迹地用于探索故事和轻量步行连接。"
        )
    ]

    static let roadSystems: [RoadSystemDefinition] = [
        RoadSystemDefinition(
            kind: .starRoad,
            title: "普通星路",
            allowedTerrains: [.meadow, .crystal, .sand, .dust],
            connectsBuildings: true,
            note: "默认道路，用于基础城市网格。"
        ),
        RoadSystemDefinition(
            kind: .rainbowRoad,
            title: "彩虹路",
            allowedTerrains: [.meadow, .crystal, .forest, .dust],
            connectsBuildings: true,
            note: "主题道路，用于后期美化和区域连接。"
        ),
        RoadSystemDefinition(
            kind: .bridge,
            title: "桥梁",
            allowedTerrains: [.lake],
            connectsBuildings: true,
            note: "跨越泡泡湖的专用道路。"
        ),
        RoadSystemDefinition(
            kind: .tunnel,
            title: "隧道",
            allowedTerrains: [.mountain],
            connectsBuildings: true,
            note: "穿越云山的专用道路。"
        ),
        RoadSystemDefinition(
            kind: .walkway,
            title: "步行道",
            allowedTerrains: [.meadow, .forest, .sand, .ruins],
            connectsBuildings: true,
            note: "用于自然保护区和遗迹探索。"
        )
    ]

    static let buildingDefinitions: [BuildingConstructionDefinition] = [
        BuildingConstructionDefinition(
            building: .road,
            category: .publicService,
            footprint: .oneByOne,
            allowedOrientations: BuildingOrientation.allCases,
            supportedThemes: BuildingTheme.allCases,
            maintenanceStates: [.normal],
            recycleRefundRatio: 1
        ),
        BuildingConstructionDefinition(
            building: .bridge,
            category: .publicService,
            footprint: .oneByTwo,
            allowedOrientations: [.north, .east, .south, .west],
            supportedThemes: [.ocean, .space, .festival],
            maintenanceStates: BuildingMaintenanceState.allCases,
            recycleRefundRatio: 0.8
        ),
        BuildingConstructionDefinition(
            building: .house,
            category: .residential,
            footprint: .oneByOne,
            allowedOrientations: BuildingOrientation.allCases,
            supportedThemes: [.candy, .forest, .space, .festival],
            maintenanceStates: BuildingMaintenanceState.allCases,
            recycleRefundRatio: 0.75
        ),
        BuildingConstructionDefinition(
            building: .bakery,
            category: .shop,
            footprint: .oneByOne,
            allowedOrientations: BuildingOrientation.allCases,
            supportedThemes: [.candy, .festival, .mechanical],
            maintenanceStates: BuildingMaintenanceState.allCases,
            recycleRefundRatio: 0.75
        ),
        BuildingConstructionDefinition(
            building: .garden,
            category: .nature,
            footprint: .oneByOne,
            allowedOrientations: BuildingOrientation.allCases,
            supportedThemes: [.forest, .ocean, .festival],
            maintenanceStates: BuildingMaintenanceState.allCases,
            recycleRefundRatio: 0.85
        ),
        BuildingConstructionDefinition(
            building: .energyStation,
            category: .production,
            footprint: .oneByTwo,
            allowedOrientations: [.north, .east, .south, .west],
            supportedThemes: [.space, .mechanical],
            maintenanceStates: BuildingMaintenanceState.allCases,
            recycleRefundRatio: 0.7
        ),
        BuildingConstructionDefinition(
            building: .plaza,
            category: .entertainment,
            footprint: .twoByTwo,
            allowedOrientations: BuildingOrientation.allCases,
            supportedThemes: [.candy, .space, .festival],
            maintenanceStates: BuildingMaintenanceState.allCases,
            recycleRefundRatio: 0.7
        ),
        BuildingConstructionDefinition(
            building: .starlightPort,
            category: .wonder,
            footprint: .twoByTwo,
            allowedOrientations: [.north, .east, .south, .west],
            supportedThemes: [.space, .ocean, .mechanical],
            maintenanceStates: BuildingMaintenanceState.allCases,
            recycleRefundRatio: 0.65
        )
    ]

    static let decorations: [DecorationDefinition] = [
        DecorationDefinition(kind: .streetLamp, title: "星星路灯", supportedThemes: [.space, .festival]),
        DecorationDefinition(kind: .bench, title: "休息长椅", supportedThemes: [.forest, .ocean]),
        DecorationDefinition(kind: .flowerBed, title: "花坛", supportedThemes: [.candy, .forest]),
        DecorationDefinition(kind: .fountain, title: "喷泉", supportedThemes: [.ocean, .festival]),
        DecorationDefinition(kind: .balloon, title: "气球", supportedThemes: [.candy, .festival]),
        DecorationDefinition(kind: .flag, title: "小旗帜", supportedThemes: [.space, .mechanical])
    ]

    static let blueprintPolicy = BlueprintModePolicy(
        allowsBatchPlanning: true,
        requiresConfirmBeforeBuild: true,
        previewShowsCostAndConflicts: true,
        maxPlannedItemsForChildren: 12
    )

    static let roadCleanupHintPolicy = RoadCleanupHintPolicy(
        detectsDeadEnds: true,
        detectsDisconnectedBuildings: true,
        givesOneTapSuggestion: true
    )

    static let conflictDefinitions: [ConstructionConflictDefinition] = [
        ConstructionConflictDefinition(
            id: "occupied-tile",
            title: "地块已被使用",
            childFriendlyMessage: "这里已经有建筑了，可以换一个空地试试。",
            recoveryAction: "高亮最近的可用空地。"
        ),
        ConstructionConflictDefinition(
            id: "terrain-requires-special-road",
            title: "需要特殊道路",
            childFriendlyMessage: "这种地形要用桥梁或隧道才能连起来。",
            recoveryAction: "切换到合适的道路工具。"
        ),
        ConstructionConflictDefinition(
            id: "not-enough-resources",
            title: "资源不足",
            childFriendlyMessage: "还差一点资源，先完成一个小任务吧。",
            recoveryAction: "打开推荐任务。"
        )
    ]

    static func terrainRule(for terrain: TerrainKind) -> TerrainRuleDefinition? {
        terrainRules.first { $0.terrain == terrain }
    }
}

enum MonetizationCatalog {
    static let policy = MonetizationPolicy(
        chosenModels: [.paidApp, .nonConsumableThemePack, .storyExpansion],
        prohibitsPressureResourceSales: true,
        requiresParentGateForPurchases: true,
        requiresRestorePurchases: true,
        requiresRefundSupport: true,
        requiredComplianceGates: PurchaseGateKind.allCases
    )

    static let products: [MonetizationProduct] = [
        MonetizationProduct(
            id: "huluplanet-paid-app",
            title: "呼噜星球基础版",
            model: .paidApp,
            priceTier: "paid-app-tier-1",
            familySharingEligible: true,
            affectsBaseProgression: false,
            note: "一次性购买基础体验，主线建设和学习成长不再依赖额外付费。"
        ),
        MonetizationProduct(
            id: "theme-pack-starlight",
            title: "星光装饰包",
            model: .nonConsumableThemePack,
            priceTier: "non-consumable-tier-1",
            familySharingEligible: true,
            affectsBaseProgression: false,
            note: "只提供外观主题，不提供星星币、能量、爱心或材料。"
        ),
        MonetizationProduct(
            id: "story-expansion-cloud-harbor",
            title: "云港故事扩展",
            model: .storyExpansion,
            priceTier: "non-consumable-tier-2",
            familySharingEligible: true,
            affectsBaseProgression: false,
            note: "增加旁支故事和装饰任务，不阻挡基础城市建设。"
        )
    ]
}

enum EconomyCatalog {
    static let startingWallet = ResourceWallet(coins: 80, energy: 8, hearts: 0, materials: 0)
    static let recoverySupplyPolicy = RecoverySupplyPolicy(
        baseGrant: ResourceWallet(coins: 10, energy: 1),
        fallbackBuild: .road
    )
    static let dailyGift = ResourceFlow(
        id: "daily-gift",
        title: "每日补给",
        wallet: recoverySupplyPolicy.baseGrant,
        cadence: "每日",
        note: "帮助儿童在资源不足时继续建设。"
    )

    static let productionCycles: [BuildingProductionCycle] = [
        BuildingProductionCycle(
            building: .bakery,
            intervalSeconds: 15 * 60,
            reward: ResourceWallet(coins: 2),
            maxStoredCycles: 4
        ),
        BuildingProductionCycle(
            building: .garden,
            intervalSeconds: 20 * 60,
            reward: ResourceWallet(hearts: 1, materials: 1),
            maxStoredCycles: 3
        ),
        BuildingProductionCycle(
            building: .energyStation,
            intervalSeconds: 30 * 60,
            reward: ResourceWallet(energy: 1),
            maxStoredCycles: 3
        ),
        BuildingProductionCycle(
            building: .plaza,
            intervalSeconds: 45 * 60,
            reward: ResourceWallet(coins: 4, hearts: 1),
            maxStoredCycles: 2
        ),
        BuildingProductionCycle(
            building: .starlightPort,
            intervalSeconds: 60 * 60,
            reward: ResourceWallet(coins: 5, energy: 1, materials: 1),
            maxStoredCycles: 2
        )
    ]

    static let offlineEarningsPolicy = OfflineEarningsPolicy(
        maxElapsedSeconds: 8 * 60 * 60,
        maxReward: ResourceWallet(coins: 80, energy: 12, hearts: 24, materials: 12)
    )
    static let starterProtectionPolicy = StarterResourceProtectionPolicy()

    static var resourceSources: [ResourceFlow] {
        [dailyGift]
            + BuildingKind.allCases.compactMap { building in
                guard !building.reward.isEmpty else { return nil }
                return ResourceFlow(
                    id: "building-reward-\(building.id)",
                    title: "\(building.title) 建造奖励",
                    wallet: building.reward,
                    cadence: "建造完成",
                    note: "鼓励尝试不同建筑，不作为失败惩罚。"
                )
            }
            + [
                ResourceFlow(
                    id: "daily-task-materials",
                    title: "日常任务材料奖励",
                    wallet: ResourceWallet(materials: 1),
                    cadence: "任务完成",
                    note: "少量发放，用于后续升级和装饰制作。"
                ),
                ResourceFlow(
                    id: "building-production-cycles",
                    title: "建筑周期产出",
                    wallet: ResourceWallet(coins: 2, energy: 1, hearts: 1, materials: 1),
                    cadence: "建筑产出周期",
                    note: "轻量离线友好收益，单栋建筑有暂存上限。"
                ),
                ResourceFlow(
                    id: "quest-story-rewards",
                    title: "主线和亲子任务奖励",
                    wallet: ResourceWallet(coins: 16, energy: 2, hearts: 2),
                    cadence: "章节或协作任务完成",
                    note: "推动章节进展，不要求连续在线。"
                )
            ]
    }

    static var resourceSpends: [ResourceFlow] {
        BuildingKind.allCases.compactMap { building in
            guard !building.cost.isEmpty else { return nil }
            return ResourceFlow(
                id: "building-cost-\(building.id)",
                title: "\(building.title) 建造成本",
                wallet: building.cost,
                cadence: "建造时",
                note: "基础建造消耗，回收时只返还部分星星币。"
            )
        } + [
            ResourceFlow(
                id: "future-upgrade-materials",
                title: "建筑升级和装饰制作",
                wallet: ResourceWallet(coins: 8, materials: 2),
                cadence: "升级或制作时",
                note: "预留消耗位，避免材料长期只进不出。"
            )
        ]
    }

    static func productionReward(for tiles: [PlanetTile], elapsedSeconds: TimeInterval) -> ResourceWallet {
        guard elapsedSeconds > 0 else { return ResourceWallet() }

        return productionCycles.reduce(into: ResourceWallet()) { total, cycle in
            let completedCycles = Int(elapsedSeconds / cycle.intervalSeconds)
            let storedCycles = min(completedCycles, cycle.maxStoredCycles)
            guard storedCycles > 0 else { return }

            let buildingCount = tiles.filter { $0.building == cycle.building }.count
            guard buildingCount > 0 else { return }

            total.add(cycle.reward.multiplied(by: buildingCount * storedCycles))
        }
    }

    static func offlineProductionReward(for tiles: [PlanetTile], elapsedSeconds: TimeInterval) -> ResourceWallet {
        let cappedElapsedSeconds = offlineEarningsPolicy.cappedElapsedSeconds(from: elapsedSeconds)
        let reward = productionReward(for: tiles, elapsedSeconds: cappedElapsedSeconds)
        return reward.capped(at: offlineEarningsPolicy.maxReward)
    }

    static func starterResourceProtectionGrant(
        for wallet: ResourceWallet,
        cost: ResourceWallet,
        building: BuildingKind,
        tutorialStep: TutorialStep
    ) -> ResourceWallet {
        starterProtectionPolicy.grant(
            for: wallet,
            cost: cost,
            building: building,
            tutorialStep: tutorialStep
        )
    }

    static func recoverySupply(for wallet: ResourceWallet) -> ResourceWallet {
        recoverySupplyPolicy.supply(for: wallet)
    }

    static func canRecoverFromDepletedWallet(_ wallet: ResourceWallet) -> Bool {
        recoverySupplyPolicy.canRecover(wallet)
    }
}

enum SaveSlot: String, CaseIterable, Identifiable, Codable {
    case slotOne
    case slotTwo
    case slotThree

    var id: String { rawValue }

    var title: String {
        switch self {
        case .slotOne: "星球 A"
        case .slotTwo: "星球 B"
        case .slotThree: "星球 C"
        }
    }

    var fileSuffix: String {
        switch self {
        case .slotOne: "slot-a"
        case .slotTwo: "slot-b"
        case .slotThree: "slot-c"
        }
    }
}

struct SaveSlotSummary: Identifiable, Equatable {
    let slot: SaveSlot
    let savedAt: Date?
    let buildingCount: Int
    let completedQuestCount: Int

    var id: String { slot.id }
    var hasSave: Bool { savedAt != nil }
}

struct PlanetTile: Identifiable, Codable {
    let coordinate: PlanetCoordinate
    var terrain: TerrainKind
    var building: BuildingKind?
    var isUnlocked: Bool

    var id: String { coordinate.id }
}

enum TutorialStep: String, Codable {
    case buildFirstRoad
    case buildFirstHouse
    case completed

    var title: String {
        switch self {
        case .buildFirstRoad: "第一步：铺一条星路"
        case .buildFirstHouse: "第二步：建一座小房子"
        case .completed: "新手引导已完成"
        }
    }

    var instruction: String {
        switch self {
        case .buildFirstRoad: "选择星路，在星球广场右侧的高亮地块铺路。"
        case .buildFirstHouse: "选择小房子，在星路旁边的高亮地块邀请居民入住。"
        case .completed: "你已经完成了第一条路和第一座房子，可以继续自由建设。"
        }
    }
}

enum ChapterOneStoryStep: String, Codable {
    case landing
    case buildFirstRoad
    case inviteFirstResident
    case completed

    var title: String {
        switch self {
        case .landing: "第 1 章：降落呼噜星球"
        case .buildFirstRoad: "铺出第一条星路"
        case .inviteFirstResident: "邀请第一位居民"
        case .completed: "第 1 章完成"
        }
    }

    var narrative: String {
        switch self {
        case .landing:
            "小飞船降落在一颗安静的星球上。星球广场亮了一下，好像在邀请你开始建设。"
        case .buildFirstRoad:
            "广场需要一条星路连接营地。铺好第一段路，呼噜居民就能找到方向。"
        case .inviteFirstResident:
            "星路已经亮起来了。现在建一座小房子，让第一位呼噜居民安心住下。"
        case .completed:
            "第一条路和第一座房子都完成了。呼噜星球有了城市的第一束灯光。"
        }
    }

    var objective: String {
        switch self {
        case .landing: "查看星球广场，准备开始建设。"
        case .buildFirstRoad: "在广场右侧铺一格星路。"
        case .inviteFirstResident: "在星路旁建一座小房子。"
        case .completed: "继续自由建设，准备下一章。"
        }
    }
}

enum ChapterTwoStoryStep: String, Codable {
    case locked
    case buildEnergyStation
    case completed

    var title: String {
        switch self {
        case .locked: "第 2 章：等待开启"
        case .buildEnergyStation: "第 2 章：点亮星球广场"
        case .completed: "第 2 章完成"
        }
    }

    var narrative: String {
        switch self {
        case .locked:
            "先完成第 1 章，让呼噜星球有第一条路和第一座房子。"
        case .buildEnergyStation:
            "夜晚快到了，星球广场需要稳定的能量光。建一座能量站，让广场重新亮起来。"
        case .completed:
            "能量站开始工作，星球广场亮起温暖的光，居民晚上也能找到回家的路。"
        }
    }

    var objective: String {
        switch self {
        case .locked: "完成第 1 章。"
        case .buildEnergyStation: "建造一座能量站。"
        case .completed: "继续建设，准备第一条商业街。"
        }
    }
}

enum ChapterThreeStoryStep: String, Codable {
    case locked
    case buildMarketRoad
    case buildBakery
    case completed

    var title: String {
        switch self {
        case .locked: "第 3 章：等待开启"
        case .buildMarketRoad: "第 3 章：第一条商业街"
        case .buildBakery: "商业街第一家店"
        case .completed: "第 3 章完成"
        }
    }

    var narrative: String {
        switch self {
        case .locked:
            "先点亮星球广场，让居民晚上也能安全来到城市中心。"
        case .buildMarketRoad:
            "广场亮起来后，居民想要一条热闹的商业街。先从广场左侧铺出新的星路。"
        case .buildBakery:
            "商业街有了入口。现在建一间面包店，让居民可以买到香喷喷的星星面包。"
        case .completed:
            "第一间面包店开张了，商业街飘出甜甜的香味，呼噜星球更像一座小城市了。"
        }
    }

    var objective: String {
        switch self {
        case .locked: "完成第 2 章。"
        case .buildMarketRoad: "在广场左侧铺一格星路。"
        case .buildBakery: "在商业街旁建造一间面包店。"
        case .completed: "继续建设，准备修复泡泡湖桥梁。"
        }
    }
}

enum ChapterFourStoryStep: String, Codable {
    case locked
    case buildBubbleBridge
    case completed

    var title: String {
        switch self {
        case .locked: "第 4 章：等待开启"
        case .buildBubbleBridge: "第 4 章：修复泡泡湖桥梁"
        case .completed: "第 4 章完成"
        }
    }

    var narrative: String {
        switch self {
        case .locked:
            "先让第一条商业街开张，居民才会带来泡泡湖另一边的消息。"
        case .buildBubbleBridge:
            "泡泡湖边有一座断开的旧桥。修好它，居民就能安全靠近湖边，继续探索更远的地方。"
        case .completed:
            "泡泡桥重新连上了湖面两岸，湖水闪着柔和的光，新的探索路线出现了。"
        }
    }

    var objective: String {
        switch self {
        case .locked: "完成第 3 章。"
        case .buildBubbleBridge: "在泡泡湖上建造一座泡泡桥。"
        case .completed: "继续建设，准备发现彩虹森林。"
        }
    }
}

enum ChapterFiveStoryStep: String, Codable {
    case locked
    case inspectRainbowForest
    case completed

    var title: String {
        switch self {
        case .locked: "第 5 章：等待开启"
        case .inspectRainbowForest: "第 5 章：发现彩虹森林"
        case .completed: "第 5 章完成"
        }
    }

    var narrative: String {
        switch self {
        case .locked:
            "先修复泡泡湖桥梁，才能安全走到星球边缘的新区域。"
        case .inspectRainbowForest:
            "泡泡桥修好后，远处出现了一片发着彩色光的森林。靠近入口，看看那里藏着什么。"
        case .completed:
            "彩虹森林被发现了。这里需要温柔保护，也会给呼噜星球带来新的自然故事。"
        }
    }

    var objective: String {
        switch self {
        case .locked: "完成第 4 章。"
        case .inspectRainbowForest: "查看彩虹森林入口。"
        case .completed: "继续建设，准备星光港口。"
        }
    }
}

enum ChapterSixStoryStep: String, Codable {
    case locked
    case buildStarlightPort
    case completed

    var title: String {
        switch self {
        case .locked: "第 6 章：等待开启"
        case .buildStarlightPort: "第 6 章：建设星光港口"
        case .completed: "第 6 章完成"
        }
    }

    var narrative: String {
        switch self {
        case .locked:
            "先发现彩虹森林，居民才会找到通往星砂海岸的安全路线。"
        case .buildStarlightPort:
            "彩虹森林的尽头有一片闪闪发光的海岸。建起星光港口，飞船补给就能更稳定地抵达。"
        case .completed:
            "星光港口亮起灯塔，呼噜星球有了新的补给入口，也准备好迎接更大的城市计划。"
        }
    }

    var objective: String {
        switch self {
        case .locked: "完成第 5 章。"
        case .buildStarlightPort: "在星砂海岸建造星光港口。"
        case .completed: "继续扩建城市，准备更多区域和任务。"
        }
    }
}

struct CitySnapshot: Codable {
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
    var tutorialStep: TutorialStep
    var chapterOneStoryStep: ChapterOneStoryStep
    var chapterTwoStoryStep: ChapterTwoStoryStep
    var chapterThreeStoryStep: ChapterThreeStoryStep
    var chapterFourStoryStep: ChapterFourStoryStep
    var chapterFiveStoryStep: ChapterFiveStoryStep
    var chapterSixStoryStep: ChapterSixStoryStep
    var message: String

    enum CodingKeys: String, CodingKey {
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
        buildingUpgrades: [BuildingUpgradeState],
        unlockedRegions: Set<RegionKind>,
        claimedThemeCollectionIDs: Set<String>,
        wallet: ResourceWallet,
        quests: [Quest],
        dailyTasks: [DailyTask],
        dailyTaskDateKey: String,
        weeklyTasks: [WeeklyTask],
        weeklyTaskWeekKey: String,
        residents: [Resident],
        selectedTool: BuildTool,
        selectedCoordinate: PlanetCoordinate?,
        tutorialStep: TutorialStep,
        chapterOneStoryStep: ChapterOneStoryStep,
        chapterTwoStoryStep: ChapterTwoStoryStep,
        chapterThreeStoryStep: ChapterThreeStoryStep,
        chapterFourStoryStep: ChapterFourStoryStep,
        chapterFiveStoryStep: ChapterFiveStoryStep,
        chapterSixStoryStep: ChapterSixStoryStep,
        message: String
    ) {
        self.tiles = tiles
        self.buildingUpgrades = buildingUpgrades
        self.unlockedRegions = unlockedRegions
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

enum QuestRequirement: Equatable, Codable {
    case build(BuildingKind, count: Int)
    case connect(BuildingKind)
    case collectHearts(Int)
}

struct Quest: Identifiable, Equatable, Codable {
    let id: String
    let title: String
    let requirement: QuestRequirement
    let reward: ResourceWallet
    var isCompleted: Bool = false
}

struct DailyTask: Identifiable, Equatable, Codable {
    let id: String
    let title: String
    let requirement: QuestRequirement
    let reward: ResourceWallet
    var isCompleted: Bool = false
}

struct WeeklyTask: Identifiable, Equatable, Codable {
    let id: String
    let themeTitle: String
    let title: String
    let requirement: QuestRequirement
    let reward: ResourceWallet
    var isCompleted: Bool = false
}

struct ParentCoopTask: Identifiable, Equatable, Codable {
    let id: String
    let title: String
    let prompt: String
    let requirement: QuestRequirement
    let reward: ResourceWallet
    var isReadyForParent: Bool = false
    var isCompleted: Bool = false
}

struct Resident: Identifiable, Equatable, Codable {
    let id: UUID
    var name: String
    var favoritePlace: BuildingKind
    var happiness: Int

    init(name: String, favoritePlace: BuildingKind, happiness: Int) {
        self.id = UUID()
        self.name = name
        self.favoritePlace = favoritePlace
        self.happiness = happiness
    }
}

enum ResidentSpecies: String, CaseIterable, Codable {
    case hulu
    case bubble
    case starCrafter
    case jellyTraveler
}

enum ResidentRole: String, CaseIterable, Codable {
    case student
    case gardener
    case baker
    case builder
    case explorer
    case artist
}

enum ResidentScheduleActivity: String, CaseIterable, Codable {
    case wakeUp
    case school
    case shopping
    case play
    case returnHome
}

enum ResidentMoodState: String, CaseIterable, Codable {
    case happy
    case waiting
    case needsHelp
    case lost
    case crowded
}

enum LearningDomain: String, CaseIterable, Codable {
    case spatialPlanning
    case earlyMath
    case logicReasoning
    case emotionalAwareness
    case environmentalCare
    case creativeExpression
}

enum AgeBand: String, CaseIterable, Codable {
    case ageFiveToSix
    case ageSevenToEight
    case ageNine
}

enum MiniGameKind: String, CaseIterable, Codable {
    case roadPuzzle
    case shopFindItem
    case gardenPlanting
    case energyPairing
    case residentHelper
    case spaceshipSupply
    case lakeCleanup
    case rainbowBridge
}

enum ContentPackKind: String, CaseIterable, Codable {
    case building
    case quest
    case resident
    case region
    case miniGame
    case localization
    case asset
    case seasonalEvent
}

struct ResidentSpeciesDefinition: Equatable, Identifiable {
    let species: ResidentSpecies
    let title: String
    let note: String

    var id: ResidentSpecies { species }
}

struct ResidentProfileDefinition: Equatable, Identifiable {
    let id: String
    let displayName: String
    let species: ResidentSpecies
    let role: ResidentRole
    let likes: [BuildingKind]
    let homePreference: BuildingKind
    let startingHappiness: Int
}

struct ResidentScheduleDefinition: Equatable, Identifiable {
    let activity: ResidentScheduleActivity
    let title: String
    let preferredBuildings: [BuildingKind]
    let timeWindow: String

    var id: ResidentScheduleActivity { activity }
}

struct ResidentWishDefinition: Equatable, Identifiable {
    let id: String
    let title: String
    let relatedBuildings: [BuildingKind]
    let childFriendlyPrompt: String
}

struct ResidentBubbleDefinition: Equatable, Identifiable {
    let mood: ResidentMoodState
    let message: String
    let recoveryHint: String

    var id: ResidentMoodState { mood }
}

struct ResidentOutfitDefinition: Equatable, Identifiable {
    let id: String
    let title: String
    let unlockSource: String
}

struct ResidentInvitationPolicy: Equatable {
    let requiresHousingCapacity: Bool
    let noFailureRemoval: Bool
    let maxNewResidentsPerSession: Int
}

struct CityVitalityPolicy: Equatable {
    let neverRemoveResidentsForFailure: Bool
    let popularityInputs: [String]
    let happinessInputs: [String]
    let congestionHint: String
    let lostHint: String
}

struct LearningObjectiveDefinition: Equatable, Identifiable {
    let domain: LearningDomain
    let gameplayCarriers: [String]
    let parentReportSignal: String
    let ageBands: [AgeBand]
    let avoidsWorksheetPattern: Bool

    var id: LearningDomain { domain }
}

struct AgeDifficultyProfile: Equatable, Identifiable {
    let ageBand: AgeBand
    let mapComplexity: String
    let resourceBudgeting: String
    let questGuidance: String
    let readingSupport: String

    var id: AgeBand { ageBand }
}

struct ParentGrowthReportDefinition: Equatable {
    let sections: [LearningDomain]
    let updateCadence: String
    let childSafeLanguage: String
}

struct MiniGameDefinition: Equatable, Identifiable {
    let kind: MiniGameKind
    let title: String
    let coreAction: String
    let unlockRequirement: String
    let mainCityIntegration: String
    let reward: ResourceWallet
    let isSkippable: Bool
    let learningDomain: LearningDomain

    var id: MiniGameKind { kind }
}

struct MiniGameRewardPolicy: Equatable {
    let rewardsUseMainCityWallet: Bool
    let grantsProgressWithoutBlockingStory: Bool
    let maxRewardValuePerAttempt: Int
    let skipMessage: String
}

struct ContentDefinition: Equatable, Identifiable {
    let kind: ContentPackKind
    let sourcePath: String
    let requiredFields: [String]
    let validationRule: String

    var id: ContentPackKind { kind }
}

struct ContentPackVersion: Equatable {
    let schemaVersion: Int
    let contentVersion: String
    let minimumAppVersion: String
}

struct AssetNamingRule: Equatable, Identifiable {
    let category: String
    let pattern: String
    let example: String

    var id: String { category }
}

struct ContentQualityChecklist: Equatable {
    let requiresChildSafetyReview: Bool
    let requiresLocalizationReview: Bool
    let requiresOfflineFallback: Bool
    let requiredChecks: [String]
}

enum ResidentLifeCatalog {
    static let speciesDefinitions: [ResidentSpeciesDefinition] = [
        ResidentSpeciesDefinition(species: .hulu, title: "呼噜族", note: "喜欢安静住所和广场。"),
        ResidentSpeciesDefinition(species: .bubble, title: "泡泡族", note: "喜欢湖边、桥梁和花园。"),
        ResidentSpeciesDefinition(species: .starCrafter, title: "星星工匠", note: "喜欢建造、能量和道路。"),
        ResidentSpeciesDefinition(species: .jellyTraveler, title: "果冻旅客", note: "喜欢港口、商店和探索。")
    ]

    static let residentProfiles: [ResidentProfileDefinition] = [
        ResidentProfileDefinition(
            id: "hulu-momo",
            displayName: "沫沫",
            species: .hulu,
            role: .student,
            likes: [.house, .plaza],
            homePreference: .house,
            startingHappiness: 72
        ),
        ResidentProfileDefinition(
            id: "hulu-lulu",
            displayName: "噜噜",
            species: .hulu,
            role: .artist,
            likes: [.garden, .plaza],
            homePreference: .house,
            startingHappiness: 70
        ),
        ResidentProfileDefinition(
            id: "bubble-nana",
            displayName: "娜娜",
            species: .bubble,
            role: .gardener,
            likes: [.garden, .bridge],
            homePreference: .house,
            startingHappiness: 74
        ),
        ResidentProfileDefinition(
            id: "bubble-bobo",
            displayName: "波波",
            species: .bubble,
            role: .explorer,
            likes: [.bridge, .starlightPort],
            homePreference: .house,
            startingHappiness: 68
        ),
        ResidentProfileDefinition(
            id: "crafter-tata",
            displayName: "塔塔",
            species: .starCrafter,
            role: .builder,
            likes: [.road, .energyStation],
            homePreference: .house,
            startingHappiness: 76
        ),
        ResidentProfileDefinition(
            id: "crafter-mimi",
            displayName: "米米",
            species: .starCrafter,
            role: .artist,
            likes: [.plaza, .energyStation],
            homePreference: .house,
            startingHappiness: 73
        ),
        ResidentProfileDefinition(
            id: "jelly-kiki",
            displayName: "奇奇",
            species: .jellyTraveler,
            role: .baker,
            likes: [.bakery, .starlightPort],
            homePreference: .house,
            startingHappiness: 71
        ),
        ResidentProfileDefinition(
            id: "jelly-yoyo",
            displayName: "悠悠",
            species: .jellyTraveler,
            role: .explorer,
            likes: [.starlightPort, .garden],
            homePreference: .house,
            startingHappiness: 69
        )
    ]

    static let schedules: [ResidentScheduleDefinition] = [
        ResidentScheduleDefinition(
            activity: .wakeUp,
            title: "起床",
            preferredBuildings: [.house],
            timeWindow: "morning"
        ),
        ResidentScheduleDefinition(
            activity: .school,
            title: "学习",
            preferredBuildings: [.plaza, .garden],
            timeWindow: "late-morning"
        ),
        ResidentScheduleDefinition(
            activity: .shopping,
            title: "购物",
            preferredBuildings: [.bakery],
            timeWindow: "afternoon"
        ),
        ResidentScheduleDefinition(
            activity: .play,
            title: "玩耍",
            preferredBuildings: [.garden, .plaza],
            timeWindow: "evening"
        ),
        ResidentScheduleDefinition(
            activity: .returnHome,
            title: "回家",
            preferredBuildings: [.house],
            timeWindow: "night"
        )
    ]

    static let wishes: [ResidentWishDefinition] = [
        ResidentWishDefinition(
            id: "wish-connect-home",
            title: "想走到家门口",
            relatedBuildings: [.road, .house],
            childFriendlyPrompt: "帮居民把星路接到小房子旁边。"
        ),
        ResidentWishDefinition(
            id: "wish-visit-bakery",
            title: "想去面包店",
            relatedBuildings: [.road, .bakery],
            childFriendlyPrompt: "修一条安全的路，让居民买到星星面包。"
        )
    ]

    static let bubbles: [ResidentBubbleDefinition] = [
        ResidentBubbleDefinition(mood: .happy, message: "这里真舒服。", recoveryHint: "继续保持道路连通。"),
        ResidentBubbleDefinition(mood: .waiting, message: "我等一下再出发。", recoveryHint: "检查附近有没有目标建筑。"),
        ResidentBubbleDefinition(mood: .needsHelp, message: "我需要一点帮助。", recoveryHint: "打开居民愿望看看下一步。"),
        ResidentBubbleDefinition(mood: .lost, message: "我找不到路了。", recoveryHint: "多铺一条路，居民没有离开。"),
        ResidentBubbleDefinition(mood: .crowded, message: "这里有点挤。", recoveryHint: "多铺一条路，分散人流。")
    ]

    static let outfits: [ResidentOutfitDefinition] = [
        ResidentOutfitDefinition(id: "raincoat", title: "泡泡雨衣", unlockSource: "泡泡湖故事"),
        ResidentOutfitDefinition(id: "star-apron", title: "星星围裙", unlockSource: "面包店任务"),
        ResidentOutfitDefinition(id: "garden-hat", title: "花园帽", unlockSource: "主题收集")
    ]

    static let invitationPolicy = ResidentInvitationPolicy(
        requiresHousingCapacity: true,
        noFailureRemoval: true,
        maxNewResidentsPerSession: 2
    )

    static let vitalityPolicy = CityVitalityPolicy(
        neverRemoveResidentsForFailure: true,
        popularityInputs: ["建筑数量", "道路连通", "主题收集", "居民邀请"],
        happinessInputs: ["住房容量", "喜欢的建筑", "愿望完成", "拥堵问题解决"],
        congestionHint: "多铺一条路，居民会更容易到达目的地。",
        lostHint: "居民没有离开，只是在等你帮忙接上道路。"
    )

    static func profile(for id: String) -> ResidentProfileDefinition? {
        residentProfiles.first { $0.id == id }
    }
}

enum LearningCatalog {
    static let objectives: [LearningObjectiveDefinition] = [
        LearningObjectiveDefinition(
            domain: .spatialPlanning,
            gameplayCarriers: ["道路连接", "区域布局", "建筑摆放"],
            parentReportSignal: "能尝试让道路接到目标建筑。",
            ageBands: AgeBand.allCases,
            avoidsWorksheetPattern: true
        ),
        LearningObjectiveDefinition(
            domain: .earlyMath,
            gameplayCarriers: ["资源预算", "建筑成本比较", "奖励加减"],
            parentReportSignal: "能比较建造成本并选择可支付目标。",
            ageBands: AgeBand.allCases,
            avoidsWorksheetPattern: true
        ),
        LearningObjectiveDefinition(
            domain: .logicReasoning,
            gameplayCarriers: ["任务条件匹配", "路径连通", "需求判断"],
            parentReportSignal: "能根据任务条件判断下一步行动。",
            ageBands: AgeBand.allCases,
            avoidsWorksheetPattern: true
        ),
        LearningObjectiveDefinition(
            domain: .emotionalAwareness,
            gameplayCarriers: ["居民开心状态", "等待提示", "需要帮助气泡"],
            parentReportSignal: "能识别居民状态并选择帮助方式。",
            ageBands: AgeBand.allCases,
            avoidsWorksheetPattern: true
        ),
        LearningObjectiveDefinition(
            domain: .environmentalCare,
            gameplayCarriers: ["泡泡湖清洁", "森林保护", "花园照料"],
            parentReportSignal: "能理解自然区域需要保护和照料。",
            ageBands: AgeBand.allCases,
            avoidsWorksheetPattern: true
        ),
        LearningObjectiveDefinition(
            domain: .creativeExpression,
            gameplayCarriers: ["主题搭配", "装饰摆放", "城市命名"],
            parentReportSignal: "能用主题和装饰表达自己的城市想法。",
            ageBands: AgeBand.allCases,
            avoidsWorksheetPattern: true
        )
    ]

    static let ageProfiles: [AgeDifficultyProfile] = [
        AgeDifficultyProfile(
            ageBand: .ageFiveToSix,
            mapComplexity: "10x10 guided layout",
            resourceBudgeting: "single-cost comparison",
            questGuidance: "icon-first prompts",
            readingSupport: "low reading mode default"
        ),
        AgeDifficultyProfile(
            ageBand: .ageSevenToEight,
            mapComplexity: "20x20 regional layout",
            resourceBudgeting: "two-resource planning",
            questGuidance: "short sentence prompts",
            readingSupport: "mixed icon and text"
        ),
        AgeDifficultyProfile(
            ageBand: .ageNine,
            mapComplexity: "40x40 long-term layout",
            resourceBudgeting: "multi-step budget planning",
            questGuidance: "goal list with optional hints",
            readingSupport: "full text with glossary hints"
        )
    ]

    static let parentReport = ParentGrowthReportDefinition(
        sections: LearningDomain.allCases,
        updateCadence: "Local weekly summary generated on device",
        childSafeLanguage: "positive observations only, never grades children or ranks them"
    )
}

enum MiniGameCatalog {
    static let definitions: [MiniGameDefinition] = [
        MiniGameDefinition(
            kind: .roadPuzzle,
            title: "修路拼图",
            coreAction: "旋转道路片连接两端",
            unlockRequirement: "完成第一条星路",
            mainCityIntegration: "奖励用于继续铺路",
            reward: ResourceWallet(coins: 4),
            isSkippable: true,
            learningDomain: .spatialPlanning
        ),
        MiniGameDefinition(
            kind: .shopFindItem,
            title: "商店找物",
            coreAction: "按顾客需求选择商品",
            unlockRequirement: "建造面包店",
            mainCityIntegration: "帮助商店完成居民愿望",
            reward: ResourceWallet(coins: 5, hearts: 1),
            isSkippable: true,
            learningDomain: .logicReasoning
        ),
        MiniGameDefinition(
            kind: .gardenPlanting,
            title: "花园种植",
            coreAction: "播种、浇水、收获",
            unlockRequirement: "建造花园",
            mainCityIntegration: "奖励花园照料材料",
            reward: ResourceWallet(hearts: 2, materials: 1),
            isSkippable: true,
            learningDomain: .environmentalCare
        ),
        MiniGameDefinition(
            kind: .energyPairing,
            title: "能量站配对",
            coreAction: "颜色和形状匹配",
            unlockRequirement: "建造能量站",
            mainCityIntegration: "补充城市能量",
            reward: ResourceWallet(energy: 2),
            isSkippable: true,
            learningDomain: .earlyMath
        ),
        MiniGameDefinition(
            kind: .residentHelper,
            title: "居民帮忙",
            coreAction: "选择合适回应或建筑",
            unlockRequirement: "邀请第一位居民",
            mainCityIntegration: "完成居民愿望",
            reward: ResourceWallet(hearts: 2),
            isSkippable: true,
            learningDomain: .emotionalAwareness
        ),
        MiniGameDefinition(
            kind: .spaceshipSupply,
            title: "飞船补给",
            coreAction: "接住资源箱",
            unlockRequirement: "资源低于恢复阈值",
            mainCityIntegration: "防止城市卡死",
            reward: ResourceWallet(coins: 6, energy: 2),
            isSkippable: true,
            learningDomain: .earlyMath
        ),
        MiniGameDefinition(
            kind: .lakeCleanup,
            title: "泡泡湖清洁",
            coreAction: "点击漂浮垃圾",
            unlockRequirement: "发现泡泡湖",
            mainCityIntegration: "改善湖边区域",
            reward: ResourceWallet(hearts: 3, materials: 1),
            isSkippable: true,
            learningDomain: .environmentalCare
        ),
        MiniGameDefinition(
            kind: .rainbowBridge,
            title: "彩虹桥建造",
            coreAction: "按顺序排列颜色",
            unlockRequirement: "发现彩虹森林",
            mainCityIntegration: "帮助桥梁和探索路线",
            reward: ResourceWallet(coins: 4, hearts: 2),
            isSkippable: true,
            learningDomain: .logicReasoning
        )
    ]

    static let rewardPolicy = MiniGameRewardPolicy(
        rewardsUseMainCityWallet: true,
        grantsProgressWithoutBlockingStory: true,
        maxRewardValuePerAttempt: 14,
        skipMessage: "可以先跳过，城市还会继续成长。"
    )

    static func definition(for kind: MiniGameKind) -> MiniGameDefinition? {
        definitions.first { $0.kind == kind }
    }
}

enum ContentPipelineCatalog {
    static let definitions: [ContentDefinition] = [
        ContentDefinition(
            kind: .building,
            sourcePath: "Content/buildings.json",
            requiredFields: ["id", "category", "footprint", "cost", "reward", "assetKey"],
            validationRule: "schema-validation plus save-compatibility-review"
        ),
        ContentDefinition(
            kind: .quest,
            sourcePath: "Content/quests.json",
            requiredFields: ["id", "chapter", "conditions", "reward", "copyKey"],
            validationRule: "conditions must map to local strings and offline rewards"
        ),
        ContentDefinition(
            kind: .resident,
            sourcePath: "Content/residents.json",
            requiredFields: ["id", "species", "role", "likes", "assetKey"],
            validationRule: "resident records must avoid personal-data fields"
        ),
        ContentDefinition(
            kind: .region,
            sourcePath: "Content/regions.json",
            requiredFields: ["id", "terrain", "unlockCondition", "musicKey"],
            validationRule: "unlock conditions must keep saved cities valid"
        ),
        ContentDefinition(
            kind: .miniGame,
            sourcePath: "Content/minigames.json",
            requiredFields: ["id", "learningDomain", "reward", "isSkippable"],
            validationRule: "minigames must remain skippable and non-blocking"
        ),
        ContentDefinition(
            kind: .localization,
            sourcePath: "docs/localization/string-catalog.tsv",
            requiredFields: ["key", "scope", "parent_gate_required", "zh-Hans", "en"],
            validationRule: "Scripts/check-localization.sh"
        ),
        ContentDefinition(
            kind: .asset,
            sourcePath: "Content/assets.json",
            requiredFields: ["assetKey", "category", "filename", "license"],
            validationRule: "assetNamingRules and child-safety-review"
        ),
        ContentDefinition(
            kind: .seasonalEvent,
            sourcePath: "Content/seasonal-events.json",
            requiredFields: ["id", "timeWindow", "tasks", "themeAssets", "fallbackPolicy"],
            validationRule: "seasonal events must be safe when disabled"
        )
    ]

    static let version = ContentPackVersion(
        schemaVersion: 1,
        contentVersion: "2026.06.launch",
        minimumAppVersion: "1.0.0"
    )

    static let assetNamingRules: [AssetNamingRule] = [
        AssetNamingRule(
            category: "Building",
            pattern: "HuluBuilding_<theme>_<name>_<size>",
            example: "HuluBuilding_space_house_1x1"
        ),
        AssetNamingRule(
            category: "Resident",
            pattern: "HuluResident_<species>_<role>_<variant>",
            example: "HuluResident_hulu_student_a"
        ),
        AssetNamingRule(
            category: "Audio",
            pattern: "HuluAudio_<scene>_<cue>",
            example: "HuluAudio_city_build"
        ),
        AssetNamingRule(
            category: "MiniGame",
            pattern: "HuluMiniGame_<kind>_<asset>",
            example: "HuluMiniGame_roadPuzzle_tile"
        )
    ]

    static let qualityChecklist = ContentQualityChecklist(
        requiresChildSafetyReview: true,
        requiresLocalizationReview: true,
        requiresOfflineFallback: true,
        requiredChecks: [
            "schema-validation",
            "child-safety-review",
            "localization-review",
            "offline-fallback-review",
            "save-compatibility-review"
        ]
    )
}

enum BuildTool: String, CaseIterable, Identifiable, Codable {
    case inspect
    case move
    case road
    case bridge
    case house
    case bakery
    case garden
    case energyStation
    case plaza
    case starlightPort
    case erase

    var id: String { rawValue }

    var title: String {
        switch self {
        case .inspect: "查看"
        case .move: "移动"
        case .road: BuildingKind.road.title
        case .bridge: BuildingKind.bridge.title
        case .house: BuildingKind.house.title
        case .bakery: BuildingKind.bakery.title
        case .garden: BuildingKind.garden.title
        case .energyStation: BuildingKind.energyStation.title
        case .plaza: BuildingKind.plaza.title
        case .starlightPort: BuildingKind.starlightPort.title
        case .erase: "回收"
        }
    }

    var symbol: String {
        switch self {
        case .inspect: "magnifyingglass"
        case .move: "arrow.up.and.down.and.arrow.left.and.right"
        case .erase: "trash"
        case .road: BuildingKind.road.symbol
        case .bridge: BuildingKind.bridge.symbol
        case .house: BuildingKind.house.symbol
        case .bakery: BuildingKind.bakery.symbol
        case .garden: BuildingKind.garden.symbol
        case .energyStation: BuildingKind.energyStation.symbol
        case .plaza: BuildingKind.plaza.symbol
        case .starlightPort: BuildingKind.starlightPort.symbol
        }
    }

    var accessibilityHint: String {
        switch self {
        case .inspect:
            return "点地图地块查看地形和建筑。"
        case .move:
            return "先点一个可移动建筑，再点目标空地。"
        case .erase:
            return "点一个建筑后需要再次确认回收。"
        case .road, .bridge, .house, .bakery, .garden, .energyStation, .plaza, .starlightPort:
            guard let buildingKind else { return "" }
            return "选择后点可用地块建造\(buildingKind.title)。"
        }
    }

    var buildingKind: BuildingKind? {
        switch self {
        case .inspect, .move, .erase: nil
        case .road: .road
        case .bridge: .bridge
        case .house: .house
        case .bakery: .bakery
        case .garden: .garden
        case .energyStation: .energyStation
        case .plaza: .plaza
        case .starlightPort: .starlightPort
        }
    }
}

struct CitySummary {
    var roads: Int
    var houses: Int
    var shops: Int
    var gardens: Int
    var connectedBuildings: Int
}

enum TilePlacementState {
    case neutral
    case valid
    case invalid
    case source

    var accessibilityTitle: String {
        switch self {
        case .neutral: "普通地块"
        case .valid: "可以放置"
        case .invalid: "不能放置"
        case .source: "正在移动的建筑"
        }
    }
}
