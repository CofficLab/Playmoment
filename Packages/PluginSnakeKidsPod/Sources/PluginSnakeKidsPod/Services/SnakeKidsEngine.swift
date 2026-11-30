import Foundation

enum SnakeKidsEngine {
    static let rows = 13
    static let columns = 13
    static let coreContentPackID = "starlight-orchard-core-v1"
    static let huluPlanetIntegrationVersion = "huluplanet-link-v1"
    static let startingSnake = [
        GridPoint(row: 6, col: 6),
        GridPoint(row: 6, col: 5),
        GridPoint(row: 6, col: 4)
    ]
    static let contentPacks = [
        SnakeContentPack(
            id: coreContentPackID,
            title: "星光果园核心包",
            kind: .core,
            huluPlanetVersionTag: huluPlanetIntegrationVersion,
            releaseNote: "1.0 首发路线、贴纸和区域推进"
        ),
        SnakeContentPack(
            id: "seasonal-template-v1",
            title: "节日主题模板",
            kind: .seasonal,
            huluPlanetVersionTag: huluPlanetIntegrationVersion,
            releaseNote: "用于快速新增节日主题路线，不改变核心进度规则"
        )
    ]
    static let stickers = [
        SnakeSticker(id: "hulu-star", title: "呼噜星星", subtitle: "会照亮小路", systemImage: "sparkles"),
        SnakeSticker(id: "bubble-buddy", title: "泡泡伙伴", subtitle: "喜欢轻轻飘", systemImage: "bubble.left.and.bubble.right.fill"),
        SnakeSticker(id: "rainbow-sprout", title: "彩虹芽芽", subtitle: "住在藤架旁", systemImage: "leaf.fill"),
        SnakeSticker(id: "apple-helper", title: "苹果小帮手", subtitle: "守着果园入口", systemImage: "apple.logo"),
        SnakeSticker(id: "moon-muffin", title: "月亮松饼", subtitle: "晚上也不迷路", systemImage: "moon.stars.fill"),
        SnakeSticker(id: "star-bell", title: "星铃铛", subtitle: "提醒慢慢转弯", systemImage: "bell.and.waves.left.and.right.fill"),
        SnakeSticker(id: "cloud-captain", title: "云朵队长", subtitle: "看得见远路", systemImage: "cloud.sun.fill"),
        SnakeSticker(id: "berry-lamp", title: "莓果灯", subtitle: "给小路补光", systemImage: "lightbulb.fill"),
        SnakeSticker(id: "leaf-post", title: "叶子邮差", subtitle: "送来贴纸信", systemImage: "paperplane.fill"),
        SnakeSticker(id: "heart-seed", title: "爱心种子", subtitle: "鼓励再试一次", systemImage: "heart.fill"),
        SnakeSticker(id: "sun-button", title: "太阳纽扣", subtitle: "把小路扣亮", systemImage: "sun.max.fill"),
        SnakeSticker(id: "pear-pal", title: "梨子朋友", subtitle: "等在转角处", systemImage: "leaf.circle.fill"),
        SnakeSticker(id: "drop-gem", title: "水滴宝石", subtitle: "闪闪避开水洼", systemImage: "drop.circle.fill"),
        SnakeSticker(id: "rainbow-button", title: "彩虹纽扣", subtitle: "给藤桥换颜色", systemImage: "circle.grid.cross.fill"),
        SnakeSticker(id: "star-cookie", title: "星星饼干", subtitle: "完成路线的小点心", systemImage: "star.circle.fill"),
        SnakeSticker(id: "heart-badge", title: "爱心徽章", subtitle: "送给勇敢尝试", systemImage: "heart.circle.fill"),
        SnakeSticker(id: "sparkle-map", title: "闪光地图", subtitle: "记住下一段路", systemImage: "map.fill"),
        SnakeSticker(id: "garden-flag", title: "果园小旗", subtitle: "标出到达点", systemImage: "flag.checkered"),
        SnakeSticker(id: "magic-note", title: "魔法便签", subtitle: "写下慢慢来", systemImage: "wand.and.stars"),
        SnakeSticker(id: "twinkle-glass", title: "星光放大镜", subtitle: "看清每个格子", systemImage: "sparkle.magnifyingglass"),
        SnakeSticker(id: "star-coin-pouch", title: "星星币袋", subtitle: "收藏亮亮星星币", systemImage: "bag.fill"),
        SnakeSticker(id: "heart-watering-can", title: "爱心水壶", subtitle: "给果园补爱心", systemImage: "sprinkler.fill"),
        SnakeSticker(id: "bubble-lighthouse", title: "泡泡湖灯塔", subtitle: "指向安静小路", systemImage: "light.beacon.max.fill"),
        SnakeSticker(id: "rainbow-mushroom", title: "彩虹森林蘑菇", subtitle: "记住转弯方向", systemImage: "tree.circle.fill"),
        SnakeSticker(id: "starlight-ticket", title: "星光港口船票", subtitle: "送伙伴回家", systemImage: "ticket.fill"),
        SnakeSticker(id: "orchard-sign", title: "果园路牌", subtitle: "标记下一段星路", systemImage: "signpost.right.fill"),
        SnakeSticker(id: "soft-cloud-drum", title: "小云鼓", subtitle: "完成时轻轻响", systemImage: "cloud.fill"),
        SnakeSticker(id: "star-tree-leaf", title: "星树叶片", subtitle: "记录连续路线", systemImage: "leaf.arrow.circlepath"),
        SnakeSticker(id: "soft-drop", title: "软软水滴", subtitle: "提醒绕开水洼", systemImage: "drop.degreesign.fill"),
        SnakeSticker(id: "rainbow-trail", title: "彩虹尾迹", subtitle: "完成套组后出现", systemImage: "rainbow"),
        SnakeSticker(id: "sleepy-comet", title: "呼噜彗星", subtitle: "慢慢划过天空", systemImage: "sparkles.rectangle.stack.fill"),
        SnakeSticker(id: "garden-compass", title: "果园指南针", subtitle: "帮忙看下一格", systemImage: "safari.fill"),
        SnakeSticker(id: "apple-lantern", title: "苹果小灯笼", subtitle: "照亮小径转角", systemImage: "apple.meditate.fill"),
        SnakeSticker(id: "pond-moon", title: "池塘月影", subtitle: "陪伴轻轻绕路", systemImage: "moon.circle.fill"),
        SnakeSticker(id: "vine-ribbon", title: "藤架丝带", subtitle: "给藤桥换新色", systemImage: "ribbon.fill"),
        SnakeSticker(id: "star-hat", title: "星星小帽", subtitle: "戴上就不着急", systemImage: "graduationcap.fill"),
        SnakeSticker(id: "berry-basket", title: "莓果篮子", subtitle: "装满路线点心", systemImage: "basket.fill"),
        SnakeSticker(id: "gentle-bell", title: "轻轻铃", subtitle: "提醒慢慢停一下", systemImage: "bell.fill"),
        SnakeSticker(id: "hulu-map-pin", title: "呼噜地图钉", subtitle: "钉住星光终点", systemImage: "mappin.and.ellipse"),
        SnakeSticker(id: "dreamy-star", title: "梦梦星", subtitle: "把图鉴点亮", systemImage: "star.square.fill")
    ]

    static let orchardAreas = [
        SnakeOrchardArea(id: "果园入口", title: "果园入口", subtitle: "从亮亮小路出发", routeSkill: "方向识别", systemImage: "door.left.hand.open"),
        SnakeOrchardArea(id: "苹果小径", title: "苹果小径", subtitle: "在果香里提前转弯", routeSkill: "转弯规划", systemImage: "apple.logo"),
        SnakeOrchardArea(id: "泡泡池塘", title: "泡泡池塘", subtitle: "绕开水洼也能到达", routeSkill: "绕路", systemImage: "drop.fill"),
        SnakeOrchardArea(id: "彩虹藤架", title: "彩虹藤架", subtitle: "穿过弯弯藤桥", routeSkill: "避障", systemImage: "leaf.fill"),
        SnakeOrchardArea(id: "星星树顶", title: "星星树顶", subtitle: "走完整条星路", routeSkill: "连续路线", systemImage: "sparkles")
    ]

    static let stickerSets = [
        SnakeStickerSet(id: "set-orchard-gate", title: "入口小伙伴", area: "果园入口", stickerIDs: ["hulu-star", "star-bell", "sun-button", "pear-pal"], rewardTitle: "果园路牌", rewardSystemImage: "signpost.right.fill"),
        SnakeStickerSet(id: "set-apple-path", title: "苹果小伙伴", area: "苹果小径", stickerIDs: ["bubble-buddy", "cloud-captain", "drop-gem", "rainbow-button"], rewardTitle: "苹果尾迹", rewardSystemImage: "apple.logo"),
        SnakeStickerSet(id: "set-bubble-pond", title: "泡泡小伙伴", area: "泡泡池塘", stickerIDs: ["rainbow-sprout", "berry-lamp", "star-cookie", "heart-badge"], rewardTitle: "泡泡尾迹", rewardSystemImage: "drop.fill"),
        SnakeStickerSet(id: "set-rainbow-vine", title: "藤架小伙伴", area: "彩虹藤架", stickerIDs: ["apple-helper", "leaf-post", "sparkle-map", "garden-flag"], rewardTitle: "彩虹藤桥", rewardSystemImage: "leaf.fill"),
        SnakeStickerSet(id: "set-star-tree", title: "树顶小伙伴", area: "星星树顶", stickerIDs: ["moon-muffin", "heart-seed", "magic-note", "twinkle-glass"], rewardTitle: "星星树贴纸墙", rewardSystemImage: "sparkles"),
        SnakeStickerSet(id: "set-hulu-coins", title: "星币小伙伴", area: "果园入口", stickerIDs: ["star-coin-pouch", "heart-watering-can", "orchard-sign", "garden-compass"], rewardTitle: "星币路牌", rewardSystemImage: "bag.fill"),
        SnakeStickerSet(id: "set-bubble-lake", title: "湖畔小伙伴", area: "泡泡池塘", stickerIDs: ["bubble-lighthouse", "pond-moon", "soft-drop", "gentle-bell"], rewardTitle: "湖畔灯塔", rewardSystemImage: "light.beacon.max.fill"),
        SnakeStickerSet(id: "set-rainbow-forest", title: "森林小伙伴", area: "彩虹藤架", stickerIDs: ["rainbow-mushroom", "vine-ribbon", "rainbow-trail", "berry-basket"], rewardTitle: "彩虹森林门", rewardSystemImage: "tree.fill"),
        SnakeStickerSet(id: "set-starlight-port", title: "港口小伙伴", area: "星星树顶", stickerIDs: ["starlight-ticket", "soft-cloud-drum", "star-tree-leaf", "hulu-map-pin"], rewardTitle: "星光港口牌", rewardSystemImage: "ferry.fill"),
        SnakeStickerSet(id: "set-dream-stars", title: "梦星小伙伴", area: "苹果小径", stickerIDs: ["sleepy-comet", "apple-lantern", "star-hat", "dreamy-star"], rewardTitle: "梦星贴纸框", rewardSystemImage: "star.square.fill")
    ]

    static let routeLevels: [SnakeRouteLevel] = baseRouteLevels + advancedRouteLevels

    private static let baseRouteLevels: [SnakeRouteLevel] = [
        SnakeRouteLevel(
            id: "orchard-gate-1",
            title: "果园入口",
            area: "果园入口",
            lesson: "沿着亮亮的小路向前走",
            route: points([(6, 2), (6, 3), (6, 4), (6, 5), (6, 6), (6, 7), (6, 8), (6, 9), (6, 10)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 5, col: 6), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 7, col: 8), kind: .stump)
            ],
            sticker: stickers[0]
        ),
        SnakeRouteLevel(
            id: "apple-path-1",
            title: "苹果小径",
            area: "苹果小径",
            lesson: "练习提前转弯",
            route: points([(8, 2), (8, 3), (8, 4), (7, 4), (6, 4), (5, 4), (5, 5), (5, 6), (5, 7), (4, 7), (3, 7)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 7, col: 5), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 5, col: 3), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 4, col: 8), kind: .puddle)
            ],
            sticker: stickers[1]
        ),
        SnakeRouteLevel(
            id: "bubble-pond-1",
            title: "泡泡池塘",
            area: "泡泡池塘",
            lesson: "绕开水洼，慢慢走",
            route: points([(10, 3), (9, 3), (8, 3), (8, 4), (8, 5), (7, 5), (6, 5), (6, 6), (6, 7), (5, 7), (4, 7), (4, 8), (4, 9)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 9, col: 4), kind: .puddle),
                SnakeObstacle(point: GridPoint(row: 7, col: 4), kind: .puddle),
                SnakeObstacle(point: GridPoint(row: 6, col: 8), kind: .pebble)
            ],
            sticker: stickers[2]
        ),
        SnakeRouteLevel(
            id: "rainbow-vine-1",
            title: "彩虹藤架",
            area: "彩虹藤架",
            lesson: "连续转弯也可以不着急",
            route: points([(9, 9), (9, 8), (9, 7), (8, 7), (7, 7), (7, 6), (7, 5), (6, 5), (5, 5), (5, 4), (5, 3), (4, 3), (3, 3)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 8, col: 8), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 6, col: 6), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 4, col: 4), kind: .stump)
            ],
            sticker: stickers[3]
        ),
        SnakeRouteLevel(
            id: "star-tree-1",
            title: "星星树顶",
            area: "星星树顶",
            lesson: "走完整条星光路",
            route: points([(2, 2), (2, 3), (3, 3), (4, 3), (4, 4), (4, 5), (5, 5), (6, 5), (6, 6), (6, 7), (7, 7), (8, 7), (8, 8), (8, 9), (9, 9)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 3, col: 4), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 5, col: 4), kind: .puddle),
                SnakeObstacle(point: GridPoint(row: 7, col: 8), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 9, col: 8), kind: .pebble)
            ],
            sticker: stickers[4]
        ),
        SnakeRouteLevel(
            id: "orchard-gate-2",
            title: "入口小弯",
            area: "果园入口",
            lesson: "先看下一格，再轻轻转弯",
            route: points([(5, 2), (5, 3), (5, 4), (6, 4), (7, 4), (7, 5), (7, 6), (7, 7), (6, 7), (5, 7), (5, 8), (5, 9)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 6, col: 3), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 6, col: 6), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 4, col: 8), kind: .pebble)
            ],
            sticker: stickers[5]
        ),
        SnakeRouteLevel(
            id: "apple-path-2",
            title: "苹果折线",
            area: "苹果小径",
            lesson: "沿着折线走，不用着急",
            route: points([(3, 2), (4, 2), (5, 2), (5, 3), (5, 4), (6, 4), (7, 4), (7, 5), (7, 6), (8, 6), (9, 6), (9, 7), (9, 8)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 4, col: 3), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 6, col: 5), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 8, col: 5), kind: .puddle)
            ],
            sticker: stickers[6]
        ),
        SnakeRouteLevel(
            id: "bubble-pond-2",
            title: "泡泡绕路",
            area: "泡泡池塘",
            lesson: "遇到水洼，绕一圈也可以",
            route: points([(10, 9), (10, 8), (10, 7), (9, 7), (8, 7), (8, 6), (8, 5), (7, 5), (6, 5), (6, 4), (6, 3), (5, 3), (4, 3)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 9, col: 8), kind: .puddle),
                SnakeObstacle(point: GridPoint(row: 7, col: 6), kind: .puddle),
                SnakeObstacle(point: GridPoint(row: 5, col: 4), kind: .pebble)
            ],
            sticker: stickers[7]
        ),
        SnakeRouteLevel(
            id: "rainbow-vine-2",
            title: "藤架小桥",
            area: "彩虹藤架",
            lesson: "一段一段看，小桥就很好走",
            route: points([(2, 9), (3, 9), (4, 9), (4, 8), (4, 7), (5, 7), (6, 7), (6, 6), (6, 5), (7, 5), (8, 5), (8, 4), (8, 3), (9, 3)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 3, col: 8), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 5, col: 8), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 7, col: 4), kind: .pebble)
            ],
            sticker: stickers[8]
        ),
        SnakeRouteLevel(
            id: "star-tree-2",
            title: "树顶星路",
            area: "星星树顶",
            lesson: "最后一段星路，慢慢完成",
            route: points([(2, 5), (2, 6), (2, 7), (3, 7), (4, 7), (4, 6), (4, 5), (5, 5), (6, 5), (6, 6), (6, 7), (7, 7), (8, 7), (8, 8), (8, 9), (9, 9), (10, 9)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 3, col: 6), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 5, col: 6), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 7, col: 8), kind: .puddle),
                SnakeObstacle(point: GridPoint(row: 9, col: 8), kind: .pebble)
            ],
            sticker: stickers[9]
        ),
        SnakeRouteLevel(
            id: "orchard-gate-3",
            title: "入口亮格",
            area: "果园入口",
            lesson: "跟着亮格一步一步走",
            route: points([(3, 2), (3, 3), (3, 4), (4, 4), (5, 4), (5, 5), (5, 6), (6, 6), (7, 6), (7, 7), (7, 8)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 4, col: 3), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 6, col: 5), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 8, col: 8), kind: .puddle)
            ],
            sticker: stickers[10]
        ),
        SnakeRouteLevel(
            id: "orchard-gate-4",
            title: "入口小坡",
            area: "果园入口",
            lesson: "看到小坡就提前准备",
            route: points([(9, 2), (8, 2), (7, 2), (7, 3), (7, 4), (6, 4), (5, 4), (5, 5), (5, 6), (4, 6), (3, 6)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 8, col: 3), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 6, col: 3), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 4, col: 5), kind: .puddle)
            ],
            sticker: stickers[11]
        ),
        SnakeRouteLevel(
            id: "orchard-gate-5",
            title: "入口长弯",
            area: "果园入口",
            lesson: "长长的小弯也可以慢慢走",
            route: points([(2, 4), (3, 4), (4, 4), (4, 5), (4, 6), (5, 6), (6, 6), (6, 7), (6, 8), (7, 8), (8, 8), (8, 9)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 3, col: 5), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 5, col: 5), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 7, col: 7), kind: .puddle)
            ],
            sticker: stickers[12]
        ),
        SnakeRouteLevel(
            id: "orchard-gate-6",
            title: "入口星灯",
            area: "果园入口",
            lesson: "从星灯旁边绕过去",
            route: points([(10, 4), (10, 5), (10, 6), (9, 6), (8, 6), (8, 7), (8, 8), (7, 8), (6, 8), (6, 9), (5, 9), (4, 9)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 9, col: 5), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 7, col: 7), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 5, col: 8), kind: .puddle)
            ],
            sticker: stickers[13]
        ),
        SnakeRouteLevel(
            id: "apple-path-3",
            title: "苹果亮弯",
            area: "苹果小径",
            lesson: "看见苹果灯就轻轻转弯",
            route: points([(2, 2), (2, 3), (2, 4), (3, 4), (4, 4), (4, 5), (4, 6), (5, 6), (6, 6), (7, 6), (7, 7), (7, 8)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 3, col: 3), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 5, col: 5), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 6, col: 7), kind: .puddle)
            ],
            sticker: stickers[14]
        ),
        SnakeRouteLevel(
            id: "apple-path-4",
            title: "苹果斜坡",
            area: "苹果小径",
            lesson: "一段横路，一段竖路",
            route: points([(10, 2), (10, 3), (9, 3), (8, 3), (8, 4), (8, 5), (7, 5), (6, 5), (6, 6), (6, 7), (5, 7), (4, 7)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 9, col: 2), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 7, col: 4), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 5, col: 6), kind: .puddle)
            ],
            sticker: stickers[15]
        ),
        SnakeRouteLevel(
            id: "apple-path-5",
            title: "苹果回廊",
            area: "苹果小径",
            lesson: "回廊里要记住下一步",
            route: points([(3, 9), (4, 9), (5, 9), (5, 8), (5, 7), (6, 7), (7, 7), (7, 6), (7, 5), (8, 5), (9, 5), (9, 4)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 4, col: 8), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 6, col: 8), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 8, col: 6), kind: .puddle)
            ],
            sticker: stickers[16]
        ),
        SnakeRouteLevel(
            id: "apple-path-6",
            title: "苹果小旗",
            area: "苹果小径",
            lesson: "朝着小旗方向前进",
            route: points([(11, 4), (10, 4), (9, 4), (9, 5), (9, 6), (8, 6), (7, 6), (7, 7), (7, 8), (6, 8), (5, 8), (4, 8)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 10, col: 5), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 8, col: 5), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 6, col: 7), kind: .puddle)
            ],
            sticker: stickers[17]
        ),
        SnakeRouteLevel(
            id: "bubble-pond-3",
            title: "泡泡亮岸",
            area: "泡泡池塘",
            lesson: "沿着岸边绕过水洼",
            route: points([(2, 8), (3, 8), (4, 8), (4, 7), (4, 6), (5, 6), (6, 6), (6, 5), (6, 4), (7, 4), (8, 4), (8, 3)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 3, col: 7), kind: .puddle),
                SnakeObstacle(point: GridPoint(row: 5, col: 7), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 7, col: 5), kind: .puddle)
            ],
            sticker: stickers[18]
        ),
        SnakeRouteLevel(
            id: "bubble-pond-4",
            title: "泡泡小湾",
            area: "泡泡池塘",
            lesson: "小湾里先看路再转",
            route: points([(11, 8), (10, 8), (9, 8), (9, 7), (9, 6), (8, 6), (7, 6), (7, 5), (7, 4), (6, 4), (5, 4), (4, 4)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 10, col: 7), kind: .puddle),
                SnakeObstacle(point: GridPoint(row: 8, col: 7), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 6, col: 5), kind: .puddle)
            ],
            sticker: stickers[19]
        ),
        SnakeRouteLevel(
            id: "bubble-pond-5",
            title: "泡泡折桥",
            area: "泡泡池塘",
            lesson: "折桥上一步一步来",
            route: points([(3, 3), (3, 4), (4, 4), (5, 4), (5, 5), (5, 6), (6, 6), (7, 6), (7, 7), (8, 7), (9, 7), (9, 8)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 4, col: 3), kind: .puddle),
                SnakeObstacle(point: GridPoint(row: 6, col: 5), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 8, col: 8), kind: .stump)
            ],
            sticker: stickers[0]
        ),
        SnakeRouteLevel(
            id: "bubble-pond-6",
            title: "泡泡回光",
            area: "泡泡池塘",
            lesson: "从亮光旁边回到小路",
            route: points([(10, 10), (10, 9), (9, 9), (8, 9), (8, 8), (8, 7), (7, 7), (6, 7), (6, 6), (5, 6), (4, 6), (3, 6)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 9, col: 10), kind: .puddle),
                SnakeObstacle(point: GridPoint(row: 7, col: 8), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 5, col: 7), kind: .stump)
            ],
            sticker: stickers[1]
        ),
        SnakeRouteLevel(
            id: "rainbow-vine-3",
            title: "藤架彩格",
            area: "彩虹藤架",
            lesson: "彩格会带你穿过藤架",
            route: points([(2, 10), (3, 10), (4, 10), (4, 9), (4, 8), (5, 8), (6, 8), (6, 7), (6, 6), (7, 6), (8, 6), (8, 5)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 3, col: 9), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 5, col: 9), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 7, col: 7), kind: .puddle)
            ],
            sticker: stickers[2]
        ),
        SnakeRouteLevel(
            id: "rainbow-vine-4",
            title: "藤架斜光",
            area: "彩虹藤架",
            lesson: "跟着斜光走到另一边",
            route: points([(10, 3), (9, 3), (8, 3), (8, 4), (8, 5), (7, 5), (6, 5), (6, 6), (6, 7), (5, 7), (4, 7), (3, 7)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 9, col: 4), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 7, col: 4), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 5, col: 6), kind: .puddle)
            ],
            sticker: stickers[3]
        ),
        SnakeRouteLevel(
            id: "rainbow-vine-5",
            title: "藤架长桥",
            area: "彩虹藤架",
            lesson: "长桥也可以分成小段走",
            route: points([(2, 5), (3, 5), (4, 5), (4, 6), (4, 7), (5, 7), (6, 7), (7, 7), (7, 8), (8, 8), (9, 8), (10, 8)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 3, col: 6), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 5, col: 6), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 8, col: 7), kind: .puddle)
            ],
            sticker: stickers[4]
        ),
        SnakeRouteLevel(
            id: "rainbow-vine-6",
            title: "藤架回旋",
            area: "彩虹藤架",
            lesson: "回旋路上保持节奏",
            route: points([(11, 9), (10, 9), (10, 8), (9, 8), (8, 8), (8, 7), (8, 6), (7, 6), (6, 6), (6, 5), (5, 5), (4, 5)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 10, col: 10), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 9, col: 7), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 7, col: 7), kind: .puddle)
            ],
            sticker: stickers[5]
        ),
        SnakeRouteLevel(
            id: "star-tree-3",
            title: "树顶小星",
            area: "星星树顶",
            lesson: "看着小星完成连续路线",
            route: points([(2, 2), (2, 3), (3, 3), (3, 4), (4, 4), (5, 4), (5, 5), (6, 5), (6, 6), (7, 6), (7, 7), (8, 7), (8, 8)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 2, col: 4), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 4, col: 3), kind: .puddle),
                SnakeObstacle(point: GridPoint(row: 6, col: 7), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 8, col: 6), kind: .pebble)
            ],
            sticker: stickers[6]
        ),
        SnakeRouteLevel(
            id: "star-tree-4",
            title: "树顶星梯",
            area: "星星树顶",
            lesson: "星梯一格一格往下走",
            route: points([(10, 10), (9, 10), (9, 9), (8, 9), (7, 9), (7, 8), (7, 7), (6, 7), (5, 7), (5, 6), (4, 6), (3, 6), (2, 6)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 10, col: 9), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 8, col: 8), kind: .puddle),
                SnakeObstacle(point: GridPoint(row: 6, col: 6), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 4, col: 7), kind: .pebble)
            ],
            sticker: stickers[7]
        ),
        SnakeRouteLevel(
            id: "star-tree-5",
            title: "树顶星弯",
            area: "星星树顶",
            lesson: "最后几个弯慢慢完成",
            route: points([(11, 5), (10, 5), (9, 5), (9, 6), (8, 6), (7, 6), (7, 7), (6, 7), (5, 7), (5, 8), (4, 8), (3, 8), (2, 8)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 10, col: 6), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 8, col: 5), kind: .puddle),
                SnakeObstacle(point: GridPoint(row: 6, col: 6), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 4, col: 7), kind: .pebble)
            ],
            sticker: stickers[8]
        ),
        SnakeRouteLevel(
            id: "star-tree-6",
            title: "树顶终点",
            area: "星星树顶",
            lesson: "到达星光终点",
            route: points([(3, 10), (4, 10), (5, 10), (5, 9), (5, 8), (6, 8), (7, 8), (7, 7), (7, 6), (8, 6), (9, 6), (9, 5), (10, 5)]),
            obstacles: [
                SnakeObstacle(point: GridPoint(row: 4, col: 9), kind: .pebble),
                SnakeObstacle(point: GridPoint(row: 6, col: 9), kind: .puddle),
                SnakeObstacle(point: GridPoint(row: 8, col: 7), kind: .stump),
                SnakeObstacle(point: GridPoint(row: 10, col: 6), kind: .pebble)
            ],
            sticker: stickers[9]
        )
    ]

    private static let advancedRouteLevels: [SnakeRouteLevel] = advancedRoutePlans.map { blueprint in
        SnakeRouteLevel(
            id: blueprint.id,
            title: blueprint.title,
            area: blueprint.area,
            lesson: blueprint.lesson,
            route: points(blueprint.route),
            obstacles: blueprint.obstacles.map { SnakeObstacle(point: GridPoint(row: $0.row, col: $0.col), kind: $0.kind) },
            sticker: stickers[blueprint.stickerIndex],
            contentPackID: coreContentPackID,
            huluPlanetVersionTag: huluPlanetIntegrationVersion
        )
    }

    private struct AdvancedRoutePlan {
        let id: String
        let title: String
        let area: String
        let lesson: String
        let route: [(Int, Int)]
        let obstacles: [(row: Int, col: Int, kind: SnakeObstacleKind)]
        let stickerIndex: Int
    }

    private static let advancedRoutePlans: [AdvancedRoutePlan] = [
        AdvancedRoutePlan(id: "orchard-gate-7", title: "入口星币路", area: "果园入口", lesson: "先看星币，再向前", route: [(4, 2), (4, 3), (4, 4), (5, 4), (6, 4), (6, 5), (6, 6), (7, 6), (8, 6)], obstacles: [(5, 3, .pebble), (7, 5, .stump)], stickerIndex: 20),
        AdvancedRoutePlan(id: "orchard-gate-8", title: "水壶小路", area: "果园入口", lesson: "跟着水壶慢慢弯", route: [(8, 2), (7, 2), (6, 2), (6, 3), (6, 4), (5, 4), (4, 4), (4, 5), (4, 6), (4, 7)], obstacles: [(7, 3, .pebble), (5, 3, .puddle), (3, 6, .stump)], stickerIndex: 21),
        AdvancedRoutePlan(id: "orchard-gate-9", title: "果园灯塔", area: "果园入口", lesson: "亮灯处轻轻转", route: [(2, 2), (3, 2), (4, 2), (4, 3), (4, 4), (5, 4), (6, 4), (6, 5), (6, 6), (7, 6), (8, 6)], obstacles: [(3, 3, .pebble), (5, 5, .stump), (7, 5, .puddle)], stickerIndex: 22),
        AdvancedRoutePlan(id: "orchard-gate-10", title: "蘑菇入口", area: "果园入口", lesson: "绕过蘑菇旁边", route: [(10, 3), (9, 3), (8, 3), (8, 4), (8, 5), (7, 5), (6, 5), (6, 6), (5, 6), (4, 6), (4, 7)], obstacles: [(9, 4, .stump), (7, 4, .pebble), (5, 5, .puddle)], stickerIndex: 23),
        AdvancedRoutePlan(id: "orchard-gate-11", title: "船票入口", area: "果园入口", lesson: "看见船票再前进", route: [(3, 9), (4, 9), (5, 9), (5, 8), (5, 7), (6, 7), (7, 7), (7, 6), (7, 5), (8, 5), (9, 5), (9, 4)], obstacles: [(4, 8, .pebble), (6, 8, .puddle), (8, 6, .stump)], stickerIndex: 24),
        AdvancedRoutePlan(id: "orchard-gate-12", title: "入口路牌", area: "果园入口", lesson: "路牌旁慢慢停", route: [(10, 9), (10, 8), (10, 7), (9, 7), (8, 7), (8, 6), (8, 5), (7, 5), (6, 5), (6, 4), (6, 3), (5, 3)], obstacles: [(9, 8, .pebble), (7, 6, .stump), (5, 4, .puddle)], stickerIndex: 25),
        AdvancedRoutePlan(id: "apple-path-7", title: "小云鼓弯", area: "苹果小径", lesson: "听小云鼓转弯", route: [(2, 5), (2, 6), (2, 7), (3, 7), (4, 7), (4, 8), (5, 8), (6, 8), (6, 9), (7, 9), (8, 9)], obstacles: [(3, 6, .pebble), (5, 7, .stump), (7, 8, .puddle)], stickerIndex: 26),
        AdvancedRoutePlan(id: "apple-path-8", title: "星叶小径", area: "苹果小径", lesson: "跟着叶片折回来", route: [(8, 10), (8, 9), (8, 8), (7, 8), (6, 8), (6, 7), (6, 6), (5, 6), (4, 6), (4, 5), (4, 4), (3, 4)], obstacles: [(7, 9, .puddle), (5, 7, .stump), (3, 5, .pebble)], stickerIndex: 27),
        AdvancedRoutePlan(id: "apple-path-9", title: "水滴苹果弯", area: "苹果小径", lesson: "绕开水滴向上走", route: [(10, 4), (9, 4), (8, 4), (8, 5), (8, 6), (7, 6), (6, 6), (6, 7), (5, 7), (4, 7), (4, 8), (3, 8)], obstacles: [(9, 5, .puddle), (7, 5, .pebble), (5, 6, .stump)], stickerIndex: 28),
        AdvancedRoutePlan(id: "apple-path-10", title: "彩虹尾迹", area: "苹果小径", lesson: "沿着尾迹慢慢走", route: [(3, 2), (3, 3), (4, 3), (5, 3), (5, 4), (5, 5), (6, 5), (7, 5), (7, 6), (7, 7), (8, 7), (9, 7)], obstacles: [(4, 2, .pebble), (6, 4, .stump), (8, 6, .puddle)], stickerIndex: 29),
        AdvancedRoutePlan(id: "apple-path-11", title: "彗星小径", area: "苹果小径", lesson: "彗星旁提前转", route: [(2, 10), (3, 10), (4, 10), (4, 9), (4, 8), (5, 8), (6, 8), (6, 7), (6, 6), (7, 6), (8, 6), (8, 5)], obstacles: [(3, 9, .pebble), (5, 9, .puddle), (7, 7, .stump)], stickerIndex: 30),
        AdvancedRoutePlan(id: "apple-path-12", title: "指南针弯", area: "苹果小径", lesson: "先看下一格方向", route: [(11, 6), (10, 6), (9, 6), (9, 7), (8, 7), (7, 7), (7, 8), (6, 8), (5, 8), (5, 9), (4, 9), (3, 9)], obstacles: [(10, 7, .pebble), (8, 6, .stump), (6, 7, .puddle)], stickerIndex: 31),
        AdvancedRoutePlan(id: "bubble-pond-7", title: "灯笼池边", area: "泡泡池塘", lesson: "灯笼旁轻轻绕", route: [(9, 2), (9, 3), (8, 3), (7, 3), (7, 4), (7, 5), (6, 5), (5, 5), (5, 6), (5, 7), (4, 7), (3, 7)], obstacles: [(8, 2, .puddle), (6, 4, .stump), (4, 6, .pebble)], stickerIndex: 32),
        AdvancedRoutePlan(id: "bubble-pond-8", title: "月影池塘", area: "泡泡池塘", lesson: "跟着月影向左", route: [(2, 8), (3, 8), (4, 8), (4, 7), (4, 6), (5, 6), (6, 6), (6, 5), (6, 4), (7, 4), (8, 4), (8, 3)], obstacles: [(3, 7, .puddle), (5, 7, .pebble), (7, 5, .stump)], stickerIndex: 33),
        AdvancedRoutePlan(id: "bubble-pond-9", title: "藤带水边", area: "泡泡池塘", lesson: "水边转弯慢一点", route: [(10, 10), (10, 9), (9, 9), (8, 9), (8, 8), (8, 7), (7, 7), (6, 7), (6, 6), (5, 6), (4, 6), (4, 5)], obstacles: [(9, 10, .puddle), (7, 8, .stump), (5, 7, .pebble)], stickerIndex: 34),
        AdvancedRoutePlan(id: "bubble-pond-10", title: "星帽池路", area: "泡泡池塘", lesson: "星帽下面看路线", route: [(3, 3), (4, 3), (5, 3), (5, 4), (6, 4), (7, 4), (7, 5), (8, 5), (9, 5), (9, 6), (9, 7), (10, 7)], obstacles: [(4, 4, .puddle), (6, 3, .pebble), (8, 6, .stump)], stickerIndex: 35),
        AdvancedRoutePlan(id: "bubble-pond-11", title: "莓果池湾", area: "泡泡池塘", lesson: "莓果旁绕小弯", route: [(2, 5), (3, 5), (3, 6), (3, 7), (4, 7), (5, 7), (5, 8), (6, 8), (7, 8), (7, 9), (8, 9), (9, 9)], obstacles: [(2, 6, .pebble), (4, 6, .puddle), (6, 7, .stump)], stickerIndex: 36),
        AdvancedRoutePlan(id: "bubble-pond-12", title: "轻铃池路", area: "泡泡池塘", lesson: "铃声处停一下", route: [(11, 3), (10, 3), (9, 3), (9, 4), (8, 4), (7, 4), (7, 5), (6, 5), (5, 5), (5, 6), (4, 6), (3, 6)], obstacles: [(10, 4, .puddle), (8, 3, .stump), (6, 4, .pebble)], stickerIndex: 37),
        AdvancedRoutePlan(id: "rainbow-vine-7", title: "地图钉藤桥", area: "彩虹藤架", lesson: "钉住终点再走", route: [(4, 10), (4, 9), (5, 9), (6, 9), (6, 8), (6, 7), (7, 7), (8, 7), (8, 6), (8, 5), (9, 5), (10, 5)], obstacles: [(5, 10, .stump), (7, 8, .pebble), (9, 6, .puddle)], stickerIndex: 38),
        AdvancedRoutePlan(id: "rainbow-vine-8", title: "梦星藤路", area: "彩虹藤架", lesson: "梦星亮处转弯", route: [(10, 2), (10, 3), (9, 3), (8, 3), (8, 4), (8, 5), (7, 5), (6, 5), (6, 6), (6, 7), (5, 7), (4, 7)], obstacles: [(9, 2, .pebble), (7, 4, .stump), (5, 6, .puddle)], stickerIndex: 39),
        AdvancedRoutePlan(id: "rainbow-vine-9", title: "藤桥星币", area: "彩虹藤架", lesson: "星币后再向下", route: [(2, 4), (2, 5), (3, 5), (4, 5), (4, 6), (4, 7), (5, 7), (6, 7), (6, 8), (7, 8), (8, 8), (8, 9)], obstacles: [(3, 4, .stump), (5, 6, .pebble), (7, 7, .puddle)], stickerIndex: 20),
        AdvancedRoutePlan(id: "rainbow-vine-10", title: "藤桥水壶", area: "彩虹藤架", lesson: "水壶旁慢慢上", route: [(9, 10), (8, 10), (7, 10), (7, 9), (7, 8), (6, 8), (5, 8), (5, 7), (5, 6), (4, 6), (3, 6), (3, 5)], obstacles: [(8, 9, .pebble), (6, 9, .stump), (4, 7, .puddle)], stickerIndex: 21),
        AdvancedRoutePlan(id: "rainbow-vine-11", title: "藤桥灯塔", area: "彩虹藤架", lesson: "灯塔亮了再转", route: [(11, 7), (10, 7), (9, 7), (9, 6), (8, 6), (7, 6), (7, 5), (6, 5), (5, 5), (5, 4), (4, 4), (3, 4)], obstacles: [(10, 6, .stump), (8, 7, .pebble), (6, 4, .puddle)], stickerIndex: 22),
        AdvancedRoutePlan(id: "rainbow-vine-12", title: "藤桥蘑菇", area: "彩虹藤架", lesson: "蘑菇旁换方向", route: [(3, 9), (4, 9), (5, 9), (5, 8), (6, 8), (7, 8), (7, 7), (8, 7), (9, 7), (9, 6), (10, 6), (11, 6)], obstacles: [(4, 8, .pebble), (6, 9, .stump), (8, 8, .puddle)], stickerIndex: 23),
        AdvancedRoutePlan(id: "star-tree-7", title: "树顶船票", area: "星星树顶", lesson: "船票指向终点", route: [(2, 2), (2, 3), (3, 3), (4, 3), (4, 4), (5, 4), (6, 4), (6, 5), (7, 5), (8, 5), (8, 6), (9, 6), (10, 6)], obstacles: [(3, 2, .pebble), (5, 3, .puddle), (7, 4, .stump), (9, 5, .pebble)], stickerIndex: 24),
        AdvancedRoutePlan(id: "star-tree-8", title: "树顶路牌", area: "星星树顶", lesson: "看路牌向右走", route: [(10, 10), (9, 10), (8, 10), (8, 9), (8, 8), (7, 8), (6, 8), (6, 7), (6, 6), (5, 6), (4, 6), (4, 5), (3, 5)], obstacles: [(9, 9, .pebble), (7, 9, .puddle), (5, 7, .stump), (3, 6, .pebble)], stickerIndex: 25),
        AdvancedRoutePlan(id: "star-tree-9", title: "树顶云鼓", area: "星星树顶", lesson: "云鼓响，轻轻弯", route: [(2, 7), (3, 7), (4, 7), (4, 8), (5, 8), (6, 8), (6, 9), (7, 9), (8, 9), (8, 10), (9, 10), (10, 10)], obstacles: [(3, 8, .stump), (5, 7, .pebble), (7, 8, .puddle), (9, 9, .pebble)], stickerIndex: 26),
        AdvancedRoutePlan(id: "star-tree-10", title: "树顶星叶", area: "星星树顶", lesson: "星叶带你折返", route: [(11, 4), (10, 4), (9, 4), (9, 5), (8, 5), (7, 5), (7, 6), (6, 6), (5, 6), (5, 7), (4, 7), (3, 7), (2, 7)], obstacles: [(10, 5, .pebble), (8, 4, .puddle), (6, 5, .stump), (4, 6, .pebble)], stickerIndex: 27),
        AdvancedRoutePlan(id: "star-tree-11", title: "树顶水滴", area: "星星树顶", lesson: "水滴旁边绕过去", route: [(3, 11), (4, 11), (5, 11), (5, 10), (5, 9), (6, 9), (7, 9), (7, 8), (7, 7), (8, 7), (9, 7), (9, 6), (10, 6)], obstacles: [(4, 10, .puddle), (6, 10, .pebble), (8, 8, .stump), (10, 7, .puddle)], stickerIndex: 28),
        AdvancedRoutePlan(id: "star-tree-12", title: "树顶彩虹尾", area: "星星树顶", lesson: "最后一段慢慢亮", route: [(11, 8), (10, 8), (9, 8), (9, 7), (8, 7), (7, 7), (7, 6), (6, 6), (5, 6), (5, 5), (4, 5), (3, 5), (2, 5)], obstacles: [(10, 7, .pebble), (8, 8, .puddle), (6, 7, .stump), (4, 6, .pebble)], stickerIndex: 29)
    ]

    static func nextHead(from head: GridPoint, direction: SnakeDirection, wraps: Bool) -> GridPoint? {
        var next = head
        switch direction {
        case .up: next.row -= 1
        case .down: next.row += 1
        case .left: next.col -= 1
        case .right: next.col += 1
        }

        if wraps {
            next.row = (next.row + rows) % rows
            next.col = (next.col + columns) % columns
            return next
        }

        guard (0..<rows).contains(next.row), (0..<columns).contains(next.col) else {
            return nil
        }
        return next
    }

    static var totalCells: Int {
        rows * columns
    }

    static func randomSnack(excluding occupied: Set<GridPoint>, additionalExclusions: Set<GridPoint> = []) -> Snack? {
        let available = (0..<rows).flatMap { row in
            (0..<columns).map { col in GridPoint(row: row, col: col) }
        }
        .filter { !occupied.contains($0) && !additionalExclusions.contains($0) }

        guard let point = available.randomElement() else {
            return nil
        }

        let kind = SnackKind.allCases.randomElement() ?? .apple
        return Snack(point: point, kind: kind)
    }

    static func makeFestivalRouteLevel(
        id: String,
        title: String,
        area: String,
        lesson: String,
        route: [GridPoint],
        obstacles: [SnakeObstacle],
        sticker: SnakeSticker,
        contentPackID: String
    ) -> SnakeRouteLevel {
        SnakeRouteLevel(
            id: id,
            title: title,
            area: area,
            lesson: lesson,
            route: route,
            obstacles: obstacles,
            sticker: sticker,
            contentPackID: contentPackID,
            huluPlanetVersionTag: huluPlanetIntegrationVersion
        )
    }

    static func startingSnake(for level: SnakeRouteLevel) -> [GridPoint] {
        guard let start = level.route.first else { return startingSnake }

        let tail = [
            GridPoint(row: start.row, col: max(start.col - 1, 0)),
            GridPoint(row: start.row, col: max(start.col - 2, 0))
        ]
        return [start] + tail
    }

    private static func points(_ pairs: [(Int, Int)]) -> [GridPoint] {
        pairs.map { GridPoint(row: $0.0, col: $0.1) }
    }
}
