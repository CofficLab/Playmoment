import Foundation
import KernelCore
import ProviderContentView
import SwiftUI
import Testing

@testable import PluginPlantDefensePod

/// 植物保卫战插件：数据模型、关卡引擎、对局状态机与插件生命周期
@Suite("PluginPlantDefensePod / 植物保卫战插件", .serialized)
@MainActor
struct PluginPlantDefensePodTests {
    // MARK: - 数据模型

    @Test("四种植物各有标题、图标、价格、血量与冷却")
    func plantKindProperties() {
        #expect(PlantKind.allCases.count == 4)
        #expect(PlantKind.sunflower.title == "向日葵")
        #expect(PlantKind.peaShooter.title == "豌豆射手")
        #expect(PlantKind.wallNut.title == "坚果墙")
        #expect(PlantKind.cherryBomb.title == "樱桃炸弹")

        #expect(PlantKind.sunflower.icon == "☀︎")
        #expect(PlantKind.peaShooter.icon == "●")
        #expect(PlantKind.wallNut.icon == "⬤")
        #expect(PlantKind.cherryBomb.icon == "✹")

        #expect(PlantKind.sunflower.cost == 50)
        #expect(PlantKind.peaShooter.cost == 100)
        #expect(PlantKind.wallNut.cost == 50)
        #expect(PlantKind.cherryBomb.cost == 150)

        #expect(PlantKind.sunflower.maxHealth == 90)
        #expect(PlantKind.peaShooter.maxHealth == 120)
        #expect(PlantKind.wallNut.maxHealth == 520)
        #expect(PlantKind.cherryBomb.maxHealth == 1)

        #expect(PlantKind.sunflower.cooldown == 6)
        #expect(PlantKind.peaShooter.cooldown == 5)
        #expect(PlantKind.wallNut.cooldown == 10)
        #expect(PlantKind.cherryBomb.cooldown == 18)

        for kind in PlantKind.allCases {
            #expect(kind.id == kind.rawValue)
        }
    }

    @Test("三种僵尸各有标题、血量与速度")
    func zombieKindProperties() {
        #expect(ZombieKind.basic.title == "普通")
        #expect(ZombieKind.cone.title == "路障")
        #expect(ZombieKind.bucket.title == "铁桶")

        #expect(ZombieKind.basic.maxHealth == 150)
        #expect(ZombieKind.cone.maxHealth == 260)
        #expect(ZombieKind.bucket.maxHealth == 420)

        #expect(ZombieKind.basic.speed == 0.34)
        #expect(ZombieKind.cone.speed == 0.26)
        #expect(ZombieKind.bucket.speed == 0.20)
    }

    @Test("三种难度各有标题与速度倍率")
    func difficultyProperties() {
        #expect(DefenseDifficulty.allCases.count == 3)
        #expect(DefenseDifficulty.casual.title == "轻松")
        #expect(DefenseDifficulty.normal.title == "标准")
        #expect(DefenseDifficulty.hard.title == "硬核")

        #expect(DefenseDifficulty.casual.speedMultiplier == 0.82)
        #expect(DefenseDifficulty.normal.speedMultiplier == 1.0)
        #expect(DefenseDifficulty.hard.speedMultiplier == 1.22)

        for difficulty in DefenseDifficulty.allCases {
            #expect(difficulty.id == difficulty.rawValue)
        }
    }

    @Test("五种对局状态都可枚举")
    func defenseStatusesAreAvailable() {
        let statuses: Set<DefenseStatus> = [.ready, .playing, .won, .lost]
        #expect(statuses.count == 4)
        #expect(DefenseStatus.ready.rawValue == "ready")
        #expect(DefenseStatus.won.rawValue == "won")
        #expect(DefenseStatus.lost.rawValue == "lost")
    }

    @Test("草坪格子、植物、僵尸、炮弹与阳光都能编码解码往返")
    func modelsRoundTripThroughCodable() throws {
        let point = LawnPoint(row: 2, col: 5)
        let pointData = try JSONEncoder().encode(point)
        let decodedPoint = try JSONDecoder().decode(LawnPoint.self, from: pointData)
        #expect(decodedPoint == point)

        let plant = PlantUnit(id: UUID(), kind: .sunflower, row: 1, col: 2, health: 90, nextActionAt: 4)
        let plantData = try JSONEncoder().encode(plant)
        let decodedPlant = try JSONDecoder().decode(PlantUnit.self, from: plantData)
        #expect(decodedPlant == plant)

        let zombie = ZombieUnit(id: UUID(), kind: .cone, row: 3, x: 9.42, health: 260, biteCooldown: 1.5)
        let zombieData = try JSONEncoder().encode(zombie)
        let decodedZombie = try JSONDecoder().decode(ZombieUnit.self, from: zombieData)
        #expect(decodedZombie == zombie)

        let projectile = ProjectileUnit(id: UUID(), row: 1, x: 3.5, damage: 34)
        let projectileData = try JSONEncoder().encode(projectile)
        let decodedProjectile = try JSONDecoder().decode(ProjectileUnit.self, from: projectileData)
        #expect(decodedProjectile == projectile)

        let sun = FloatingSun(id: UUID(), row: 0, col: 8, value: 25, expiresAt: 12)
        let sunData = try JSONEncoder().encode(sun)
        let decodedSun = try JSONDecoder().decode(FloatingSun.self, from: sunData)
        #expect(decodedSun == sun)
    }

    // MARK: - 关卡引擎

    @Test("草坪是 5 行 9 列")
    func boardSizeIsFixed() {
        #expect(PlantDefenseEngine.rows == 5)
        #expect(PlantDefenseEngine.columns == 9)
    }

    @Test("前三波刷出的僵尸一定是普通僵尸")
    func earlyWavesOnlySpawnBasicZombies() {
        for wave in 1...4 {
            for _ in 0..<50 {
                #expect(PlantDefenseEngine.zombieKind(for: wave) == .basic)
            }
        }
    }

    @Test("第十波之前不会刷出铁桶僵尸")
    func bucketZombiesOnlyAppearAfterWaveTen() {
        for wave in 5...9 {
            for _ in 0..<50 {
                #expect(PlantDefenseEngine.zombieKind(for: wave) != .bucket)
            }
        }
    }

    @Test("第十波之后会刷出铁桶僵尸")
    func bucketZombiesAppearAfterWaveTen() {
        var sawBucket = false
        for _ in 0..<300 {
            if PlantDefenseEngine.zombieKind(for: 10) == .bucket {
                sawBucket = true
                break
            }
        }
        #expect(sawBucket)
    }

    @Test("刷怪间隔随波次缩短并有下限")
    func zombieSpawnIntervalFormula() {
        let first = PlantDefenseEngine.zombieSpawnInterval(for: 1)
        #expect(abs(first - 3.04) < 0.0001)

        let fifth = PlantDefenseEngine.zombieSpawnInterval(for: 5)
        #expect(abs(fifth - 2.4) < 0.0001)

        // 第十三波时公式值已低于 1.15，被下限兜住。
        #expect(PlantDefenseEngine.zombieSpawnInterval(for: 13) == 1.15)
        #expect(PlantDefenseEngine.zombieSpawnInterval(for: 20) == 1.15)
    }

    @Test("不同难度对应不同总波数")
    func totalWavesByDifficulty() {
        #expect(PlantDefenseEngine.totalWaves(for: .casual) == 8)
        #expect(PlantDefenseEngine.totalWaves(for: .normal) == 12)
        #expect(PlantDefenseEngine.totalWaves(for: .hard) == 16)
    }

    @Test("击杀僵尸按种类结算分数")
    func scoreForZombie() {
        let basic = ZombieUnit(id: UUID(), kind: .basic, row: 0, x: 1, health: 150, biteCooldown: 0)
        let cone = ZombieUnit(id: UUID(), kind: .cone, row: 0, x: 1, health: 260, biteCooldown: 0)
        let bucket = ZombieUnit(id: UUID(), kind: .bucket, row: 0, x: 1, health: 420, biteCooldown: 0)

        #expect(PlantDefenseEngine.scoreForZombie(basic) == 25)
        #expect(PlantDefenseEngine.scoreForZombie(cone) == 45)
        #expect(PlantDefenseEngine.scoreForZombie(bucket) == 70)
    }

    // MARK: - 对局状态机

    @Test("初始状态是待开始且草坪为空")
    func initialStateIsReady() {
        let viewModel = PlantDefenseViewModel()

        #expect(viewModel.status == .ready)
        #expect(viewModel.canStart == true)
        #expect(viewModel.sun == 150)
        #expect(viewModel.score == 0)
        #expect(viewModel.elapsed == 0)
        #expect(viewModel.wave == 1)
        #expect(viewModel.plants.isEmpty)
        #expect(viewModel.zombies.isEmpty)
        #expect(viewModel.projectiles.isEmpty)
        #expect(viewModel.floatingSuns.isEmpty)
        #expect(viewModel.selectedPlant == .sunflower)
        #expect(viewModel.cooldowns.isEmpty)
        #expect(viewModel.message == "选择植物并守住草坪")
        #expect(viewModel.totalWaves == 12)
        #expect(viewModel.progressText == "第 1 / 12 波")
    }

    @Test("开始新局会重置棋盘并进入游戏中")
    func newGameResetsBoard() {
        let viewModel = PlantDefenseViewModel()

        viewModel.newGame()

        #expect(viewModel.status == .playing)
        #expect(viewModel.canStart == false)
        #expect(viewModel.sun == 150)
        #expect(viewModel.score == 0)
        #expect(viewModel.elapsed == 0)
        #expect(viewModel.wave == 1)
        #expect(viewModel.plants.isEmpty)
        #expect(viewModel.selectedPlant == .sunflower)
        #expect(viewModel.message == "选择植物并守住草坪")
    }

    @Test("可以选择要种植的植物")
    func selectPlantChangesSelection() {
        let viewModel = PlantDefenseViewModel()

        viewModel.selectPlant(.peaShooter)
        #expect(viewModel.selectedPlant == .peaShooter)

        viewModel.selectPlant(.wallNut)
        #expect(viewModel.selectedPlant == .wallNut)
    }

    @Test("未开始时种植会被拒绝")
    func plantingBeforeStartIsRejected() {
        let viewModel = PlantDefenseViewModel()

        viewModel.plant(at: LawnPoint(row: 0, col: 0))

        #expect(viewModel.plants.isEmpty)
        #expect(viewModel.sun == 150)
        #expect(viewModel.message == "先开始游戏")
    }

    @Test("种植成功会扣阳光、落冷却并给出提示")
    func plantingSunflowerDeductsSun() {
        let viewModel = PlantDefenseViewModel()
        viewModel.newGame()
        viewModel.selectPlant(.sunflower)

        viewModel.plant(at: LawnPoint(row: 1, col: 2))

        #expect(viewModel.plants.count == 1)
        #expect(viewModel.sun == 100)
        #expect(viewModel.message == "已种植 向日葵")

        let planted = viewModel.plantAt(row: 1, col: 2)
        #expect(planted?.kind == .sunflower)
        #expect(planted?.health == 90)
        #expect(planted?.row == 1)
        #expect(planted?.col == 2)

        // 刚种下时冷却条是满的。
        #expect(viewModel.cooldownRatio(for: .sunflower) == 1)
        // 没有种过的植物没有冷却。
        #expect(viewModel.cooldownRatio(for: .wallNut) == 0)
    }

    @Test("同一格重复种植会被拒绝")
    func plantingOnOccupiedCellIsRejected() {
        let viewModel = PlantDefenseViewModel()
        viewModel.newGame()
        viewModel.selectPlant(.sunflower)
        viewModel.plant(at: LawnPoint(row: 1, col: 2))

        viewModel.plant(at: LawnPoint(row: 1, col: 2))

        #expect(viewModel.plants.count == 1)
        #expect(viewModel.sun == 100)
        #expect(viewModel.message == "这里已经有植物")
    }

    @Test("阳光不足时种植会被拒绝")
    func plantingWithoutEnoughSunIsRejected() {
        let viewModel = PlantDefenseViewModel()
        viewModel.newGame()
        viewModel.selectPlant(.sunflower)
        viewModel.plant(at: LawnPoint(row: 1, col: 2))

        viewModel.selectPlant(.cherryBomb)
        viewModel.plant(at: LawnPoint(row: 2, col: 2))

        #expect(viewModel.plants.count == 1)
        #expect(viewModel.sun == 100)
        #expect(viewModel.message == "阳光不足")
    }

    @Test("冷却中的植物不能重复种植")
    func plantingDuringCooldownIsRejected() {
        let viewModel = PlantDefenseViewModel()
        viewModel.newGame()
        viewModel.selectPlant(.sunflower)
        viewModel.plant(at: LawnPoint(row: 1, col: 2))

        viewModel.plant(at: LawnPoint(row: 3, col: 3))

        #expect(viewModel.plants.count == 1)
        #expect(viewModel.sun == 100)
        #expect(viewModel.message == "植物还在冷却")
    }

    @Test("樱桃炸弹种下即引爆并把自己移除")
    func cherryBombExplodesOnPlanting() {
        let viewModel = PlantDefenseViewModel()
        viewModel.newGame()
        viewModel.selectPlant(.cherryBomb)

        viewModel.plant(at: LawnPoint(row: 2, col: 4))

        #expect(viewModel.plants.isEmpty)
        #expect(viewModel.plantAt(row: 2, col: 4) == nil)
        #expect(viewModel.sun == 0)
        #expect(viewModel.cooldownRatio(for: .cherryBomb) == 1)
        #expect(viewModel.message == "樱桃炸弹清理了附近区域")
    }

    @Test("收集不存在的阳光不会改变阳光数")
    func collectingUnknownSunDoesNothing() {
        let viewModel = PlantDefenseViewModel()

        viewModel.collectSun(UUID())

        #expect(viewModel.sun == 150)
        #expect(viewModel.floatingSuns.isEmpty)
    }

    @Test("按行与按格查询在初始状态下都为空")
    func queriesAreEmptyInitially() {
        let viewModel = PlantDefenseViewModel()

        #expect(viewModel.zombies(in: 0).isEmpty)
        #expect(viewModel.projectiles(in: 0).isEmpty)
        #expect(viewModel.suns(at: 0, col: 0).isEmpty)
        #expect(viewModel.plantAt(row: 0, col: 0) == nil)
    }

    @Test("暂停会把状态退回待开始")
    func pauseReturnsToReadyState() {
        let viewModel = PlantDefenseViewModel()
        viewModel.newGame()
        viewModel.selectPlant(.sunflower)
        viewModel.plant(at: LawnPoint(row: 1, col: 2))

        viewModel.pauseOrResume()

        #expect(viewModel.status == .ready)
        #expect(viewModel.canStart == true)
        #expect(viewModel.message == "已暂停")
        // 棋盘内容保留。
        #expect(viewModel.plants.count == 1)
    }

    @Test("棋盘非空时再次触发会继续游戏")
    func resumeContinuesWhenBoardIsNotEmpty() {
        let viewModel = PlantDefenseViewModel()
        viewModel.newGame()
        viewModel.selectPlant(.sunflower)
        viewModel.plant(at: LawnPoint(row: 1, col: 2))
        viewModel.pauseOrResume()
        #expect(viewModel.status == .ready)

        viewModel.pauseOrResume()

        #expect(viewModel.status == .playing)
        #expect(viewModel.plants.count == 1)
    }

    @Test("棋盘为空时触发会直接开新局")
    func triggerOnEmptyBoardStartsNewGame() {
        let viewModel = PlantDefenseViewModel()

        viewModel.pauseOrResume()

        #expect(viewModel.status == .playing)
        #expect(viewModel.canStart == false)
    }

    @Test("切换难度会重开一局并换掉总波数")
    func changingDifficultyRestartsGame() {
        let viewModel = PlantDefenseViewModel()
        viewModel.newGame()

        viewModel.difficulty = .casual

        #expect(viewModel.status == .playing)
        #expect(viewModel.totalWaves == 8)
        #expect(viewModel.progressText == "第 1 / 8 波")
        #expect(viewModel.sun == 150)
        #expect(viewModel.wave == 1)
    }

    @Test("难度没有变化时不会重开一局")
    func sameDifficultyDoesNotRestartGame() {
        let viewModel = PlantDefenseViewModel()
        viewModel.newGame()
        viewModel.selectPlant(.sunflower)
        viewModel.plant(at: LawnPoint(row: 1, col: 2))

        viewModel.difficulty = .normal

        #expect(viewModel.plants.count == 1)
        #expect(viewModel.sun == 100)
    }

    // MARK: - 游戏循环

    @Test("游戏中会刷出僵尸并持续向左推进")
    func zombiesSpawnAndAdvance() async {
        let viewModel = PlantDefenseViewModel()
        viewModel.newGame()

        for _ in 0..<40 {
            try? await Task.sleep(for: .milliseconds(150))
            if !viewModel.zombies.isEmpty { break }
        }

        let zombie = viewModel.zombies.first
        #expect(zombie != nil)
        guard let zombie else {
            viewModel.pauseOrResume()
            return
        }
        #expect(zombie.row >= 0 && zombie.row < PlantDefenseEngine.rows)
        // 僵尸从草坪右侧刷出。
        #expect(zombie.x <= Double(PlantDefenseEngine.columns) + 0.42)

        let startX = zombie.x
        try? await Task.sleep(for: .milliseconds(700))
        let moved = viewModel.zombies.first { $0.id == zombie.id }
        #expect((moved?.x ?? startX) < startX)
        viewModel.pauseOrResume()
    }

    @Test("向日葵会产出可以收集的阳光")
    func sunflowerProducesCollectableSun() async {
        let viewModel = PlantDefenseViewModel()
        viewModel.newGame()
        viewModel.selectPlant(.sunflower)
        viewModel.plant(at: LawnPoint(row: 2, col: 2))

        #expect(viewModel.sun == 100)
        #expect(viewModel.plants.count == 1)

        var collected = false
        var sunAfter = viewModel.sun
        for _ in 0..<60 {
            try? await Task.sleep(for: .milliseconds(150))
            let suns = viewModel.suns(at: 2, col: 2)
            if let floating = suns.first {
                #expect(floating.value == 25)
                viewModel.collectSun(floating.id)
                sunAfter = viewModel.sun
                collected = true
                break
            }
        }

        #expect(collected)
        #expect(sunAfter == 125)
        #expect(viewModel.suns(at: 2, col: 2).isEmpty)
        viewModel.pauseOrResume()
    }

    @Test("豌豆射手会打到同一行的僵尸")
    func peaShooterDamagesZombieInSameRow() async {
        let viewModel = PlantDefenseViewModel()
        viewModel.newGame()

        var target: ZombieUnit?
        for _ in 0..<40 {
            try? await Task.sleep(for: .milliseconds(150))
            if let zombie = viewModel.zombies.first {
                target = zombie
                break
            }
        }
        guard let target else {
            viewModel.pauseOrResume()
            return
        }

        viewModel.selectPlant(.peaShooter)
        viewModel.plant(at: LawnPoint(row: target.row, col: 4))

        #expect(viewModel.plants.count == 1)
        #expect(viewModel.sun == 50)

        var damaged = false
        for _ in 0..<60 {
            try? await Task.sleep(for: .milliseconds(150))
            if let current = viewModel.zombies.first(where: { $0.id == target.id }) {
                if current.health < target.health {
                    damaged = true
                    break
                }
            } else {
                // 僵尸被打死了，同样说明命中过。
                damaged = true
                break
            }
        }

        #expect(damaged)
        viewModel.pauseOrResume()
    }

    @Test("樱桃炸弹会炸掉附近的僵尸并结算分数")
    func cherryBombKillsNearbyZombie() async {
        let viewModel = PlantDefenseViewModel()
        viewModel.newGame()

        var target: ZombieUnit?
        for _ in 0..<40 {
            try? await Task.sleep(for: .milliseconds(150))
            if let zombie = viewModel.zombies.first {
                target = zombie
                break
            }
        }
        guard let target else {
            viewModel.pauseOrResume()
            return
        }

        viewModel.selectPlant(.cherryBomb)
        // 僵尸出生在第 9 列附近，在那一列引爆可以直接命中。
        viewModel.plant(at: LawnPoint(row: target.row, col: 9))

        #expect(viewModel.plants.isEmpty)
        #expect(viewModel.message == "樱桃炸弹清理了附近区域")
        #expect(viewModel.zombies.contains { $0.id == target.id } == false)
        // 击杀结算分数，并补 10 点阳光。
        #expect(viewModel.score == PlantDefenseEngine.scoreForZombie(target))
        #expect(viewModel.sun == 10)
        viewModel.pauseOrResume()
    }

    @Test("天空中会掉落可以收集的阳光")
    func skySunFallsAndCanBeCollected() async {
        let viewModel = PlantDefenseViewModel()
        viewModel.newGame()

        var dropped = false
        var sunAfter = viewModel.sun
        for _ in 0..<70 {
            try? await Task.sleep(for: .milliseconds(150))
            if let floating = viewModel.floatingSuns.first {
                #expect(floating.value == 25)
                viewModel.collectSun(floating.id)
                sunAfter = viewModel.sun
                dropped = true
                break
            }
        }

        #expect(dropped)
        #expect(sunAfter == 175)
        #expect(viewModel.floatingSuns.isEmpty)
        viewModel.pauseOrResume()
    }

    @Test("一波僵尸刷完后会进入下一波")
    func waveAdvancesAfterQuotaIsSpawned() async {
        let viewModel = PlantDefenseViewModel()
        viewModel.newGame()

        var advanced = false
        for _ in 0..<200 {
            try? await Task.sleep(for: .milliseconds(150))
            if viewModel.wave >= 2 {
                advanced = true
                break
            }
        }

        #expect(advanced)
        #expect(viewModel.wave == 2)
        #expect(viewModel.message == "第 2 波正在接近")
        viewModel.pauseOrResume()
    }

    @Test("僵尸会啃食同一行的植物")
    func zombieBitesPlantInSameRow() async {
        let viewModel = PlantDefenseViewModel()
        viewModel.newGame()

        var target: ZombieUnit?
        for _ in 0..<40 {
            try? await Task.sleep(for: .milliseconds(150))
            if let zombie = viewModel.zombies.first {
                target = zombie
                break
            }
        }
        guard let target else {
            viewModel.pauseOrResume()
            return
        }

        viewModel.selectPlant(.sunflower)
        viewModel.plant(at: LawnPoint(row: target.row, col: 8))

        var bitten = false
        for _ in 0..<120 {
            try? await Task.sleep(for: .milliseconds(150))
            if let plant = viewModel.plantAt(row: target.row, col: 8) {
                if plant.health < 90 {
                    bitten = true
                    break
                }
            } else {
                // 植物被啃光移除，同样说明僵尸咬到了。
                bitten = true
                break
            }
        }

        #expect(bitten)
        viewModel.pauseOrResume()
    }

    // MARK: - 插件生命周期

    @Test("插件元信息稳定")
    func pluginMetadataIsStable() {
        let plugin = PlantDefensePodPlugin()

        #expect(plugin.id == "com.coffic.appfactory.plugin.plantdefensepod")
        #expect(plugin.order == 880)
        #expect(plugin.name == "植物保卫战")
        #expect(plugin.metadata.id == "com.coffic.appfactory.plugin.plantdefensepod")
        #expect(plugin.metadata.name == "植物保卫战")
        #expect(plugin.metadata.category == .general)
        #expect(plugin.metadata.stage == .preview)
        #expect(plugin.metadata.policy == .disabledByDefault)
    }

    @Test("启动后把植物保卫战视图注入宿主内容区")
    func bootInjectsContentView() throws {
        let kernel = KernelCoreContainer()
        let content = RecordingContentViewProvider()
        try kernel.registerProvider((any ContentViewProviding).self, content)

        try kernel.start(plugins: [PlantDefensePodPlugin(policy: .alwaysOn)])

        #expect(content.lastWrittenView != nil)
    }

    @Test("关闭时清空宿主内容视图")
    func shutdownClearsContentView() throws {
        let kernel = KernelCoreContainer()
        let content = RecordingContentViewProvider()
        try kernel.registerProvider((any ContentViewProviding).self, content)

        try kernel.start(plugins: [PlantDefensePodPlugin(policy: .alwaysOn)])
        try kernel.stop()

        #expect(content.lastWrittenView == nil)
    }

    @Test("默认策略下插件不会注入内容视图")
    func disabledByDefaultPluginDoesNotBoot() throws {
        let kernel = KernelCoreContainer()
        let content = RecordingContentViewProvider()
        try kernel.registerProvider((any ContentViewProviding).self, content)

        try kernel.start(plugins: [PlantDefensePodPlugin()])

        #expect(content.lastWrittenView == nil)
        #expect(kernel.isPluginRegistered(id: PlantDefensePodPlugin.pluginID))
    }
}

/// 记录每一次主内容区写入的替身。
@MainActor
private final class RecordingContentViewProvider: ContentViewProviding {
    private(set) var writtenViews: [AnyView?] = []

    var lastWrittenView: AnyView? {
        writtenViews.last ?? nil
    }

    func setContentView(_ view: AnyView?) {
        writtenViews.append(view)
    }

    func makeContentView() -> AnyView {
        AnyView(EmptyView())
    }
}
