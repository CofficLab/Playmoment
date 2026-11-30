import Foundation
import Testing

@testable import PluginHuluPlanetPod

/// 地图生成：尺寸、地形与初始建筑
@Suite("HuluPlanetEngine / 地图生成")
struct HuluPlanetEngineMapTests {
    @Test("地图为 10x10 共 100 格")
    func mapSizeIsCorrect() {
        let tiles = HuluPlanetEngine.makeInitialTiles()

        #expect(HuluPlanetEngine.mapSize == 10)
        #expect(tiles.count == 100)
    }

    @Test("每格坐标唯一且覆盖全部行列")
    func coordinatesAreUniqueAndComplete() {
        let coordinates = HuluPlanetEngine.makeInitialTiles().map(\.coordinate)

        #expect(Set(coordinates).count == 100)
        for row in 0..<HuluPlanetEngine.mapSize {
            for column in 0..<HuluPlanetEngine.mapSize {
                #expect(
                    coordinates.contains(PlanetCoordinate(row: row, column: column)),
                    "缺少坐标 (\(row),\(column))"
                )
            }
        }
    }

    @Test("解锁区为左上 7x7，其余锁定")
    func unlockRegionIsTopLeftSevenBySeven() {
        for tile in HuluPlanetEngine.makeInitialTiles() {
            let expected = tile.coordinate.row < 7 && tile.coordinate.column < 7
            #expect(tile.isUnlocked == expected, "坐标 \(tile.coordinate) 的解锁状态不符")
        }
    }

    @Test("初始只有广场一座建筑，位于 (3,3)")
    func starterBuildingIsPlazaOnly() throws {
        let tiles = HuluPlanetEngine.makeInitialTiles()
        let buildings = tiles.compactMap(\.building)

        #expect(buildings.count == 1)
        #expect(buildings.first == .plaza)

        let plaza = try #require(tiles.first { $0.building == .plaza })
        #expect(plaza.coordinate == PlanetCoordinate(row: 3, column: 3))
    }

    @Test("地形分区互不重叠")
    func terrainRegionsDoNotOverlap() {
        #expect(
            HuluPlanetEngine.rainbowForestCoordinates.isDisjoint(with: HuluPlanetEngine.starlightCoastCoordinates),
            "森林与海岸区域重叠"
        )
        #expect(!HuluPlanetEngine.rainbowForestCoordinates.isEmpty)
        #expect(!HuluPlanetEngine.starlightCoastCoordinates.isEmpty)
    }

    @Test("特殊区域坐标均在地图内")
    func specialRegionsStayOnMap() {
        let special = HuluPlanetEngine.rainbowForestCoordinates
            .union(HuluPlanetEngine.starlightCoastCoordinates)

        for coordinate in special {
            #expect(coordinate.row >= 0 && coordinate.row < HuluPlanetEngine.mapSize)
            #expect(coordinate.column >= 0 && coordinate.column < HuluPlanetEngine.mapSize)
        }
    }

    @Test("森林入口属于森林区，星光港口属于海岸区")
    func entranceBelongsToItsRegion() {
        #expect(HuluPlanetEngine.rainbowForestCoordinates.contains(HuluPlanetEngine.rainbowForestEntrance))
        #expect(HuluPlanetEngine.starlightCoastCoordinates.contains(HuluPlanetEngine.starlightPortCoordinate))
    }

    @Test("森林入口地形为森林，海岸坐标地形为沙地")
    func terrainMatchesRegion() {
        let byCoordinate = Dictionary(
            uniqueKeysWithValues: HuluPlanetEngine.makeInitialTiles().map { ($0.coordinate, $0) }
        )

        #expect(byCoordinate[HuluPlanetEngine.rainbowForestEntrance]?.terrain == .forest)
        #expect(byCoordinate[HuluPlanetEngine.starlightPortCoordinate]?.terrain == .sand)
    }

    @Test("锁定区地形为尘土，但森林与海岸区域优先")
    func lockedRegionIsDustExceptSpecialAreas() {
        // terrain 的判定顺序为：森林 → 海岸 → 尘土 → 湖泊 → 晶石 → 草地。
        // 因此锁定区并非清一色尘土：落在森林/海岸集合内的格子保留自身地形。
        for tile in HuluPlanetEngine.makeInitialTiles() where !tile.isUnlocked {
            let coordinate = tile.coordinate

            if HuluPlanetEngine.rainbowForestCoordinates.contains(coordinate) {
                #expect(tile.terrain == .forest, "森林区坐标 \(coordinate) 地形应为森林")
            } else if HuluPlanetEngine.starlightCoastCoordinates.contains(coordinate) {
                #expect(tile.terrain == .sand, "海岸区坐标 \(coordinate) 地形应为沙地")
            } else {
                #expect(tile.terrain == .dust, "普通锁定区坐标 \(coordinate) 地形应为尘土")
            }
        }
    }

    @Test("森林与海岸区域完全落在锁定区内")
    func specialRegionsAreAllLocked() {
        for coordinate in HuluPlanetEngine.rainbowForestCoordinates {
            #expect(
                HuluPlanetEngine.makeInitialTiles().first { $0.coordinate == coordinate }?.isUnlocked == false,
                "森林坐标 \(coordinate) 应为锁定"
            )
        }
        for coordinate in HuluPlanetEngine.starlightCoastCoordinates {
            #expect(
                HuluPlanetEngine.makeInitialTiles().first { $0.coordinate == coordinate }?.isUnlocked == false,
                "海岸坐标 \(coordinate) 应为锁定"
            )
        }
    }

    @Test("每格地形均为合法取值")
    func terrainValuesAreValid() {
        for tile in HuluPlanetEngine.makeInitialTiles() {
            #expect(TerrainKind.allCases.contains(tile.terrain))
        }
    }
}

/// 邻接关系
@Suite("HuluPlanetEngine / 邻接")
struct HuluPlanetEngineNeighborTests {
    @Test("内部格有 4 个邻居")
    func interiorHasFourNeighbors() {
        #expect(HuluPlanetEngine.neighbors(of: PlanetCoordinate(row: 5, column: 5)).count == 4)
    }

    @Test("角落格只有 2 个邻居")
    func cornerHasTwoNeighbors() {
        #expect(HuluPlanetEngine.neighbors(of: PlanetCoordinate(row: 0, column: 0)).count == 2)
        #expect(HuluPlanetEngine.neighbors(of: PlanetCoordinate(row: 9, column: 9)).count == 2)
    }

    @Test("边缘非角落格有 3 个邻居")
    func edgeHasThreeNeighbors() {
        #expect(HuluPlanetEngine.neighbors(of: PlanetCoordinate(row: 0, column: 5)).count == 3)
        #expect(HuluPlanetEngine.neighbors(of: PlanetCoordinate(row: 5, column: 0)).count == 3)
        #expect(HuluPlanetEngine.neighbors(of: PlanetCoordinate(row: 9, column: 5)).count == 3)
        #expect(HuluPlanetEngine.neighbors(of: PlanetCoordinate(row: 5, column: 9)).count == 3)
    }

    @Test("所有邻居都在地图内且与自身正交相邻")
    func neighborsAreOrthogonalAndOnMap() {
        for row in 0..<HuluPlanetEngine.mapSize {
            for column in 0..<HuluPlanetEngine.mapSize {
                let origin = PlanetCoordinate(row: row, column: column)
                for neighbor in HuluPlanetEngine.neighbors(of: origin) {
                    #expect(neighbor.row >= 0 && neighbor.row < HuluPlanetEngine.mapSize)
                    #expect(neighbor.column >= 0 && neighbor.column < HuluPlanetEngine.mapSize)
                    let distance = abs(neighbor.row - origin.row) + abs(neighbor.column - origin.column)
                    #expect(distance == 1, "(\(origin)) 与 (\(neighbor)) 非正交相邻")
                }
            }
        }
    }

    @Test("邻接关系对称")
    func neighborRelationIsSymmetric() {
        for row in 0..<HuluPlanetEngine.mapSize {
            for column in 0..<HuluPlanetEngine.mapSize {
                let origin = PlanetCoordinate(row: row, column: column)
                for neighbor in HuluPlanetEngine.neighbors(of: origin) {
                    #expect(
                        HuluPlanetEngine.neighbors(of: neighbor).contains(origin),
                        "邻接不对称：(\(origin)) → (\(neighbor))"
                    )
                }
            }
        }
    }

    @Test("邻居坐标互不重复")
    func neighborsAreDistinct() {
        for row in 0..<HuluPlanetEngine.mapSize {
            for column in 0..<HuluPlanetEngine.mapSize {
                let neighbors = HuluPlanetEngine.neighbors(of: PlanetCoordinate(row: row, column: column))
                #expect(Set(neighbors).count == neighbors.count)
            }
        }
    }

    @Test("地图外坐标只返回落在地图内的邻居")
    func outOfMapCoordinateFiltersNeighbors() {
        // neighbors 只过滤结果坐标，不校验起点是否在图内：
        // (-1,0) 的下邻居 (0,0) 合法，故仍会返回。
        #expect(HuluPlanetEngine.neighbors(of: PlanetCoordinate(row: -1, column: 0)) == [PlanetCoordinate(row: 0, column: 0)])
        #expect(HuluPlanetEngine.neighbors(of: PlanetCoordinate(row: 0, column: -1)) == [PlanetCoordinate(row: 0, column: 0)])
        #expect(HuluPlanetEngine.neighbors(of: PlanetCoordinate(row: 10, column: 0)) == [PlanetCoordinate(row: 9, column: 0)])
        #expect(HuluPlanetEngine.neighbors(of: PlanetCoordinate(row: 0, column: 10)) == [PlanetCoordinate(row: 0, column: 9)])
    }

    @Test("距离过远的地图外坐标没有有效邻居")
    func farOutOfMapCoordinateHasNoNeighbors() {
        #expect(HuluPlanetEngine.neighbors(of: PlanetCoordinate(row: -5, column: -5)).isEmpty)
        #expect(HuluPlanetEngine.neighbors(of: PlanetCoordinate(row: 20, column: 20)).isEmpty)
    }
}

/// 建筑统计与连通性
@Suite("HuluPlanetEngine / 建筑与连通")
struct HuluPlanetEngineConnectivityTests {
    @Test("按类型统计建筑数量")
    func countsBuildingsByKind() {
        let tiles = PlanetLayout.tiles(["PRH", "RRR", "GGA"])

        #expect(HuluPlanetEngine.count(.road, in: tiles) == 4)
        #expect(HuluPlanetEngine.count(.house, in: tiles) == 1)
        #expect(HuluPlanetEngine.count(.garden, in: tiles) == 2)
        #expect(HuluPlanetEngine.count(.bakery, in: tiles) == 1)
        #expect(HuluPlanetEngine.count(.plaza, in: tiles) == 1)
        #expect(HuluPlanetEngine.count(.energyStation, in: tiles) == 0)
    }

    @Test("空地图所有计数为零")
    func emptyMapCountsZero() {
        #expect(HuluPlanetEngine.count(.road, in: []) == 0)
        #expect(HuluPlanetEngine.count(.plaza, in: []) == 0)
    }

    @Test("星路与泡泡桥都计入道路总数")
    func summaryCountsRoadsAndBridgesTogether() {
        let summary = HuluPlanetEngine.summary(for: PlanetLayout.tiles(["RRB", "...", "..."]))

        #expect(summary.roads == 3, "星路 2 + 泡泡桥 1 = 3")
        #expect(summary.houses == 0)
        #expect(summary.shops == 0)
        #expect(summary.gardens == 0)
    }

    @Test("紧邻广场的建筑算作已连通")
    func buildingAdjacentToPlazaIsConnected() {
        let tiles = PlanetLayout.tiles(["PRH", "...", "..."])

        #expect(
            HuluPlanetEngine.connectedBuildingCoordinates(in: tiles)
                .contains(PlanetCoordinate(row: 0, column: 2)),
            "广场右侧的房子应连通"
        )
    }

    @Test("远离广场的建筑不算连通")
    func distantBuildingIsNotConnected() {
        let tiles = PlanetLayout.tiles(["P...", "....", "...H"])

        #expect(
            HuluPlanetEngine.connectedBuildingCoordinates(in: tiles).isEmpty,
            "无星路连接时不应有连通建筑"
        )
    }

    @Test("经由星路串联的建筑算作连通")
    func buildingConnectedViaRoadIsConnected() {
        // 广场 (0,0) → 星路 (1,0)(1,1) → 房子 (2,1) 紧邻星路
        let tiles = PlanetLayout.tiles(["P..", "RR.", ".H."])
        let connected = HuluPlanetEngine.connectedBuildingCoordinates(in: tiles)

        #expect(
            connected.contains(PlanetCoordinate(row: 2, column: 1)),
            "经星路串联的房子应连通"
        )
    }

    @Test("经由泡泡桥串联的建筑同样连通")
    func bridgeAlsoCarriesConnectivity() {
        let tiles = PlanetLayout.tiles(["P..", "RB.", ".H."])

        #expect(
            HuluPlanetEngine.connectedBuildingCoordinates(in: tiles)
                .contains(PlanetCoordinate(row: 2, column: 1))
        )
    }

    @Test("道路被截断时远端建筑不连通")
    func disconnectedRoadSplitsCity() {
        // 房子 (2,1) 与任何道路都不相邻：广场到房子之间没有通路
        let tiles = PlanetLayout.tiles(["P..", "R..", ".H."])

        #expect(
            HuluPlanetEngine.connectedBuildingCoordinates(in: tiles).isEmpty,
            "无道路相连的房子不应算连通"
        )
    }

    @Test("对角相邻不足以连通，必须正交紧邻道路")
    func diagonalAdjacencyIsNotEnough() {
        // 房子 (1,1) 与广场 (0,0) 只对角相邻，与道路 (1,0) 正交相邻才连通
        let diagonalOnly = PlanetLayout.tiles([".P", "..", "H."])
        #expect(
            HuluPlanetEngine.connectedBuildingCoordinates(in: diagonalOnly).isEmpty,
            "仅对角相邻不应连通"
        )

        let orthogonal = PlanetLayout.tiles(["P.", "H."])
        #expect(
            HuluPlanetEngine.connectedBuildingCoordinates(in: orthogonal)
                .contains(PlanetCoordinate(row: 1, column: 0)),
            "正交紧邻广场应连通"
        )
    }

    @Test("星路与广场自身不计入连通建筑数")
    func roadsAndPlazaAreNotCountedAsConnected() {
        let tiles = PlanetLayout.tiles(["PRR", "...", "..."])

        #expect(
            HuluPlanetEngine.connectedBuildingCoordinates(in: tiles).isEmpty,
            "仅星路时连通建筑数为 0"
        )
    }

    @Test("锁定地块不参与连通扩散")
    func lockedTilesDoNotCarryConnectivity() {
        // 星路所在格全部锁定，通路被切断
        let locked: Set<PlanetCoordinate> = [
            PlanetCoordinate(row: 0, column: 1),
            PlanetCoordinate(row: 0, column: 2),
        ]
        let tiles = PlanetLayout.tiles(["PR.H", ".....", "......"], locked: locked)

        #expect(
            HuluPlanetEngine.connectedBuildingCoordinates(in: tiles).isEmpty,
            "锁定格不参与连通时，远端房子不应连通"
        )
    }

    @Test("建筑格锁定与否不影响连通判定，只看邻居是否已连上")
    func buildingTileLockStateDoesNotAffectConnectivity() {
        // 连通算法只要求「建筑格的某个邻居属于已连通道路/广场集合」，
        // 并不检查建筑格自身是否解锁。因此锁定建筑格仍会被判为连通——
        // 这是当前实现的行为，此处按事实锁定以防回归。
        let houseCoordinate = PlanetCoordinate(row: 0, column: 2)
        let unlocked = PlanetLayout.tiles(["PRH", ".....", "......"])
        let locked = PlanetLayout.tiles(["PRH", ".....", "......"], locked: [houseCoordinate])

        #expect(HuluPlanetEngine.connectedBuildingCoordinates(in: unlocked).contains(houseCoordinate))
        #expect(HuluPlanetEngine.connectedBuildingCoordinates(in: locked).contains(houseCoordinate))
    }

    @Test("无广场时没有连通建筑")
    func noPlazaMeansNoConnectivity() {
        let tiles = PlanetLayout.tiles(["RRR", "RRH", "RRR"])

        #expect(HuluPlanetEngine.connectedBuildingCoordinates(in: tiles).isEmpty)
    }

    @Test("全解锁的空地地图无连通建筑")
    func emptyLayoutHasNoConnectivity() {
        #expect(HuluPlanetEngine.connectedBuildingCoordinates(in: PlanetLayout.tiles(["...", "...", "..."])).isEmpty)
    }

    @Test("城市汇总与逐项统计一致")
    func summaryMatchesIndividualCounts() {
        let tiles = PlanetLayout.tiles(["PRH", "RBG", "H.."])
        let summary = HuluPlanetEngine.summary(for: tiles)

        #expect(summary.roads == HuluPlanetEngine.count(.road, in: tiles) + HuluPlanetEngine.count(.bridge, in: tiles))
        #expect(summary.houses == HuluPlanetEngine.count(.house, in: tiles))
        #expect(summary.shops == HuluPlanetEngine.count(.bakery, in: tiles))
        #expect(summary.gardens == HuluPlanetEngine.count(.garden, in: tiles))
        #expect(summary.connectedBuildings == HuluPlanetEngine.connectedBuildingCoordinates(in: tiles).count)
    }

    @Test("初始地图只有广场，连通建筑数为 0")
    func initialMapHasNoConnectedBuildings() {
        #expect(
            HuluPlanetEngine.connectedBuildingCoordinates(in: HuluPlanetEngine.makeInitialTiles()).isEmpty
        )
    }
}

/// 任务与需求判定
@Suite("HuluPlanetEngine / 任务判定")
struct HuluPlanetEngineQuestTests {
    @Test("建造数量达标即完成")
    func buildRequirementSatisfiedByCount() {
        let tiles = PlanetLayout.tiles(["RRHH", "...."])

        #expect(
            HuluPlanetEngine.isRequirementComplete(
                QuestRequirement.build(.house, count: 2), tiles: tiles, wallet: PlanetLayout.emptyWallet()
            )
        )
        #expect(
            HuluPlanetEngine.isRequirementComplete(
                QuestRequirement.build(.house, count: 3), tiles: tiles, wallet: PlanetLayout.emptyWallet()
            ) == false
        )
    }

    @Test("数量为 0 的建造需求恒满足")
    func zeroBuildRequirementAlwaysSatisfied() {
        #expect(
            HuluPlanetEngine.isRequirementComplete(
                QuestRequirement.build(.road, count: 0), tiles: [], wallet: PlanetLayout.emptyWallet()
            )
        )
    }

    @Test("连通需求要求建筑已连通")
    func connectRequirementNeedsConnectivity() {
        let connected = PlanetLayout.tiles(["PAR", "..."])
        let isolated = PlanetLayout.tiles(["P.A", "..."])

        #expect(
            HuluPlanetEngine.isRequirementComplete(
                .connect(.bakery), tiles: connected, wallet: PlanetLayout.emptyWallet()
            )
        )
        #expect(
            HuluPlanetEngine.isRequirementComplete(
                .connect(.bakery), tiles: isolated, wallet: PlanetLayout.emptyWallet()
            ) == false
        )
    }

    @Test("爱心需求按钱包余额判定")
    func collectHeartsRequirementUsesWallet() {
        let rich = ResourceWallet(hearts: 10)
        let poor = ResourceWallet(hearts: 2)

        #expect(HuluPlanetEngine.isRequirementComplete(.collectHearts(8), tiles: [], wallet: rich))
        #expect(HuluPlanetEngine.isRequirementComplete(.collectHearts(8), tiles: [], wallet: poor) == false)
        #expect(HuluPlanetEngine.isRequirementComplete(.collectHearts(2), tiles: [], wallet: poor))
    }

    @Test("四类任务复用同一需求判定")
    func allTaskKindsShareRequirementLogic() {
        let tiles = PlanetLayout.tiles(["PRHA", "...."])
        let wallet = ResourceWallet(hearts: 5)
        let requirement = QuestRequirement.build(.house, count: 1)

        let quest = Quest(id: "q", title: "任务", requirement: requirement, reward: PlanetLayout.emptyWallet())
        let daily = DailyTask(id: "d", title: "日常", requirement: requirement, reward: PlanetLayout.emptyWallet())
        let weekly = WeeklyTask(
            id: "w", themeTitle: "主题", title: "每周",
            requirement: requirement, reward: PlanetLayout.emptyWallet()
        )
        let coop = ParentCoopTask(
            id: "c", title: "协作", prompt: "提示",
            requirement: requirement, reward: PlanetLayout.emptyWallet()
        )

        #expect(HuluPlanetEngine.isQuestComplete(quest, tiles: tiles, wallet: wallet))
        #expect(HuluPlanetEngine.isDailyTaskComplete(daily, tiles: tiles, wallet: wallet))
        #expect(HuluPlanetEngine.isWeeklyTaskComplete(weekly, tiles: tiles, wallet: wallet))
        #expect(HuluPlanetEngine.isParentCoopTaskReady(coop, tiles: tiles, wallet: wallet))
    }

    @Test("初始任务 ID 唯一且文案齐备")
    func initialQuestsAreWellFormed() {
        let quests = HuluPlanetEngine.makeInitialQuests()

        #expect(!quests.isEmpty)
        #expect(Set(quests.map(\.id)).count == quests.count)

        for quest in quests {
            #expect(!quest.title.isEmpty, "任务 \(quest.id) 缺少标题")
            #expect(quest.isCompleted == false, "初始任务不应标记完成")
        }
    }

    @Test("初始任务覆盖建造、连通与收集三种需求")
    func initialQuestsCoverAllRequirementKinds() {
        var hasBuild = false
        var hasConnect = false
        var hasHearts = false

        for quest in HuluPlanetEngine.makeInitialQuests() {
            switch quest.requirement {
            case .build: hasBuild = true
            case .connect: hasConnect = true
            case .collectHearts: hasHearts = true
            }
        }

        #expect(hasBuild)
        #expect(hasConnect)
        #expect(hasHearts)
    }

    @Test("任务奖励均非全零")
    func questsHaveRewards() {
        for quest in HuluPlanetEngine.makeInitialQuests() {
            let reward = quest.reward
            let total = reward.coins + reward.energy + reward.hearts + reward.materials
            #expect(total > 0, "任务 \(quest.id) 奖励全为零")
        }
    }

    @Test("亲子协作任务 ID 唯一且带家长提示")
    func parentCoopTasksAreWellFormed() {
        let tasks = HuluPlanetEngine.makeParentCoopTasks()

        #expect(!tasks.isEmpty)
        #expect(Set(tasks.map(\.id)).count == tasks.count)
        for task in tasks {
            #expect(!task.title.isEmpty, "协作任务 \(task.id) 缺少标题")
            #expect(!task.prompt.isEmpty, "协作任务 \(task.id) 缺少家长提示")
            #expect(task.isReadyForParent == false)
            #expect(task.isCompleted == false)
        }
    }

    @Test("初始居民姓名唯一且幸福值合理")
    func initialResidentsAreWellFormed() {
        let residents = HuluPlanetEngine.makeInitialResidents()

        #expect(!residents.isEmpty)
        #expect(Set(residents.map(\.name)).count == residents.count)
        for resident in residents {
            #expect(!resident.name.isEmpty)
            #expect(resident.happiness >= 0 && resident.happiness <= 100, "\(resident.name) 的幸福值越界")
            #expect(Set(BuildingKind.allCases).contains(resident.favoritePlace))
        }
    }

    @Test("居民构造每次生成唯一 ID")
    func residentsGetUniqueIdentifiers() {
        let first = Resident(name: "噜噜", favoritePlace: .garden, happiness: 60)
        let second = Resident(name: "噜噜", favoritePlace: .garden, happiness: 60)

        #expect(first.id != second.id)
        #expect(first.name == second.name)
    }
}
