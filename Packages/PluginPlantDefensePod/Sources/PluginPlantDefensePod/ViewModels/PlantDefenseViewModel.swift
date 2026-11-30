import Foundation

@MainActor
final class PlantDefenseViewModel: ObservableObject {
    @Published private(set) var status: DefenseStatus = .ready
    @Published private(set) var sun = 150
    @Published private(set) var score = 0
    @Published private(set) var elapsed: TimeInterval = 0
    @Published private(set) var wave = 1
    @Published private(set) var plants: [PlantUnit] = []
    @Published private(set) var zombies: [ZombieUnit] = []
    @Published private(set) var projectiles: [ProjectileUnit] = []
    @Published private(set) var floatingSuns: [FloatingSun] = []
    @Published private(set) var selectedPlant: PlantKind = .sunflower
    @Published private(set) var cooldowns: [PlantKind: TimeInterval] = [:]
    @Published private(set) var message = "选择植物并守住草坪"
    @Published var difficulty: DefenseDifficulty = .normal {
        didSet {
            if oldValue != difficulty {
                newGame()
            }
        }
    }

    private var timer: Timer?
    private var lastTick = Date()
    private var nextZombieAt: TimeInterval = 2
    private var nextSkySunAt: TimeInterval = 7
    private var spawnedInWave = 0
    private var rng = SystemRandomNumberGenerator()

    var totalWaves: Int {
        PlantDefenseEngine.totalWaves(for: difficulty)
    }

    var progressText: String {
        "第 \(min(wave, totalWaves)) / \(totalWaves) 波"
    }

    var canStart: Bool {
        status == .ready || status == .won || status == .lost
    }

    init() {
        resetBoard()
    }

    func selectPlant(_ kind: PlantKind) {
        selectedPlant = kind
    }

    func newGame() {
        timer?.invalidate()
        resetBoard()
        status = .playing
        lastTick = Date()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    func pauseOrResume() {
        switch status {
        case .playing:
            status = .ready
            timer?.invalidate()
            timer = nil
            message = "已暂停"
        case .ready where !plants.isEmpty || !zombies.isEmpty:
            status = .playing
            lastTick = Date()
            timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
                Task { @MainActor in
                    self?.tick()
                }
            }
        default:
            newGame()
        }
    }

    /// 离开前台（来电、切后台等）时的共享生命周期入口：立即暂停对局。
    ///
    /// 游戏自带暂停 UI（侧栏“暂停/继续”按钮，pauseOrResume 对 `.ready` 且
    /// 有进度的局面会恢复计时），因此回到前台保持暂停，由玩家手动继续。
    /// 本 VM 没有任何存档/状态持久化 API（只有内存中的对局状态），故此处
    /// 仅暂停，不引入新的存档系统。
    func pauseForInterruption() {
        guard status == .playing else { return }
        status = .ready
        timer?.invalidate()
        timer = nil
        message = "已暂停"
    }

    func plant(at point: LawnPoint) {
        guard status == .playing else {
            message = "先开始游戏"
            return
        }
        guard plantAt(row: point.row, col: point.col) == nil else {
            message = "这里已经有植物"
            return
        }
        guard sun >= selectedPlant.cost else {
            message = "阳光不足"
            return
        }
        guard (cooldowns[selectedPlant] ?? 0) <= elapsed else {
            message = "植物还在冷却"
            return
        }

        sun -= selectedPlant.cost
        cooldowns[selectedPlant] = elapsed + selectedPlant.cooldown
        plants.append(
            PlantUnit(
                id: UUID(),
                kind: selectedPlant,
                row: point.row,
                col: point.col,
                health: selectedPlant.maxHealth,
                nextActionAt: elapsed + actionDelay(for: selectedPlant)
            )
        )
        message = "已种植 \(selectedPlant.title)"

        if selectedPlant == .cherryBomb {
            explodeCherry(at: point)
        }
    }

    func collectSun(_ id: UUID) {
        guard let index = floatingSuns.firstIndex(where: { $0.id == id }) else { return }
        sun += floatingSuns[index].value
        floatingSuns.remove(at: index)
    }

    func plantAt(row: Int, col: Int) -> PlantUnit? {
        plants.first { $0.row == row && $0.col == col }
    }

    func zombies(in row: Int) -> [ZombieUnit] {
        zombies.filter { $0.row == row }
    }

    func projectiles(in row: Int) -> [ProjectileUnit] {
        projectiles.filter { $0.row == row }
    }

    func suns(at row: Int, col: Int) -> [FloatingSun] {
        floatingSuns.filter { $0.row == row && $0.col == col }
    }

    func cooldownRatio(for kind: PlantKind) -> Double {
        let readyAt = cooldowns[kind] ?? 0
        guard readyAt > elapsed else { return 0 }
        return min(1, (readyAt - elapsed) / kind.cooldown)
    }

    private func resetBoard() {
        status = .ready
        sun = 150
        score = 0
        elapsed = 0
        wave = 1
        plants = []
        zombies = []
        projectiles = []
        floatingSuns = []
        selectedPlant = .sunflower
        cooldowns = [:]
        nextZombieAt = 2
        nextSkySunAt = 7
        spawnedInWave = 0
        message = "选择植物并守住草坪"
    }

    private func tick() {
        guard status == .playing else { return }
        let now = Date()
        let delta = min(0.08, now.timeIntervalSince(lastTick))
        lastTick = now
        elapsed += delta

        spawnZombiesIfNeeded()
        dropSkySunIfNeeded()
        updatePlants()
        updateProjectiles(delta: delta)
        updateZombies(delta: delta)
        cleanupExpiredSuns()
        evaluateEndState()
    }

    private func spawnZombiesIfNeeded() {
        guard elapsed >= nextZombieAt, wave <= totalWaves else { return }
        let row = Int.random(in: 0..<PlantDefenseEngine.rows, using: &rng)
        let kind = PlantDefenseEngine.zombieKind(for: wave)
        zombies.append(
            ZombieUnit(
                id: UUID(),
                kind: kind,
                row: row,
                x: Double(PlantDefenseEngine.columns) + 0.42,
                health: kind.maxHealth * (difficulty == .hard ? 1.12 : 1),
                biteCooldown: 0
            )
        )
        spawnedInWave += 1
        let waveQuota = 4 + wave
        if spawnedInWave >= waveQuota {
            wave += 1
            spawnedInWave = 0
            nextZombieAt = elapsed + 4.5
            if wave <= totalWaves {
                message = "第 \(wave) 波正在接近"
            }
        } else {
            nextZombieAt = elapsed + PlantDefenseEngine.zombieSpawnInterval(for: wave)
        }
    }

    private func dropSkySunIfNeeded() {
        guard elapsed >= nextSkySunAt else { return }
        floatingSuns.append(
            FloatingSun(
                id: UUID(),
                row: Int.random(in: 0..<PlantDefenseEngine.rows, using: &rng),
                col: Int.random(in: 0..<PlantDefenseEngine.columns, using: &rng),
                value: 25,
                expiresAt: elapsed + 8
            )
        )
        nextSkySunAt = elapsed + 7.5
    }

    private func updatePlants() {
        for index in plants.indices {
            guard plants[index].nextActionAt <= elapsed else { continue }
            switch plants[index].kind {
            case .sunflower:
                floatingSuns.append(
                    FloatingSun(
                        id: UUID(),
                        row: plants[index].row,
                        col: plants[index].col,
                        value: 25,
                        expiresAt: elapsed + 10
                    )
                )
                plants[index].nextActionAt = elapsed + 9
            case .peaShooter:
                let hasTarget = zombies.contains { $0.row == plants[index].row && $0.x > Double(plants[index].col) }
                if hasTarget {
                    projectiles.append(
                        ProjectileUnit(
                            id: UUID(),
                            row: plants[index].row,
                            x: Double(plants[index].col) + 0.55,
                            damage: 34
                        )
                    )
                    plants[index].nextActionAt = elapsed + 1.25
                }
            case .wallNut:
                plants[index].nextActionAt = elapsed + 60
            case .cherryBomb:
                break
            }
        }
    }

    private func updateProjectiles(delta: TimeInterval) {
        for index in projectiles.indices {
            projectiles[index].x += 4.8 * delta
        }

        var removedProjectiles = Set<UUID>()
        for projectile in projectiles {
            guard let zombieIndex = zombies
                .indices
                .filter({ zombies[$0].row == projectile.row && abs(zombies[$0].x - projectile.x) < 0.28 })
                .min(by: { zombies[$0].x < zombies[$1].x }) else { continue }
            zombies[zombieIndex].health -= projectile.damage
            removedProjectiles.insert(projectile.id)
        }

        projectiles.removeAll { removedProjectiles.contains($0.id) || $0.x > Double(PlantDefenseEngine.columns) + 0.8 }
        removeDeadZombies()
    }

    private func updateZombies(delta: TimeInterval) {
        for index in zombies.indices {
            if let plantIndex = frontPlantIndex(for: zombies[index]) {
                if zombies[index].biteCooldown <= elapsed {
                    plants[plantIndex].health -= 28
                    zombies[index].biteCooldown = elapsed + 0.75
                }
            } else {
                zombies[index].x -= zombies[index].kind.speed * difficulty.speedMultiplier * delta
            }
        }

        plants.removeAll { $0.health <= 0 }
        if zombies.contains(where: { $0.x < -0.25 }) {
            status = .lost
            timer?.invalidate()
            message = "防线被突破"
        }
    }

    private func frontPlantIndex(for zombie: ZombieUnit) -> Int? {
        plants.indices.first { index in
            plants[index].row == zombie.row && abs(Double(plants[index].col) - zombie.x) < 0.34
        }
    }

    private func explodeCherry(at point: LawnPoint) {
        let affected = zombies.indices.filter { index in
            abs(zombies[index].row - point.row) <= 1 && abs(zombies[index].x - Double(point.col)) <= 1.35
        }
        for index in affected {
            zombies[index].health -= 900
        }
        plants.removeAll { $0.row == point.row && $0.col == point.col && $0.kind == .cherryBomb }
        removeDeadZombies()
        message = "樱桃炸弹清理了附近区域"
    }

    private func removeDeadZombies() {
        let defeated = zombies.filter { $0.health <= 0 }
        if !defeated.isEmpty {
            score += defeated.reduce(0) { $0 + PlantDefenseEngine.scoreForZombie($1) }
            sun += defeated.count * 10
        }
        zombies.removeAll { $0.health <= 0 }
    }

    private func cleanupExpiredSuns() {
        floatingSuns.removeAll { $0.expiresAt <= elapsed }
    }

    private func evaluateEndState() {
        guard status == .playing else { return }
        if wave > totalWaves, spawnedInWave == 0, zombies.isEmpty {
            status = .won
            timer?.invalidate()
            message = "所有波次已清除"
        }
    }

    private func actionDelay(for kind: PlantKind) -> TimeInterval {
        switch kind {
        case .sunflower: 4
        case .peaShooter: 0.8
        case .wallNut: 60
        case .cherryBomb: 0
        }
    }
}
