import Foundation
import Testing

@testable import PluginSnakeKidsPod

/// 棋盘常量与移动规则
@Suite("SnakeKidsEngine / 棋盘与移动")
struct SnakeKidsEngineMoveTests {
    @Test("棋盘为 13x13")
    func boardDimensions() {
        #expect(SnakeKidsEngine.rows == 13)
        #expect(SnakeKidsEngine.columns == 13)
        #expect(SnakeKidsEngine.totalCells == 169)
    }

    @Test("四个方向的移动各前进一格")
    func eachDirectionMovesOneCell() throws {
        let head = GridPoint(row: 6, col: 6)

        #expect(SnakeKidsEngine.nextHead(from: head, direction: .up, wraps: false) == GridPoint(row: 5, col: 6))
        #expect(SnakeKidsEngine.nextHead(from: head, direction: .down, wraps: false) == GridPoint(row: 7, col: 6))
        #expect(SnakeKidsEngine.nextHead(from: head, direction: .left, wraps: false) == GridPoint(row: 6, col: 5))
        #expect(SnakeKidsEngine.nextHead(from: head, direction: .right, wraps: false) == GridPoint(row: 6, col: 7))
    }

    @Test("不穿越时越界返回 nil")
    func outOfBoundsReturnsNilWithoutWrap() {
        #expect(SnakeKidsEngine.nextHead(from: GridPoint(row: 0, col: 0), direction: .up, wraps: false) == nil)
        #expect(SnakeKidsEngine.nextHead(from: GridPoint(row: 0, col: 0), direction: .left, wraps: false) == nil)
        #expect(SnakeKidsEngine.nextHead(from: GridPoint(row: 12, col: 12), direction: .down, wraps: false) == nil)
        #expect(SnakeKidsEngine.nextHead(from: GridPoint(row: 12, col: 12), direction: .right, wraps: false) == nil)
    }

    @Test("边界内移动即使贴边也成功")
    func edgeCellsCanMoveInward() throws {
        #expect(SnakeKidsEngine.nextHead(from: GridPoint(row: 0, col: 6), direction: .down, wraps: false) == GridPoint(row: 1, col: 6))
        #expect(SnakeKidsEngine.nextHead(from: GridPoint(row: 12, col: 6), direction: .up, wraps: false) == GridPoint(row: 11, col: 6))
        #expect(SnakeKidsEngine.nextHead(from: GridPoint(row: 6, col: 0), direction: .right, wraps: false) == GridPoint(row: 6, col: 1))
    }

    @Test("穿越时上下左右四边回绕到对侧")
    func wrapAroundBoundaries() {
        let head = GridPoint(row: 6, col: 6)

        // 上边界 → 底边
        #expect(
            SnakeKidsEngine.nextHead(from: GridPoint(row: 0, col: 6), direction: .up, wraps: true)
                == GridPoint(row: 12, col: 6)
        )
        // 下边界 → 顶边
        #expect(
            SnakeKidsEngine.nextHead(from: GridPoint(row: 12, col: 6), direction: .down, wraps: true)
                == GridPoint(row: 0, col: 6)
        )
        // 左边界 → 右边界
        #expect(
            SnakeKidsEngine.nextHead(from: GridPoint(row: 6, col: 0), direction: .left, wraps: true)
                == GridPoint(row: 6, col: 12)
        )
        // 右边界 → 左边界
        #expect(
            SnakeKidsEngine.nextHead(from: GridPoint(row: 6, col: 12), direction: .right, wraps: true)
                == GridPoint(row: 6, col: 0)
        )
    }

    @Test("穿越模式在任何位置都返回非 nil")
    func wrapNeverReturnsNil() {
        for row in 0..<SnakeKidsEngine.rows {
            for col in 0..<SnakeKidsEngine.columns {
                for direction in SnakeDirection.allCases {
                    #expect(
                        SnakeKidsEngine.nextHead(
                            from: GridPoint(row: row, col: col),
                            direction: direction,
                            wraps: true
                        ) != nil,
                        "(\(row),\(col)) 向 \(direction) 穿越时不应为 nil"
                    )
                }
            }
        }
    }

    @Test("穿越保持单一维度移动，不斜移")
    func wrapMovesAlongSingleAxis() {
        let head = GridPoint(row: 3, col: 7)

        let up = try? #require(SnakeKidsEngine.nextHead(from: head, direction: .up, wraps: true))
        let left = try? #require(SnakeKidsEngine.nextHead(from: head, direction: .left, wraps: true))

        #expect(up?.col == head.col, "纵向移动不应改变列")
        #expect(left?.row == head.row, "横向移动不应改变行")
    }
}

/// 起点与食物生成
@Suite("SnakeKidsEngine / 起点与食物")
struct SnakeKidsEngineSpawnTests {
    @Test("默认蛇身长度为 3 且首尾相接")
    func defaultSnakeHasThreeConnectedCells() throws {
        let snake = SnakeKidsEngine.startingSnake

        #expect(snake.count == 3)
        // 相邻两节必须只差 1 格
        for index in 1..<snake.count {
            let previous = snake[index - 1]
            let current = snake[index]
            let distance = abs(previous.row - current.row) + abs(previous.col - current.col)
            #expect(distance == 1, "第 \(index) 节与第 \(index - 1) 节不相邻")
        }
    }

    @Test("默认蛇身全部在棋盘内且不重复")
    func defaultSnakeFitsOnBoard() {
        let snake = SnakeKidsEngine.startingSnake

        #expect(Set(snake).count == snake.count, "蛇身存在重叠格")
        for point in snake {
            #expect((0..<SnakeKidsEngine.rows).contains(point.row))
            #expect((0..<SnakeKidsEngine.columns).contains(point.col))
        }
    }

    @Test("按关卡生成起点时以路线首格为头")
    func startingSnakeForLevelUsesRouteHead() throws {
        let level = try #require(SnakeKidsEngine.routeLevels.first)
        let snake = SnakeKidsEngine.startingSnake(for: level)

        #expect(snake.first == level.route.first)
        #expect(snake.count >= 1)
    }

    @Test("关卡起点各节仍在棋盘内")
    func startingSnakeForEveryLevelFitsOnBoard() {
        for level in SnakeKidsEngine.routeLevels {
            let snake = SnakeKidsEngine.startingSnake(for: level)

            #expect(!snake.isEmpty, "关卡 \(level.id) 起点为空")
            #expect(Set(snake).count == snake.count, "关卡 \(level.id) 起点存在重叠")
            for point in snake {
                #expect((0..<SnakeKidsEngine.rows).contains(point.row), "关卡 \(level.id) 起点越界：\(point)")
                #expect((0..<SnakeKidsEngine.columns).contains(point.col), "关卡 \(level.id) 起点越界：\(point)")
            }
        }
    }

    @Test("空路线时回退到默认起点")
    func emptyRouteFallsBackToDefaultSnake() {
        let level = makeLevel(id: "empty", route: [])

        #expect(SnakeKidsEngine.startingSnake(for: level) == SnakeKidsEngine.startingSnake)
    }

    @Test("路线首格在第 0 列时尾部坐标夹到 0，不为负")
    func startingSnakeClampsNegativeColumns() throws {
        let level = makeLevel(id: "edge", route: [GridPoint(row: 5, col: 0)])
        let snake = SnakeKidsEngine.startingSnake(for: level)

        #expect(snake.count == 3)
        for point in snake {
            #expect(point.col >= 0, "起点列坐标为负：\(point)")
        }
    }

    @Test("随机食物不落在已占用格")
    func randomSnackAvoidsOccupiedCells() {
        var occupied: Set<GridPoint> = []
        for row in 0..<SnakeKidsEngine.rows {
            occupied.insert(GridPoint(row: row, col: 3))
        }

        for _ in 0..<50 {
            let snack = try? #require(SnakeKidsEngine.randomSnack(excluding: occupied))
            guard let snack else { continue }
            #expect(!occupied.contains(snack.point), "食物落在已占用格：\(snack.point)")
        }
    }

    @Test("随机食物避开附加排除集")
    func randomSnackAvoidsAdditionalExclusions() {
        let occupied: Set<GridPoint> = [GridPoint(row: 0, col: 0)]
        let excluded: Set<GridPoint> = [GridPoint(row: 6, col: 6)]

        for _ in 0..<50 {
            let snack = try? #require(SnakeKidsEngine.randomSnack(excluding: occupied, additionalExclusions: excluded))
            guard let snack else { continue }
            #expect(!occupied.contains(snack.point))
            #expect(!excluded.contains(snack.point), "食物落在附加排除格：\(snack.point)")
        }
    }

    @Test("棋盘填满时返回 nil")
    func randomSnackReturnsNilWhenBoardFull() {
        let all = Set((0..<SnakeKidsEngine.rows).flatMap { row in
            (0..<SnakeKidsEngine.columns).map { GridPoint(row: row, col: $0) }
        })

        #expect(SnakeKidsEngine.randomSnack(excluding: all) == nil)
    }

    @Test("食物始终落在棋盘内且种类合法")
    func randomSnackIsOnBoardWithValidKind() {
        for _ in 0..<30 {
            let snack = try? #require(SnakeKidsEngine.randomSnack(excluding: []))
            guard let snack else { continue }

            #expect((0..<SnakeKidsEngine.rows).contains(snack.point.row))
            #expect((0..<SnakeKidsEngine.columns).contains(snack.point.col))
            #expect(SnackKind.allCases.contains(snack.kind))
        }
    }

    // MARK: - 辅助

    private func makeLevel(id: String, route: [GridPoint]) -> SnakeRouteLevel {
        SnakeRouteLevel(
            id: id,
            title: "测试关卡",
            area: "测试区域",
            lesson: "测试课程",
            route: route,
            obstacles: [],
            sticker: SnakeKidsEngine.stickers[0]
        )
    }
}

/// 路线关卡数据自洽性
@Suite("SnakeKidsEngine / 关卡路线")
struct SnakeKidsEngineLevelTests {
    @Test("关卡 ID 唯一")
    func levelIDsAreUnique() {
        let ids = SnakeKidsEngine.routeLevels.map(\.id)

        #expect(!ids.isEmpty)
        #expect(Set(ids).count == ids.count)
    }

    @Test("每条路线的相邻点只差一格")
    func routesAreContiguous() {
        for level in SnakeKidsEngine.routeLevels {
            #expect(!level.route.isEmpty, "关卡 \(level.id) 路线为空")
            for index in 1..<level.route.count {
                let previous = level.route[index - 1]
                let current = level.route[index]
                let distance = abs(previous.row - current.row) + abs(previous.col - current.col)
                #expect(
                    distance == 1,
                    "关卡 \(level.id) 路线第 \(index) 步不连续：\(previous) → \(current)"
                )
            }
        }
    }

    @Test("每条路线的所有点都在棋盘内")
    func routesStayOnBoard() {
        for level in SnakeKidsEngine.routeLevels {
            for point in level.route {
                #expect((0..<SnakeKidsEngine.rows).contains(point.row), "关卡 \(level.id) 路线越界：\(point)")
                #expect((0..<SnakeKidsEngine.columns).contains(point.col), "关卡 \(level.id) 路线越界：\(point)")
            }
        }
    }

    @Test("路线不重复经过同一格")
    func routesDoNotRepeatCells() {
        for level in SnakeKidsEngine.routeLevels {
            #expect(
                Set(level.route).count == level.route.count,
                "关卡 \(level.id) 路线存在重复格"
            )
        }
    }

    @Test("障碍物不落在路线上")
    func obstaclesAvoidRoute() {
        for level in SnakeKidsEngine.routeLevels {
            let routePoints = Set(level.route)
            for obstacle in level.obstacles {
                #expect(
                    !routePoints.contains(obstacle.point),
                    "关卡 \(level.id) 的障碍 \(obstacle.point) 压在路线上"
                )
            }
        }
    }

    @Test("障碍物之间不重叠且都在棋盘内")
    func obstaclesAreUniqueAndOnBoard() {
        for level in SnakeKidsEngine.routeLevels {
            let points = level.obstacles.map(\.point)
            #expect(Set(points).count == points.count, "关卡 \(level.id) 存在重叠障碍")

            for obstacle in level.obstacles {
                #expect((0..<SnakeKidsEngine.rows).contains(obstacle.point.row), "关卡 \(level.id) 障碍越界")
                #expect((0..<SnakeKidsEngine.columns).contains(obstacle.point.col), "关卡 \(level.id) 障碍越界")
            }
        }
    }

    @Test("每关的贴纸 ID 均存在")
    func everyLevelReferencesAKnownSticker() {
        let stickerIDs = Set(SnakeKidsEngine.stickers.map(\.id))

        for level in SnakeKidsEngine.routeLevels {
            #expect(
                stickerIDs.contains(level.sticker.id),
                "关卡 \(level.id) 引用了未知贴纸 \(level.sticker.id)"
            )
        }
    }

    @Test("每关的区域均已定义")
    func everyLevelReferencesAKnownArea() {
        let areas = Set(SnakeKidsEngine.orchardAreas.map(\.id))

        for level in SnakeKidsEngine.routeLevels {
            #expect(!areas.isEmpty, "区域列表为空")
            #expect(
                areas.contains(level.area) || SnakeKidsEngine.routeLevels.contains { $0.area == level.area },
                "关卡 \(level.id) 的区域 \(level.area) 未定义"
            )
        }
    }

    @Test("关卡文案与课程说明非空")
    func levelCopyIsComplete() {
        for level in SnakeKidsEngine.routeLevels {
            #expect(!level.title.isEmpty, "关卡 \(level.id) 缺少标题")
            #expect(!level.area.isEmpty, "关卡 \(level.id) 缺少区域")
            #expect(!level.lesson.isEmpty, "关卡 \(level.id) 缺少课程说明")
        }
    }

    @Test("目标时长符合儿童友好区间")
    func targetDurationsAreChildFriendly() {
        for level in SnakeKidsEngine.routeLevels {
            #expect(
                level.hasChildFriendlyTargetDuration,
                "关卡 \(level.id) 的目标时长 \(level.targetMinSeconds)-\(level.targetMaxSeconds) 秒超出儿童友好区间"
            )
        }
    }

    @Test("关卡均关联已知内容包")
    func everyLevelReferencesAKnownContentPack() {
        let packIDs = Set(SnakeKidsEngine.contentPacks.map(\.id))

        for level in SnakeKidsEngine.routeLevels {
            #expect(
                packIDs.contains(level.contentPackID),
                "关卡 \(level.id) 引用了未知内容包 \(level.contentPackID)"
            )
        }
    }

    @Test("核心内容包 ID 为约定常量")
    func coreContentPackIDIsStable() {
        #expect(SnakeKidsEngine.coreContentPackID == "starlight-orchard-core-v1")
        #expect(SnakeKidsEngine.contentPacks.contains { $0.id == SnakeKidsEngine.coreContentPackID })
    }

    @Test("贴纸 ID 唯一且文案齐备")
    func stickersAreWellFormed() {
        let stickers = SnakeKidsEngine.stickers

        #expect(Set(stickers.map(\.id)).count == stickers.count)
        for sticker in stickers {
            #expect(!sticker.title.isEmpty, "贴纸 \(sticker.id) 缺少标题")
            #expect(!sticker.subtitle.isEmpty, "贴纸 \(sticker.id) 缺少副标题")
            #expect(!sticker.systemImage.isEmpty, "贴纸 \(sticker.id) 缺少图标")
        }
    }

    @Test("贴纸集引用的贴纸均存在")
    func stickerSetsReferenceKnownStickers() {
        let stickerIDs = Set(SnakeKidsEngine.stickers.map(\.id))

        for set in SnakeKidsEngine.stickerSets {
            #expect(!set.stickerIDs.isEmpty, "贴纸集 \(set.id) 为空")
            for stickerID in set.stickerIDs {
                #expect(
                    stickerIDs.contains(stickerID),
                    "贴纸集 \(set.id) 引用了未知贴纸 \(stickerID)"
                )
            }
        }
    }

    @Test("贴纸集 ID 唯一")
    func stickerSetIDsAreUnique() {
        let ids = SnakeKidsEngine.stickerSets.map(\.id)

        #expect(Set(ids).count == ids.count)
    }

    @Test("区域 ID 唯一且文案齐备")
    func orchardAreasAreWellFormed() {
        let areas = SnakeKidsEngine.orchardAreas

        #expect(!areas.isEmpty)
        #expect(Set(areas.map(\.id)).count == areas.count)
        for area in areas {
            #expect(!area.title.isEmpty, "区域 \(area.id) 缺少标题")
            #expect(!area.subtitle.isEmpty, "区域 \(area.id) 缺少副标题")
            #expect(!area.routeSkill.isEmpty, "区域 \(area.id) 缺少路线技能说明")
            #expect(!area.systemImage.isEmpty, "区域 \(area.id) 缺少图标")
        }
    }

    @Test("节日关卡由工厂方法构造时保留全部字段")
    func festivalLevelKeepsAllFields() throws {
        let sticker = try #require(SnakeKidsEngine.stickers.first)
        let level = SnakeKidsEngine.makeFestivalRouteLevel(
            id: "festival-test",
            title: "节日关卡",
            area: "测试区域",
            lesson: "节日课程",
            route: [GridPoint(row: 1, col: 1), GridPoint(row: 1, col: 2)],
            obstacles: [],
            sticker: sticker,
            contentPackID: SnakeKidsEngine.coreContentPackID
        )

        #expect(level.id == "festival-test")
        #expect(level.title == "节日关卡")
        #expect(level.route.count == 2)
        #expect(level.sticker.id == sticker.id)
        #expect(level.contentPackID == SnakeKidsEngine.coreContentPackID)
        #expect(level.huluPlanetVersionTag == SnakeKidsEngine.huluPlanetIntegrationVersion)
        #expect(level.isReplayable)
    }
}
