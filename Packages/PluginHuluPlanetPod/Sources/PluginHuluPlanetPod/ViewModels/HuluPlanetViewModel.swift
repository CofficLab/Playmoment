import Foundation

enum AppStoreScreenshotScenario: String, CaseIterable {
    case macosFirstLaunch = "macos-01-first-launch"
    case macosTutorialRoad = "macos-02-tutorial-road"
    case macosDevelopedCity = "macos-03-developed-city"
    case macosTaskPanel = "macos-04-task-panel"

    static let launchArgumentName = "--huluplanet-screenshot-scene"

    static var requested: AppStoreScreenshotScenario? {
        let arguments = ProcessInfo.processInfo.arguments
        if let flagIndex = arguments.firstIndex(of: launchArgumentName) {
            let valueIndex = arguments.index(after: flagIndex)
            guard arguments.indices.contains(valueIndex) else { return nil }
            return AppStoreScreenshotScenario(rawValue: arguments[valueIndex])
        }

        if let environmentValue = ProcessInfo.processInfo.environment["HULUPLANET_SCREENSHOT_SCENE"] {
            return AppStoreScreenshotScenario(rawValue: environmentValue)
        }

        return nil
    }
}

@MainActor
final class HuluPlanetViewModel: ObservableObject {
    @Published private(set) var tiles: [PlanetTile]
    @Published private(set) var buildingUpgrades: [BuildingUpgradeState]
    @Published private(set) var unlockedRegions: Set<RegionKind>
    @Published private(set) var claimedThemeCollectionIDs: Set<String>
    @Published private(set) var wallet: ResourceWallet
    @Published private(set) var quests: [Quest]
    @Published private(set) var dailyTasks: [DailyTask]
    @Published private(set) var dailyTaskDateKey: String
    @Published private(set) var weeklyTasks: [WeeklyTask]
    @Published private(set) var weeklyTaskWeekKey: String
    @Published private(set) var residents: [Resident]
    @Published var selectedTool: BuildTool = .road
    @Published var selectedCoordinate: PlanetCoordinate?
    @Published private(set) var movingBuilding: BuildingKind?
    @Published private(set) var movingFromCoordinate: PlanetCoordinate?
    @Published private(set) var undoStack: [CitySnapshot]
    @Published private(set) var tutorialStep: TutorialStep
    @Published private(set) var chapterOneStoryStep: ChapterOneStoryStep
    @Published private(set) var chapterTwoStoryStep: ChapterTwoStoryStep
    @Published private(set) var chapterThreeStoryStep: ChapterThreeStoryStep
    @Published private(set) var chapterFourStoryStep: ChapterFourStoryStep
    @Published private(set) var chapterFiveStoryStep: ChapterFiveStoryStep
    @Published private(set) var chapterSixStoryStep: ChapterSixStoryStep
    @Published private(set) var pendingEraseCoordinate: PlanetCoordinate?
    @Published private(set) var pendingEraseBuilding: BuildingKind?
    @Published private(set) var activeSaveSlot: SaveSlot
    @Published private(set) var saveSlotSummaries: [SaveSlotSummary]
    @Published private(set) var playbackSettings: HuluPlanetPlaybackSettings
    @Published private(set) var appStoreScreenshotScenario: AppStoreScreenshotScenario?
    @Published var message: String
    @Published private(set) var lastSaveError: String?

    private var isRestoring = false
    private let maxUndoCount = 12
    private let saveThrottleNanoseconds: UInt64 = 600_000_000
    private var pendingSaveTask: Task<Void, Never>?

    deinit {
        pendingSaveTask?.cancel()
    }

    init(appStoreScreenshotScenario: AppStoreScreenshotScenario? = nil) {
        let slot = HuluPlanetSaveStore.activeSlot
        self.activeSaveSlot = slot
        self.saveSlotSummaries = HuluPlanetSaveStore.summaries()
        self.playbackSettings = HuluPlanetSettingsStore.load()
        self.appStoreScreenshotScenario = appStoreScreenshotScenario

        if let save = try? HuluPlanetSaveStore.load(slot: slot) {
            self.tiles = save.tiles
            self.buildingUpgrades = save.buildingUpgrades
            self.unlockedRegions = save.unlockedRegions
            self.claimedThemeCollectionIDs = save.claimedThemeCollectionIDs
            self.wallet = save.wallet
            self.quests = save.quests
            self.dailyTasks = save.dailyTasks
            self.dailyTaskDateKey = save.dailyTaskDateKey
            self.weeklyTasks = save.weeklyTasks
            self.weeklyTaskWeekKey = save.weeklyTaskWeekKey
            self.residents = save.residents
            self.selectedTool = save.selectedTool
            self.selectedCoordinate = save.selectedCoordinate
            self.movingBuilding = save.movingBuilding
            self.movingFromCoordinate = save.movingFromCoordinate
            self.undoStack = Array(save.undoStack.suffix(maxUndoCount))
            self.tutorialStep = save.tutorialStep
            self.chapterOneStoryStep = save.chapterOneStoryStep
            self.chapterTwoStoryStep = save.chapterTwoStoryStep
            self.chapterThreeStoryStep = save.chapterThreeStoryStep
            self.chapterFourStoryStep = save.chapterFourStoryStep
            self.chapterFiveStoryStep = save.chapterFiveStoryStep
            self.chapterSixStoryStep = save.chapterSixStoryStep
            self.pendingEraseCoordinate = nil
            self.pendingEraseBuilding = nil
            self.message = Self.messageText(save.message, prefixedWith: slot.title)
            self.lastSaveError = nil
            reconcileStoryUnlocks()
            refreshDailyTasksIfNeeded()
            refreshWeeklyTasksIfNeeded()
        } else {
            let initialTiles = HuluPlanetEngine.makeInitialTiles()
            self.tiles = initialTiles
            self.buildingUpgrades = []
            self.unlockedRegions = GrowthCatalog.inferredUnlockedRegions(from: initialTiles)
            self.claimedThemeCollectionIDs = []
            self.wallet = EconomyCatalog.startingWallet
            self.quests = HuluPlanetEngine.makeInitialQuests()
            self.dailyTaskDateKey = HuluPlanetEngine.dailyTaskDateKey(for: Date())
            self.dailyTasks = HuluPlanetEngine.makeDailyTasks(for: Date())
            self.weeklyTaskWeekKey = HuluPlanetEngine.weeklyTaskWeekKey(for: Date())
            self.weeklyTasks = HuluPlanetEngine.makeWeeklyTasks(for: Date())
            self.residents = HuluPlanetEngine.makeInitialResidents()
            self.movingBuilding = nil
            self.movingFromCoordinate = nil
            self.undoStack = []
            self.tutorialStep = .buildFirstRoad
            self.chapterOneStoryStep = .landing
            self.chapterTwoStoryStep = .locked
            self.chapterThreeStoryStep = .locked
            self.chapterFourStoryStep = .locked
            self.chapterFiveStoryStep = .locked
            self.chapterSixStoryStep = .locked
            self.pendingEraseCoordinate = nil
            self.pendingEraseBuilding = nil
            self.message = "\(slot.title)：欢迎来到呼噜星球，先从星球广场铺一条星路吧。"
            self.lastSaveError = nil
            refreshQuestProgress()
            refreshDailyTaskProgress()
            refreshWeeklyTaskProgress()
            saveNow(throttled: false)
        }

        if let appStoreScreenshotScenario {
            apply(appStoreScreenshotScenario)
        }
    }

    var sortedTiles: [PlanetTile] {
        tiles.sorted {
            if $0.coordinate.row == $1.coordinate.row {
                $0.coordinate.column < $1.coordinate.column
            } else {
                $0.coordinate.row < $1.coordinate.row
            }
        }
    }

    var selectedTile: PlanetTile? {
        guard let selectedCoordinate else { return nil }
        return tiles.first { $0.coordinate == selectedCoordinate }
    }

    var summary: CitySummary {
        HuluPlanetEngine.summary(for: tiles)
    }

    var completedQuestCount: Int {
        quests.filter(\.isCompleted).count
    }

    var completedDailyTaskCount: Int {
        dailyTasks.filter(\.isCompleted).count
    }

    var completedWeeklyTaskCount: Int {
        weeklyTasks.filter(\.isCompleted).count
    }

    var themeCollectionProgress: [ThemeCollectionProgress] {
        GrowthCatalog.themeCollections.map { collection in
            GrowthCatalog.themeCollectionProgress(
                for: collection,
                tiles: tiles,
                claimedThemeCollectionIDs: claimedThemeCollectionIDs
            )
        }
    }

    var claimedThemeCollectionCount: Int {
        themeCollectionProgress.filter(\.isRewardClaimed).count
    }

    var canUndo: Bool {
        !undoStack.isEmpty
    }

    var isTutorialCompleted: Bool {
        tutorialStep == .completed
    }

    var currentSaveSlotTitle: String {
        activeSaveSlot.title
    }

    var isAudioMuted: Bool {
        playbackSettings.isMuted
    }

    var audioVolume: Double {
        playbackSettings.volume
    }

    var reduceMotionEnabled: Bool {
        playbackSettings.reduceMotionEnabled
    }

    var lowReadingModeEnabled: Bool {
        playbackSettings.lowReadingModeEnabled
    }

    var tutorialTitle: String {
        tutorialStep.title
    }

    var tutorialInstruction: String {
        tutorialStep.instruction
    }

    var chapterOneTitle: String {
        chapterOneStoryStep.title
    }

    var chapterOneNarrative: String {
        chapterOneStoryStep.narrative
    }

    var chapterOneObjective: String {
        chapterOneStoryStep.objective
    }

    var isChapterOneCompleted: Bool {
        chapterOneStoryStep == .completed
    }

    var storyTitle: String {
        activeStory.title
    }

    var storyNarrative: String {
        activeStory.narrative
    }

    var storyObjective: String {
        activeStory.objective
    }

    var isCurrentStoryCompleted: Bool {
        chapterOneStoryStep == .completed
            && chapterTwoStoryStep == .completed
            && chapterThreeStoryStep == .completed
            && chapterFourStoryStep == .completed
            && chapterFiveStoryStep == .completed
            && chapterSixStoryStep == .completed
    }

    private var activeStory: (title: String, narrative: String, objective: String) {
        if chapterOneStoryStep != .completed {
            return (chapterOneStoryStep.title, chapterOneStoryStep.narrative, chapterOneStoryStep.objective)
        }
        if chapterTwoStoryStep != .completed {
            return (chapterTwoStoryStep.title, chapterTwoStoryStep.narrative, chapterTwoStoryStep.objective)
        }
        if chapterThreeStoryStep != .completed {
            return (chapterThreeStoryStep.title, chapterThreeStoryStep.narrative, chapterThreeStoryStep.objective)
        }
        if chapterFourStoryStep != .completed {
            return (chapterFourStoryStep.title, chapterFourStoryStep.narrative, chapterFourStoryStep.objective)
        }
        if chapterFiveStoryStep != .completed {
            return (chapterFiveStoryStep.title, chapterFiveStoryStep.narrative, chapterFiveStoryStep.objective)
        }
        return (chapterSixStoryStep.title, chapterSixStoryStep.narrative, chapterSixStoryStep.objective)
    }

    var tutorialTargetCoordinate: PlanetCoordinate? {
        switch tutorialStep {
        case .buildFirstRoad: PlanetCoordinate(row: 3, column: 4)
        case .buildFirstHouse: PlanetCoordinate(row: 3, column: 5)
        case .completed: nil
        }
    }

    func placementState(for tile: PlanetTile) -> TilePlacementState {
        guard tile.isUnlocked else { return .invalid }

        if selectedTool == .move {
            if tile.coordinate == movingFromCoordinate { return .source }
            if movingBuilding != nil {
                return canReceiveMovedBuilding(tile, building: movingBuilding) ? .valid : .invalid
            }
            return movableBuilding(in: tile) == nil ? .invalid : .valid
        }

        if selectedTool == .erase {
            guard let building = tile.building else { return .invalid }
            return building == .plaza ? .invalid : .valid
        }

        guard let kind = selectedTool.buildingKind else { return .neutral }
        if tile.building == .plaza { return .invalid }
        if kind == .bridge {
            return tile.terrain == .lake ? .valid : .invalid
        }
        if kind == .starlightPort {
            return tile.terrain == .sand ? .valid : .invalid
        }
        if tile.terrain == .lake { return .invalid }
        if !wallet.canPay(kind.cost), tile.building != kind { return .invalid }
        return .valid
    }

    func startNewCity() {
        isRestoring = true
        tiles = HuluPlanetEngine.makeInitialTiles()
        buildingUpgrades = []
        unlockedRegions = GrowthCatalog.inferredUnlockedRegions(from: tiles)
        wallet = EconomyCatalog.startingWallet
        quests = HuluPlanetEngine.makeInitialQuests()
        dailyTaskDateKey = HuluPlanetEngine.dailyTaskDateKey(for: Date())
        dailyTasks = HuluPlanetEngine.makeDailyTasks(for: Date())
        weeklyTaskWeekKey = HuluPlanetEngine.weeklyTaskWeekKey(for: Date())
        weeklyTasks = HuluPlanetEngine.makeWeeklyTasks(for: Date())
        residents = HuluPlanetEngine.makeInitialResidents()
        selectedTool = .road
        selectedCoordinate = PlanetCoordinate(row: 3, column: 3)
        movingBuilding = nil
        movingFromCoordinate = nil
        undoStack = []
        tutorialStep = .buildFirstRoad
        chapterOneStoryStep = .landing
        chapterTwoStoryStep = .locked
        chapterThreeStoryStep = .locked
        chapterFourStoryStep = .locked
        chapterFiveStoryStep = .locked
        chapterSixStoryStep = .locked
        pendingEraseCoordinate = nil
        pendingEraseBuilding = nil
        message = "新的呼噜星球已经准备好。"
        isRestoring = false
        refreshQuestProgress()
        refreshDailyTaskProgress()
        refreshWeeklyTaskProgress()
        saveNow(throttled: false)
    }

    func refreshDailyTasks(for date: Date = Date()) {
        let dateKey = HuluPlanetEngine.dailyTaskDateKey(for: date)
        guard dailyTaskDateKey != dateKey else {
            message = "今天的日常任务已经准备好了。"
            saveNow()
            return
        }

        dailyTaskDateKey = dateKey
        dailyTasks = HuluPlanetEngine.makeDailyTasks(for: date)
        message = "新的日常任务已经刷新。"
        refreshDailyTaskProgress()
        saveNow()
    }

    func refreshWeeklyTasks(for date: Date = Date()) {
        let weekKey = HuluPlanetEngine.weeklyTaskWeekKey(for: date)
        guard weeklyTaskWeekKey != weekKey else {
            message = "本周主题任务已经准备好了。"
            saveNow()
            return
        }

        weeklyTaskWeekKey = weekKey
        weeklyTasks = HuluPlanetEngine.makeWeeklyTasks(for: date)
        message = "新的周常主题任务已经刷新。"
        refreshWeeklyTaskProgress()
        saveNow()
    }

    func switchSaveSlot(_ slot: SaveSlot) {
        guard slot != activeSaveSlot else {
            message = "已经在 \(slot.title)。"
            saveNow()
            return
        }

        pendingSaveTask?.cancel()
        saveNow(throttled: false)
        isRestoring = true
        activeSaveSlot = slot
        HuluPlanetSaveStore.activeSlot = slot

        if let save = try? HuluPlanetSaveStore.load(slot: slot) {
            restore(save, prefixMessageWith: slot.title)
        } else {
            restoreFreshCity(message: "\(slot.title)：新的呼噜星球已经准备好。")
            isRestoring = false
            refreshQuestProgress()
            refreshDailyTaskProgress()
            refreshWeeklyTaskProgress()
            saveNow(throttled: false)
            return
        }

        isRestoring = false
        saveSlotSummaries = HuluPlanetSaveStore.summaries()
    }

    func selectTool(_ tool: BuildTool) {
        selectedTool = tool
        if tool != .move {
            movingBuilding = nil
            movingFromCoordinate = nil
        }
        if tool != .erase {
            pendingEraseCoordinate = nil
            pendingEraseBuilding = nil
        }
        if let kind = tool.buildingKind {
            message = "\(kind.title) 需要 \(costText(kind.cost))。"
        } else if tool == .move {
            message = "先选择要移动的建筑，再点一个空地。星球广场不能移动。"
        } else if tool == .erase {
            message = "选择一个建筑即可回收，星球广场不能回收。"
        } else {
            message = "选择地块查看详情。"
        }
        saveNow()
    }

    func setAudioMuted(_ isMuted: Bool) {
        playbackSettings.isMuted = isMuted
        HuluPlanetSettingsStore.save(playbackSettings)
    }

    func setAudioVolume(_ volume: Double) {
        playbackSettings.volume = min(max(volume, 0), 1)
        HuluPlanetSettingsStore.save(playbackSettings)
    }

    func setReduceMotionEnabled(_ isEnabled: Bool) {
        playbackSettings.reduceMotionEnabled = isEnabled
        HuluPlanetSettingsStore.save(playbackSettings)
    }

    func setLowReadingModeEnabled(_ isEnabled: Bool) {
        playbackSettings.lowReadingModeEnabled = isEnabled
        HuluPlanetSettingsStore.save(playbackSettings)
    }

    func focusTutorialStep() {
        switch tutorialStep {
        case .buildFirstRoad:
            selectTool(.road)
        case .buildFirstHouse:
            selectTool(.house)
        case .completed:
            selectTool(.inspect)
        }
        selectedCoordinate = tutorialTargetCoordinate
        if tutorialStep != .completed {
            message = tutorialStep.instruction
        }
        saveNow()
    }

    func focusChapterOneStep() {
        focusStoryStep()
    }

    func focusStoryStep() {
        if chapterOneStoryStep == .completed
            && chapterTwoStoryStep == .completed
            && chapterThreeStoryStep == .completed
            && chapterFourStoryStep == .completed
            && chapterFiveStoryStep == .completed {
            focusChapterSixStep()
            return
        }

        if chapterOneStoryStep == .completed
            && chapterTwoStoryStep == .completed
            && chapterThreeStoryStep == .completed
            && chapterFourStoryStep == .completed {
            focusChapterFiveStep()
            return
        }

        if chapterOneStoryStep == .completed && chapterTwoStoryStep == .completed && chapterThreeStoryStep == .completed {
            focusChapterFourStep()
            return
        }

        if chapterOneStoryStep == .completed && chapterTwoStoryStep == .completed {
            focusChapterThreeStep()
            return
        }

        if chapterOneStoryStep == .completed {
            focusChapterTwoStep()
            return
        }

        switch chapterOneStoryStep {
        case .landing:
            selectTool(.inspect)
            selectedCoordinate = PlanetCoordinate(row: 3, column: 3)
            chapterOneStoryStep = .buildFirstRoad
            message = "飞船降落成功。先从广场右侧铺出第一条星路。"
        case .buildFirstRoad:
            selectTool(.road)
            selectedCoordinate = PlanetCoordinate(row: 3, column: 4)
            message = chapterOneStoryStep.objective
        case .inviteFirstResident:
            selectTool(.house)
            selectedCoordinate = PlanetCoordinate(row: 3, column: 5)
            message = chapterOneStoryStep.objective
        case .completed:
            selectTool(.inspect)
            message = "第 1 章已经完成，可以继续自由建设。"
        }
        saveNow()
    }

    private func focusChapterTwoStep() {
        switch chapterTwoStoryStep {
        case .locked:
            message = "先完成第 1 章，再点亮星球广场。"
        case .buildEnergyStation:
            selectTool(.energyStation)
            selectedCoordinate = PlanetCoordinate(row: 4, column: 3)
            message = chapterTwoStoryStep.objective
        case .completed:
            selectTool(.inspect)
            selectedCoordinate = PlanetCoordinate(row: 3, column: 3)
            message = "第 2 章已经完成，广场现在亮起来了。"
        }
        saveNow()
    }

    private func focusChapterThreeStep() {
        switch chapterThreeStoryStep {
        case .locked:
            message = "先完成第 2 章，再建造第一条商业街。"
        case .buildMarketRoad:
            selectTool(.road)
            selectedCoordinate = PlanetCoordinate(row: 3, column: 2)
            message = chapterThreeStoryStep.objective
        case .buildBakery:
            selectTool(.bakery)
            selectedCoordinate = PlanetCoordinate(row: 3, column: 1)
            message = chapterThreeStoryStep.objective
        case .completed:
            selectTool(.inspect)
            selectedCoordinate = PlanetCoordinate(row: 3, column: 1)
            message = "第 3 章已经完成，商业街开始营业了。"
        }
        saveNow()
    }

    private func focusChapterFourStep() {
        switch chapterFourStoryStep {
        case .locked:
            message = "先完成第 3 章，再修复泡泡湖桥梁。"
        case .buildBubbleBridge:
            selectTool(.bridge)
            selectedCoordinate = PlanetCoordinate(row: 2, column: 6)
            message = chapterFourStoryStep.objective
        case .completed:
            selectTool(.inspect)
            selectedCoordinate = PlanetCoordinate(row: 2, column: 6)
            message = "第 4 章已经完成，泡泡桥可以通行了。"
        }
        saveNow()
    }

    private func focusChapterFiveStep() {
        switch chapterFiveStoryStep {
        case .locked:
            message = "先完成第 4 章，再寻找彩虹森林。"
        case .inspectRainbowForest:
            selectTool(.inspect)
            selectedCoordinate = HuluPlanetEngine.rainbowForestEntrance
            message = chapterFiveStoryStep.objective
        case .completed:
            selectTool(.inspect)
            selectedCoordinate = HuluPlanetEngine.rainbowForestEntrance
            message = "第 5 章已经完成，彩虹森林已经出现在地图上。"
        }
        saveNow()
    }

    private func focusChapterSixStep() {
        switch chapterSixStoryStep {
        case .locked:
            message = "先完成第 5 章，再建设星光港口。"
        case .buildStarlightPort:
            selectTool(.starlightPort)
            selectedCoordinate = HuluPlanetEngine.starlightPortCoordinate
            message = chapterSixStoryStep.objective
        case .completed:
            selectTool(.inspect)
            selectedCoordinate = HuluPlanetEngine.starlightPortCoordinate
            message = "第 6 章已经完成，星光港口正在接收飞船补给。"
        }
        saveNow()
    }

    func confirmEraseBuilding() {
        guard let pendingEraseCoordinate else {
            message = "没有等待回收的建筑。"
            saveNow()
            return
        }
        let coordinate = pendingEraseCoordinate
        self.pendingEraseCoordinate = nil
        pendingEraseBuilding = nil
        eraseBuilding(at: coordinate)
    }

    func cancelEraseBuilding() {
        pendingEraseCoordinate = nil
        pendingEraseBuilding = nil
        message = "已取消回收。"
        saveNow()
    }

    func tapTile(_ tile: PlanetTile) {
        selectedCoordinate = tile.coordinate
        guard tile.isUnlocked else {
            message = "这片星尘地还没有开发，后续版本会开放探索。"
            return
        }

        switch selectedTool {
        case .inspect:
            message = tileDescription(tile)
            advanceChapterFiveIfNeeded(afterInspecting: tile)
            saveNow()
        case .move:
            handleMoveTap(tile)
        case .erase:
            requestEraseBuilding(at: tile.coordinate)
        default:
            guard let kind = selectedTool.buildingKind else { return }
            place(kind, at: tile.coordinate)
        }
    }

    func collectDailyGift() {
        let supply = EconomyCatalog.recoverySupply(for: wallet)
        pushUndoSnapshot()
        wallet.add(supply)
        message = "飞船送来了 \(costText(supply))。"
        refreshQuestProgress()
        refreshDailyTaskProgress()
        refreshWeeklyTaskProgress()
        saveNow()
    }

    func upgradeLevel(at coordinate: PlanetCoordinate) -> Int {
        GrowthCatalog.upgradeLevel(for: coordinate, in: buildingUpgrades)
    }

    func nextUpgradeTier(at coordinate: PlanetCoordinate) -> BuildingUpgradeTier? {
        guard let tile = tiles.first(where: { $0.coordinate == coordinate }),
              let building = tile.building else {
            return nil
        }
        return GrowthCatalog.nextUpgradeTier(
            for: building,
            currentLevel: upgradeLevel(at: coordinate)
        )
    }

    func upgradeBuilding(at coordinate: PlanetCoordinate) {
        guard let tile = tiles.first(where: { $0.coordinate == coordinate }),
              let building = tile.building else {
            message = "这里没有可以升级的建筑。"
            saveNow()
            return
        }
        guard let tier = nextUpgradeTier(at: coordinate) else {
            message = "\(building.title) 现在已经是最高等级。"
            saveNow()
            return
        }
        guard wallet.canPay(tier.cost) else {
            message = "资源不够，\(tier.title) 需要 \(costText(tier.cost))。"
            saveNow()
            return
        }

        pushUndoSnapshot()
        wallet.pay(tier.cost)
        setUpgradeLevel(tier.level, at: coordinate)
        message = "\(building.title) 升级为 \(tier.title)。"
        refreshQuestProgress()
        refreshDailyTaskProgress()
        refreshWeeklyTaskProgress()
        saveNow()
    }

    func claimThemeCollectionReward(_ collection: ThemeCollectionDefinition) {
        let progress = GrowthCatalog.themeCollectionProgress(
            for: collection,
            tiles: tiles,
            claimedThemeCollectionIDs: claimedThemeCollectionIDs
        )
        guard progress.isComplete else {
            message = "\(collection.title) 还差 \(progress.requiredCount - progress.builtCount) 个建筑。"
            saveNow()
            return
        }
        guard !progress.isRewardClaimed else {
            message = "\(collection.title) 的奖励已经领取过。"
            saveNow()
            return
        }

        pushUndoSnapshot()
        claimedThemeCollectionIDs.insert(collection.id)
        wallet.add(collection.reward)
        message = "收集完成：\(collection.title)，获得 \(costText(collection.reward))。"
        saveNow()
    }

    func undoLastAction() {
        guard let snapshot = undoStack.popLast() else {
            message = "现在没有可以撤销的操作。"
            saveNow()
            return
        }

        isRestoring = true
        tiles = snapshot.tiles
        buildingUpgrades = snapshot.buildingUpgrades
        unlockedRegions = snapshot.unlockedRegions
        claimedThemeCollectionIDs = snapshot.claimedThemeCollectionIDs
        wallet = snapshot.wallet
        quests = snapshot.quests
        dailyTasks = snapshot.dailyTasks
        dailyTaskDateKey = snapshot.dailyTaskDateKey
        weeklyTasks = snapshot.weeklyTasks
        weeklyTaskWeekKey = snapshot.weeklyTaskWeekKey
        residents = snapshot.residents
        selectedTool = snapshot.selectedTool
        selectedCoordinate = snapshot.selectedCoordinate
        tutorialStep = snapshot.tutorialStep
        chapterOneStoryStep = snapshot.chapterOneStoryStep
        chapterTwoStoryStep = snapshot.chapterTwoStoryStep
        chapterThreeStoryStep = snapshot.chapterThreeStoryStep
        chapterFourStoryStep = snapshot.chapterFourStoryStep
        chapterFiveStoryStep = snapshot.chapterFiveStoryStep
        chapterSixStoryStep = snapshot.chapterSixStoryStep
        movingBuilding = nil
        movingFromCoordinate = nil
        pendingEraseCoordinate = nil
        pendingEraseBuilding = nil
        message = "已撤销上一步：\(snapshot.message)"
        isRestoring = false
        saveNow(throttled: false)
    }

    private func handleMoveTap(_ tile: PlanetTile) {
        if let movingBuilding, let movingFromCoordinate {
            move(movingBuilding, from: movingFromCoordinate, to: tile.coordinate)
            return
        }

        guard let building = movableBuilding(in: tile) else {
            message = "这里没有可以移动的建筑。"
            saveNow()
            return
        }

        movingBuilding = building
        movingFromCoordinate = tile.coordinate
        message = "已选中 \(building.title)，现在点一个空地完成移动。"
        saveNow()
    }

    private func move(_ building: BuildingKind, from source: PlanetCoordinate, to destination: PlanetCoordinate) {
        guard source != destination else {
            movingBuilding = nil
            movingFromCoordinate = nil
            message = "已取消移动。"
            saveNow()
            return
        }
        guard let sourceIndex = tiles.firstIndex(where: { $0.coordinate == source }),
              let destinationIndex = tiles.firstIndex(where: { $0.coordinate == destination }) else { return }
        guard canReceiveMovedBuilding(tiles[destinationIndex], building: building) else {
            message = "这片星尘地还没有开发，不能移动到这里。"
            saveNow()
            return
        }

        pushUndoSnapshot()
        moveBuildingUpgrade(from: source, to: destination)
        tiles[sourceIndex].building = nil
        tiles[destinationIndex].building = building
        pendingEraseCoordinate = nil
        pendingEraseBuilding = nil
        movingBuilding = nil
        movingFromCoordinate = nil
        selectedCoordinate = destination
        message = "\(building.title) 已移动到新位置。"
        refreshQuestProgress()
        advanceTutorialIfNeeded(afterPlacing: building, at: destination)
        refreshDailyTaskProgress()
        refreshWeeklyTaskProgress()
        saveNow()
    }

    private func movableBuilding(in tile: PlanetTile) -> BuildingKind? {
        guard let building = tile.building, building != .plaza else { return nil }
        return building
    }

    private func canReceiveMovedBuilding(_ tile: PlanetTile, building: BuildingKind?) -> Bool {
        guard tile.isUnlocked && tile.building == nil else { return false }
        if building == .bridge {
            return tile.terrain == .lake
        }
        if building == .starlightPort {
            return tile.terrain == .sand
        }
        return tile.terrain != .lake
    }

    private func requestEraseBuilding(at coordinate: PlanetCoordinate) {
        guard let index = tiles.firstIndex(where: { $0.coordinate == coordinate }) else { return }
        guard let building = tiles[index].building else {
            pendingEraseCoordinate = nil
            pendingEraseBuilding = nil
            message = "这里还是空地。"
            saveNow()
            return
        }
        guard building != .plaza else {
            pendingEraseCoordinate = nil
            pendingEraseBuilding = nil
            message = "星球广场是城市中心，不能回收。"
            saveNow()
            return
        }

        pendingEraseCoordinate = coordinate
        pendingEraseBuilding = building
        message = "确认要回收 \(building.title) 吗？请点侧栏的确认回收。"
        saveNow()
    }

    private func place(_ kind: BuildingKind, at coordinate: PlanetCoordinate) {
        guard let index = tiles.firstIndex(where: { $0.coordinate == coordinate }) else { return }
        guard tiles[index].building != .plaza else {
            message = "星球广场是城市中心，不能覆盖。"
            return
        }
        guard canPlace(kind, on: tiles[index]) else {
            message = placementError(for: kind, on: tiles[index])
            return
        }
        let starterGrant = EconomyCatalog.starterResourceProtectionGrant(
            for: wallet,
            cost: kind.cost,
            building: kind,
            tutorialStep: tutorialStep
        )
        guard wallet.canPay(kind.cost) || !starterGrant.isEmpty else {
            message = "资源不够，\(kind.title) 需要 \(costText(kind.cost))。"
            return
        }

        pushUndoSnapshot()
        wallet.add(starterGrant)
        if let existing = tiles[index].building {
            removeBuildingUpgrade(at: coordinate)
            wallet.add(existing.cost)
        }
        wallet.pay(kind.cost)
        wallet.add(kind.reward)
        tiles[index].building = kind
        pendingEraseCoordinate = nil
        pendingEraseBuilding = nil
        boostResidents(near: kind)
        message = "建好了 \(kind.title)，呼噜星球更热闹了。"
        refreshQuestProgress()
        advanceTutorialIfNeeded(afterPlacing: kind, at: coordinate)
        refreshDailyTaskProgress()
        refreshWeeklyTaskProgress()
        saveNow()
    }

    private func eraseBuilding(at coordinate: PlanetCoordinate) {
        guard let index = tiles.firstIndex(where: { $0.coordinate == coordinate }) else { return }
        guard let building = tiles[index].building else {
            message = "这里还是空地。"
            return
        }
        guard building != .plaza else {
            message = "星球广场是城市中心，不能回收。"
            return
        }

        pushUndoSnapshot()
        wallet.add(ResourceWallet(coins: max(1, building.cost.coins / 2)))
        tiles[index].building = nil
        removeBuildingUpgrade(at: coordinate)
        pendingEraseCoordinate = nil
        pendingEraseBuilding = nil
        message = "已回收 \(building.title)，返还了一些星星币。"
        refreshQuestProgress()
        refreshDailyTaskProgress()
        refreshWeeklyTaskProgress()
        saveNow()
    }

    private func boostResidents(near building: BuildingKind) {
        residents = residents.map { resident in
            var updated = resident
            if updated.favoritePlace == building {
                updated.happiness = min(100, updated.happiness + 8)
            } else {
                updated.happiness = min(100, updated.happiness + 2)
            }
            return updated
        }
    }

    private func refreshQuestProgress() {
        for index in quests.indices where !quests[index].isCompleted {
            if HuluPlanetEngine.isQuestComplete(quests[index], tiles: tiles, wallet: wallet) {
                quests[index].isCompleted = true
                wallet.add(quests[index].reward)
                message = "任务完成：\(quests[index].title)"
            }
        }
    }

    private func refreshDailyTasksIfNeeded(for date: Date = Date()) {
        let dateKey = HuluPlanetEngine.dailyTaskDateKey(for: date)
        if dailyTaskDateKey != dateKey || dailyTasks.isEmpty {
            dailyTaskDateKey = dateKey
            dailyTasks = HuluPlanetEngine.makeDailyTasks(for: date)
        }
        refreshDailyTaskProgress()
    }

    private func refreshWeeklyTasksIfNeeded(for date: Date = Date()) {
        let weekKey = HuluPlanetEngine.weeklyTaskWeekKey(for: date)
        if weeklyTaskWeekKey != weekKey || weeklyTasks.isEmpty {
            weeklyTaskWeekKey = weekKey
            weeklyTasks = HuluPlanetEngine.makeWeeklyTasks(for: date)
        }
        refreshWeeklyTaskProgress()
    }

    private func refreshDailyTaskProgress() {
        let previousMessage = message
        for index in dailyTasks.indices where !dailyTasks[index].isCompleted {
            if HuluPlanetEngine.isDailyTaskComplete(dailyTasks[index], tiles: tiles, wallet: wallet) {
                dailyTasks[index].isCompleted = true
                wallet.add(dailyTasks[index].reward)
                message = "日常任务完成：\(dailyTasks[index].title)"
            }
        }
        if previousMessage.hasPrefix("第 ") {
            message = previousMessage
        }
    }

    private func refreshWeeklyTaskProgress() {
        let previousMessage = message
        for index in weeklyTasks.indices where !weeklyTasks[index].isCompleted {
            if HuluPlanetEngine.isWeeklyTaskComplete(weeklyTasks[index], tiles: tiles, wallet: wallet) {
                weeklyTasks[index].isCompleted = true
                wallet.add(weeklyTasks[index].reward)
                message = "周常任务完成：\(weeklyTasks[index].title)"
            }
        }
        if previousMessage.hasPrefix("第 ") {
            message = previousMessage
        }
    }

    private func setUpgradeLevel(_ level: Int, at coordinate: PlanetCoordinate) {
        if let index = buildingUpgrades.firstIndex(where: { $0.coordinate == coordinate }) {
            buildingUpgrades[index].level = level
        } else {
            buildingUpgrades.append(BuildingUpgradeState(coordinate: coordinate, level: level))
        }
    }

    private func removeBuildingUpgrade(at coordinate: PlanetCoordinate) {
        buildingUpgrades.removeAll { $0.coordinate == coordinate }
    }

    private func moveBuildingUpgrade(from source: PlanetCoordinate, to destination: PlanetCoordinate) {
        guard let index = buildingUpgrades.firstIndex(where: { $0.coordinate == source }) else { return }
        buildingUpgrades[index].coordinate = destination
    }

    private func pushUndoSnapshot() {
        undoStack.append(
            CitySnapshot(
                tiles: tiles,
                buildingUpgrades: buildingUpgrades,
                unlockedRegions: unlockedRegions,
                claimedThemeCollectionIDs: claimedThemeCollectionIDs,
                wallet: wallet,
                quests: quests,
                dailyTasks: dailyTasks,
                dailyTaskDateKey: dailyTaskDateKey,
                weeklyTasks: weeklyTasks,
                weeklyTaskWeekKey: weeklyTaskWeekKey,
                residents: residents,
                selectedTool: selectedTool,
                selectedCoordinate: selectedCoordinate,
                tutorialStep: tutorialStep,
                chapterOneStoryStep: chapterOneStoryStep,
                chapterTwoStoryStep: chapterTwoStoryStep,
                chapterThreeStoryStep: chapterThreeStoryStep,
                chapterFourStoryStep: chapterFourStoryStep,
                chapterFiveStoryStep: chapterFiveStoryStep,
                chapterSixStoryStep: chapterSixStoryStep,
                message: message
            )
        )
        if undoStack.count > maxUndoCount {
            undoStack.removeFirst(undoStack.count - maxUndoCount)
        }
    }

    private func saveNow(throttled: Bool = true) {
        guard !isRestoring else { return }
        let save = makeSaveGame()
        let delay = saveThrottleNanoseconds
        pendingSaveTask?.cancel()
        guard throttled else {
            performSave(save)
            return
        }

        pendingSaveTask = Task { [weak self] in
            do {
                try await Task.sleep(nanoseconds: delay)
            } catch {
                return
            }
            await MainActor.run {
                guard let self, !Task.isCancelled else { return }
                self.performSave(save)
            }
        }
    }

    private func makeSaveGame() -> HuluPlanetSaveGame {
        let save = HuluPlanetSaveGame(
            tiles: tiles,
            buildingUpgrades: buildingUpgrades,
            unlockedRegions: unlockedRegions,
            claimedThemeCollectionIDs: claimedThemeCollectionIDs,
            wallet: wallet,
            quests: quests,
            dailyTasks: dailyTasks,
            dailyTaskDateKey: dailyTaskDateKey,
            weeklyTasks: weeklyTasks,
            weeklyTaskWeekKey: weeklyTaskWeekKey,
            residents: residents,
            selectedTool: selectedTool,
            selectedCoordinate: selectedCoordinate,
            movingBuilding: movingBuilding,
            movingFromCoordinate: movingFromCoordinate,
            undoStack: undoStack,
            tutorialStep: tutorialStep,
            chapterOneStoryStep: chapterOneStoryStep,
            chapterTwoStoryStep: chapterTwoStoryStep,
            chapterThreeStoryStep: chapterThreeStoryStep,
            chapterFourStoryStep: chapterFourStoryStep,
            chapterFiveStoryStep: chapterFiveStoryStep,
            chapterSixStoryStep: chapterSixStoryStep,
            message: message
        )
        return save
    }

    private func performSave(_ save: HuluPlanetSaveGame) {
        do {
            try HuluPlanetSaveStore.save(save, slot: activeSaveSlot)
            saveSlotSummaries = HuluPlanetSaveStore.summaries()
            lastSaveError = nil
        } catch {
            lastSaveError = "存档失败：\(error.localizedDescription)"
        }
    }

    private func restore(_ save: HuluPlanetSaveGame, prefixMessageWith slotTitle: String? = nil) {
        tiles = save.tiles
        buildingUpgrades = save.buildingUpgrades
        unlockedRegions = save.unlockedRegions
        claimedThemeCollectionIDs = save.claimedThemeCollectionIDs
        wallet = save.wallet
        quests = save.quests
        dailyTasks = save.dailyTasks
        dailyTaskDateKey = save.dailyTaskDateKey
        weeklyTasks = save.weeklyTasks
        weeklyTaskWeekKey = save.weeklyTaskWeekKey
        residents = save.residents
        selectedTool = save.selectedTool
        selectedCoordinate = save.selectedCoordinate
        movingBuilding = save.movingBuilding
        movingFromCoordinate = save.movingFromCoordinate
        undoStack = Array(save.undoStack.suffix(maxUndoCount))
        tutorialStep = save.tutorialStep
        chapterOneStoryStep = save.chapterOneStoryStep
        chapterTwoStoryStep = save.chapterTwoStoryStep
        chapterThreeStoryStep = save.chapterThreeStoryStep
        chapterFourStoryStep = save.chapterFourStoryStep
        chapterFiveStoryStep = save.chapterFiveStoryStep
        chapterSixStoryStep = save.chapterSixStoryStep
        pendingEraseCoordinate = nil
        pendingEraseBuilding = nil
        reconcileStoryUnlocks()
        refreshWeeklyTasksIfNeeded()
        if let slotTitle {
            message = Self.messageText(save.message, prefixedWith: slotTitle)
        } else {
            message = save.message
        }
        lastSaveError = nil
    }

    /// 存档里的提示语可能已带旧存档名前缀（上次恢复时写入），先剥掉再补当前存档名，
    /// 避免显示成「星球 A：星球 A：……」。
    private static func messageText(_ message: String, prefixedWith slotTitle: String) -> String {
        var body = message
        for slot in SaveSlot.allCases {
            let prefix = "\(slot.title)："
            if body.hasPrefix(prefix) {
                body.removeFirst(prefix.count)
                break
            }
        }
        return "\(slotTitle)：\(body)"
    }

    private func restoreFreshCity(message: String) {
        tiles = HuluPlanetEngine.makeInitialTiles()
        buildingUpgrades = []
        unlockedRegions = GrowthCatalog.inferredUnlockedRegions(from: tiles)
        claimedThemeCollectionIDs = []
        wallet = EconomyCatalog.startingWallet
        quests = HuluPlanetEngine.makeInitialQuests()
        dailyTaskDateKey = HuluPlanetEngine.dailyTaskDateKey(for: Date())
        dailyTasks = HuluPlanetEngine.makeDailyTasks(for: Date())
        weeklyTaskWeekKey = HuluPlanetEngine.weeklyTaskWeekKey(for: Date())
        weeklyTasks = HuluPlanetEngine.makeWeeklyTasks(for: Date())
        residents = HuluPlanetEngine.makeInitialResidents()
        selectedTool = .road
        selectedCoordinate = PlanetCoordinate(row: 3, column: 3)
        movingBuilding = nil
        movingFromCoordinate = nil
        undoStack = []
        tutorialStep = .buildFirstRoad
        chapterOneStoryStep = .landing
        chapterTwoStoryStep = .locked
        chapterThreeStoryStep = .locked
        chapterFourStoryStep = .locked
        chapterFiveStoryStep = .locked
        chapterSixStoryStep = .locked
        pendingEraseCoordinate = nil
        pendingEraseBuilding = nil
        self.message = message
        lastSaveError = nil
    }

    private func apply(_ scenario: AppStoreScreenshotScenario) {
        isRestoring = true

        switch scenario {
        case .macosFirstLaunch:
            restoreFreshCity(message: "欢迎来到呼噜星球，第一座城市正准备开始。")
            selectedTool = .road
            selectedCoordinate = PlanetCoordinate(row: 3, column: 3)
        case .macosTutorialRoad:
            restoreFreshCity(message: "第一条星路目标：从星球广场向右铺出第一格星路。")
            selectedTool = .road
            selectedCoordinate = PlanetCoordinate(row: 3, column: 4)
            tutorialStep = .buildFirstRoad
            chapterOneStoryStep = .buildFirstRoad
        case .macosDevelopedCity:
            prepareDevelopedScreenshotCity(message: "呼噜星球城市已经成形，商业街、居民区和星光港都在运转。")
        case .macosTaskPanel:
            prepareDevelopedScreenshotCity(message: "任务面板正在追踪城市成长和每日目标。")
            selectedTool = .inspect
            selectedCoordinate = PlanetCoordinate(row: 3, column: 1)
        }

        appStoreScreenshotScenario = scenario
        isRestoring = false
    }

    private func prepareDevelopedScreenshotCity(message: String) {
        restoreFreshCity(message: message)
        wallet = ResourceWallet(coins: 420, energy: 120, hearts: 80, materials: 60)
        tutorialStep = .completed
        chapterOneStoryStep = .completed
        chapterTwoStoryStep = .completed
        chapterThreeStoryStep = .completed
        chapterFourStoryStep = .completed
        chapterFiveStoryStep = .completed
        chapterSixStoryStep = .completed
        selectedTool = .inspect
        selectedCoordinate = PlanetCoordinate(row: 3, column: 1)

        setScreenshotBuilding(.road, at: PlanetCoordinate(row: 3, column: 4))
        setScreenshotBuilding(.road, at: PlanetCoordinate(row: 3, column: 2))
        setScreenshotBuilding(.road, at: PlanetCoordinate(row: 3, column: 6))
        setScreenshotBuilding(.bakery, at: PlanetCoordinate(row: 3, column: 1), level: 2)
        setScreenshotBuilding(.house, at: PlanetCoordinate(row: 3, column: 5))
        setScreenshotBuilding(.garden, at: PlanetCoordinate(row: 4, column: 2))
        setScreenshotBuilding(.energyStation, at: PlanetCoordinate(row: 4, column: 3))
        setScreenshotBuilding(.bridge, at: PlanetCoordinate(row: 2, column: 6))
        setScreenshotBuilding(.starlightPort, at: HuluPlanetEngine.starlightPortCoordinate)

        unlockedRegions = GrowthCatalog.inferredUnlockedRegions(from: tiles)
        refreshQuestProgress()
        refreshDailyTaskProgress()
        refreshWeeklyTaskProgress()
        self.message = message
    }

    private func setScreenshotBuilding(_ building: BuildingKind, at coordinate: PlanetCoordinate, level: Int = 1) {
        guard let index = tiles.firstIndex(where: { $0.coordinate == coordinate }) else { return }
        tiles[index].isUnlocked = true
        tiles[index].building = building
        if level > 1 {
            setUpgradeLevel(level, at: coordinate)
        } else {
            removeBuildingUpgrade(at: coordinate)
        }
    }

    private func tileDescription(_ tile: PlanetTile) -> String {
        if let building = tile.building {
            return "\(tile.terrain.title) 上有 \(building.title)。"
        }
        return "\(tile.terrain.title) 空地，可以规划新建筑。"
    }

    private func advanceTutorialIfNeeded(afterPlacing building: BuildingKind, at coordinate: PlanetCoordinate) {
        switch tutorialStep {
        case .buildFirstRoad where building == .road:
            tutorialStep = .buildFirstHouse
            selectedTool = .house
            selectedCoordinate = tutorialTargetCoordinate ?? coordinate
            message = "星路铺好了！接下来在星路旁边建一座小房子。"
        case .buildFirstHouse where building == .house:
            tutorialStep = .completed
            selectedCoordinate = coordinate
            message = "第一座小房子建好了！你已经完成新手引导，可以自由建设呼噜星球。"
        default:
            break
        }

        advanceChapterOneIfNeeded(afterPlacing: building)
    }

    private func advanceChapterOneIfNeeded(afterPlacing building: BuildingKind) {
        switch chapterOneStoryStep {
        case .landing where building == .road,
             .buildFirstRoad where building == .road:
            chapterOneStoryStep = .inviteFirstResident
            message = "星路亮起来了！下一步建一座小房子，邀请第一位居民。"
        case .inviteFirstResident where building == .house:
            chapterOneStoryStep = .completed
            chapterTwoStoryStep = .buildEnergyStation
            wallet.add(ResourceWallet(coins: 20, hearts: 2))
            message = "第 1 章完成：呼噜星球点亮了第一束灯光，获得 20 星星币和 2 爱心。"
            refreshQuestProgress()
        default:
            break
        }

        advanceChapterTwoIfNeeded(afterPlacing: building)
        advanceChapterThreeIfNeeded(afterPlacing: building)
        advanceChapterFourIfNeeded(afterPlacing: building)
        advanceChapterSixIfNeeded(afterPlacing: building)
    }

    private func advanceChapterTwoIfNeeded(afterPlacing building: BuildingKind) {
        guard chapterOneStoryStep == .completed,
              chapterTwoStoryStep == .buildEnergyStation,
              building == .energyStation else {
            return
        }

        chapterTwoStoryStep = .completed
        chapterThreeStoryStep = .buildMarketRoad
        wallet.add(ResourceWallet(coins: 16, energy: 2, hearts: 2))
        message = "第 2 章完成：星球广场亮起来了，获得 16 星星币、2 能量和 2 爱心。"
        refreshQuestProgress()
    }

    private func advanceChapterThreeIfNeeded(afterPlacing building: BuildingKind) {
        guard chapterOneStoryStep == .completed,
              chapterTwoStoryStep == .completed else {
            return
        }

        switch chapterThreeStoryStep {
        case .locked:
            chapterThreeStoryStep = .buildMarketRoad
        case .buildMarketRoad where building == .road:
            chapterThreeStoryStep = .buildBakery
            message = "商业街入口铺好了！下一步在星路旁建一间面包店。"
        case .buildBakery where building == .bakery && hasConnectedBakery():
            chapterThreeStoryStep = .completed
            chapterFourStoryStep = .buildBubbleBridge
            wallet.add(ResourceWallet(coins: 28, energy: 1, hearts: 3))
            message = "第 3 章完成：第一条商业街开张了，获得 28 星星币、1 能量和 3 爱心。"
            refreshQuestProgress()
        default:
            break
        }
    }

    private func hasConnectedBakery() -> Bool {
        let connected = HuluPlanetEngine.connectedBuildingCoordinates(in: tiles)
        return tiles.contains { $0.building == .bakery && connected.contains($0.coordinate) }
    }

    private func advanceChapterFourIfNeeded(afterPlacing building: BuildingKind) {
        guard chapterOneStoryStep == .completed,
              chapterTwoStoryStep == .completed,
              chapterThreeStoryStep == .completed,
              chapterFourStoryStep == .buildBubbleBridge,
              building == .bridge,
              hasBridge(at: PlanetCoordinate(row: 2, column: 6)) else {
            return
        }

        chapterFourStoryStep = .completed
        chapterFiveStoryStep = .inspectRainbowForest
        unlockRainbowForestTrail()
        wallet.add(ResourceWallet(coins: 24, energy: 2, hearts: 3))
        message = "第 4 章完成：泡泡湖桥梁修好了，获得 24 星星币、2 能量和 3 爱心。"
        refreshQuestProgress()
    }

    private func advanceChapterFiveIfNeeded(afterInspecting tile: PlanetTile) {
        guard chapterOneStoryStep == .completed,
              chapterTwoStoryStep == .completed,
              chapterThreeStoryStep == .completed,
              chapterFourStoryStep == .completed,
              chapterFiveStoryStep == .inspectRainbowForest,
              tile.coordinate == HuluPlanetEngine.rainbowForestEntrance,
              tile.terrain == .forest else {
            return
        }

        chapterFiveStoryStep = .completed
        chapterSixStoryStep = .buildStarlightPort
        unlockStarlightCoast()
        wallet.add(ResourceWallet(coins: 18, hearts: 4))
        message = "第 5 章完成：你发现了彩虹森林，获得 18 星星币和 4 爱心。"
        refreshQuestProgress()
    }

    private func advanceChapterSixIfNeeded(afterPlacing building: BuildingKind) {
        guard chapterOneStoryStep == .completed,
              chapterTwoStoryStep == .completed,
              chapterThreeStoryStep == .completed,
              chapterFourStoryStep == .completed,
              chapterFiveStoryStep == .completed,
              chapterSixStoryStep == .buildStarlightPort,
              building == .starlightPort,
              hasStarlightPortOnCoast() else {
            return
        }

        chapterSixStoryStep = .completed
        wallet.add(ResourceWallet(coins: 36, energy: 3, hearts: 4))
        message = "第 6 章完成：星光港口开始运行，获得 36 星星币、3 能量和 4 爱心。"
        refreshQuestProgress()
    }

    private func hasBridge(at coordinate: PlanetCoordinate) -> Bool {
        tiles.contains { $0.coordinate == coordinate && $0.building == .bridge }
    }

    private func hasStarlightPortOnCoast() -> Bool {
        tiles.contains {
            HuluPlanetEngine.starlightCoastCoordinates.contains($0.coordinate)
                && $0.building == .starlightPort
        }
    }

    private func reconcileStoryUnlocks() {
        unlockedRegions.formUnion(GrowthCatalog.inferredUnlockedRegions(from: tiles))
        if chapterFourStoryStep == .completed || chapterFiveStoryStep != .locked {
            unlockRainbowForestTrail()
        }
        if chapterFiveStoryStep == .completed || chapterSixStoryStep != .locked {
            unlockStarlightCoast()
        }
    }

    private func unlockRainbowForestTrail() {
        unlockedRegions.insert(.rainbowForest)
        for index in tiles.indices where HuluPlanetEngine.rainbowForestCoordinates.contains(tiles[index].coordinate) {
            tiles[index].terrain = .forest
            tiles[index].isUnlocked = true
        }
    }

    private func unlockStarlightCoast() {
        unlockedRegions.insert(.starlightCoast)
        for index in tiles.indices where HuluPlanetEngine.starlightCoastCoordinates.contains(tiles[index].coordinate) {
            tiles[index].terrain = .sand
            tiles[index].isUnlocked = true
        }
    }

    private func canPlace(_ kind: BuildingKind, on tile: PlanetTile) -> Bool {
        if kind == .bridge {
            return tile.terrain == .lake
        }
        if kind == .starlightPort {
            return tile.terrain == .sand
        }
        return tile.terrain != .lake
    }

    private func placementError(for kind: BuildingKind, on tile: PlanetTile) -> String {
        if kind == .bridge {
            return "泡泡桥只能建在泡泡湖上。"
        }
        if kind == .starlightPort {
            return "星光港口只能建在星砂海岸上。"
        }
        if tile.terrain == .lake {
            return "泡泡湖上只能建造泡泡桥。"
        }
        return "这里暂时不能建造 \(kind.title)。"
    }

    private func costText(_ wallet: ResourceWallet) -> String {
        var parts: [String] = []
        if wallet.coins > 0 { parts.append("\(wallet.coins) 星星币") }
        if wallet.energy > 0 { parts.append("\(wallet.energy) 能量") }
        if wallet.hearts > 0 { parts.append("\(wallet.hearts) 爱心") }
        if wallet.materials > 0 { parts.append("\(wallet.materials) 材料") }
        return parts.isEmpty ? "无需资源" : parts.joined(separator: "、")
    }
}
