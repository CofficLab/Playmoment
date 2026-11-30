import Foundation

enum XiangqiAcademyVisualSpec {
    static let mainVisual = XiangqiAcademyMainVisual(
        title: "小将军棋馆",
        subtitle: "漂浮在星门广场旁的发光棋子星舰",
        systemImage: "sparkles.rectangle.stack.fill",
        primaryColorHex: "1B9AAA",
        accentColorHex: "FFB000",
        accessibilityLabel: "小将军棋馆主视觉，星门、棋盘和发光星星"
    )

    static let characters: [XiangqiAcademyCharacterVisual] = [
        XiangqiAcademyCharacterVisual(character: .redGeneral, systemImage: "figure.fencing", colorHex: "E33D4E", shapeKeyword: "圆盔小队长", roleSummary: "主动观察和温和进攻"),
        XiangqiAcademyCharacterVisual(character: .blackGeneral, systemImage: "shield.lefthalf.filled", colorHex: "27364A", shapeKeyword: "深蓝护盾伙伴", roleSummary: "防守、应将和复盘"),
        XiangqiAcademyCharacterVisual(character: .kalak, systemImage: "leaf.fill", colorHex: "F29E4C", shapeKeyword: "呼噜星球松鼠伙伴", roleSummary: "低龄陪伴和情绪缓冲"),
        XiangqiAcademyCharacterVisual(character: .starReferee, systemImage: "star.circle.fill", colorHex: "8F6BFF", shapeKeyword: "星星哨灯", roleSummary: "公平轮流和规则提示"),
        XiangqiAcademyCharacterVisual(character: .hallKeeper, systemImage: "building.columns.fill", colorHex: "176B5A", shapeKeyword: "棋馆导师", roleSummary: "章节安排和成长仪式")
    ]

    static let areas: [XiangqiAcademyAreaVisual] = [
        XiangqiAcademyAreaVisual(area: .starGateHall, systemImage: "sparkles", colorHex: "1B9AAA", mapOrder: 1, visualHook: "星门入口、发光路线、柔和引导箭头"),
        XiangqiAcademyAreaVisual(area: .pieceTrainingBay, systemImage: "circle.grid.cross.fill", colorHex: "256EFF", mapOrder: 2, visualHook: "训练光圈、棋子投影、路径高亮"),
        XiangqiAcademyAreaVisual(area: .generalCommandRoom, systemImage: "shield.checkered", colorHex: "E33D4E", mapOrder: 3, visualHook: "小地图、温和警示星光、指挥屏幕"),
        XiangqiAcademyAreaVisual(area: .galaxyPuzzleTable, systemImage: "star.circle.fill", colorHex: "8F6BFF", mapOrder: 4, visualHook: "星河棋盘、残局浮岛、发光目标点"),
        XiangqiAcademyAreaVisual(area: .familyStargazingTable, systemImage: "person.2.fill", colorHex: "F29E4C", mapOrder: 5, visualHook: "圆形观星桌、双座位、温和夜空")
    ]

    static let rewards: [XiangqiAcademyRewardVisual] = [
        XiangqiAcademyRewardVisual(id: "hall-banner", title: "棋馆旗帜", systemImage: "flag.fill", colorHex: "1B9AAA"),
        XiangqiAcademyRewardVisual(id: "galaxy-board", title: "星河棋盘", systemImage: "square.grid.3x3.fill", colorHex: "256EFF"),
        XiangqiAcademyRewardVisual(id: "kalak-figure", title: "卡拉克摆件", systemImage: "leaf.circle.fill", colorHex: "F29E4C"),
        XiangqiAcademyRewardVisual(id: "general-badge-wall", title: "小将军徽章墙", systemImage: "seal.fill", colorHex: "FFB000")
    ]

    static func areaVisual(for area: XiangqiAcademyArea) -> XiangqiAcademyAreaVisual? {
        areas.first { $0.area == area }
    }
}

struct XiangqiAcademyMainVisual: Codable, Equatable {
    let title: String
    let subtitle: String
    let systemImage: String
    let primaryColorHex: String
    let accentColorHex: String
    let accessibilityLabel: String
}

struct XiangqiAcademyCharacterVisual: Codable, Equatable, Identifiable {
    let character: XiangqiAcademyCharacter
    let systemImage: String
    let colorHex: String
    let shapeKeyword: String
    let roleSummary: String

    var id: XiangqiAcademyCharacter { character }
}

struct XiangqiAcademyAreaVisual: Codable, Equatable, Identifiable {
    let area: XiangqiAcademyArea
    let systemImage: String
    let colorHex: String
    let mapOrder: Int
    let visualHook: String

    var id: XiangqiAcademyArea { area }
}

struct XiangqiAcademyRewardVisual: Codable, Equatable, Identifiable {
    let id: String
    let title: String
    let systemImage: String
    let colorHex: String
}
