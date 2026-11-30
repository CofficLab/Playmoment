import Foundation

enum XiangqiHuluPlanetLinkSpec {
    static let building = XiangqiHuluPlanetBuilding(
        id: "little-general-hall",
        title: "小将军棋馆",
        placement: "星门广场旁的漂浮棋子星舰",
        entryRequirement: "主城只显示入口，不要求象棋 App 登录或联网",
        visualHook: "星门、发光棋盘、棋馆旗帜"
    )

    static let tasks: [XiangqiHuluPlanetTask] = [
        XiangqiHuluPlanetTask(
            id: "complete-piece-training",
            title: "完成一次棋子训练",
            sourceArea: .pieceTrainingBay,
            completionSignal: .lessonCompleted,
            minimumCount: 1,
            childFacingCopy: "去棋子训练舱点亮一颗训练星。"
        ),
        XiangqiHuluPlanetTask(
            id: "complete-family-table-game",
            title: "完成一次亲子观星棋桌对局",
            sourceArea: .familyStargazingTable,
            completionSignal: .localFamilyGameCompleted,
            minimumCount: 1,
            childFacingCopy: "和家人下一局，再一起复盘最后一步。"
        )
    ]

    static let rewards: [XiangqiHuluPlanetReward] = [
        XiangqiHuluPlanetReward(id: "hall-banner", title: "棋馆旗帜", kind: .decoration, affectsCoreProgress: false),
        XiangqiHuluPlanetReward(id: "galaxy-board", title: "星河棋盘", kind: .decoration, affectsCoreProgress: false),
        XiangqiHuluPlanetReward(id: "kalak-figure", title: "卡拉克摆件", kind: .decoration, affectsCoreProgress: false),
        XiangqiHuluPlanetReward(id: "general-badge-wall", title: "小将军徽章墙", kind: .decoration, affectsCoreProgress: false)
    ]

    static let resourceBoundary = XiangqiHuluPlanetResourceBoundary(
        allowedRewardKinds: [.decoration, .lightHeart],
        forbiddenEffects: ["主城等级", "付费货币", "战力数值", "排行榜优势"],
        requiresParentGateForExport: true
    )

    static let saveProtocol = XiangqiHuluPlanetSaveProtocol(
        schemaVersion: 1,
        exportKeyPrefix: "xiangqi.link.",
        requiredFields: ["schemaVersion", "contentVersion", "completedTaskIDs", "rewardIDs", "generatedAt"],
        optionalFields: ["seasonID", "localProfileSlot"],
        requiresHuluPlanetPodAtRuntime: false
    )

    static let sharedLibraryEvaluation = XiangqiSharedLibraryEvaluation(
        candidates: ["主题", "家长门", "离线验收", "存档工具", "metadata 脚本"],
        adoptBeforeOnePointZero: false,
        reason: "1.0 保持独立发布，未来抽取共享库时不得让两个 App 互相阻塞。"
    )

    static let independencePolicy = XiangqiAppIndependencePolicy(
        xiangqiBuildsStandalone: true,
        huluPlanetBuildsStandalone: true,
        noCrossAppRuntimeDependencyInOnePointZero: true,
        testBoundary: "联动规格用纯数据协议测试，不启动 HuluPlanetPod。"
    )
}

struct XiangqiHuluPlanetBuilding: Codable, Equatable {
    let id: String
    let title: String
    let placement: String
    let entryRequirement: String
    let visualHook: String
}

struct XiangqiHuluPlanetTask: Codable, Equatable, Identifiable {
    let id: String
    let title: String
    let sourceArea: XiangqiAcademyArea
    let completionSignal: XiangqiHuluPlanetCompletionSignal
    let minimumCount: Int
    let childFacingCopy: String
}

enum XiangqiHuluPlanetCompletionSignal: String, Codable, CaseIterable {
    case lessonCompleted
    case localFamilyGameCompleted
}

struct XiangqiHuluPlanetReward: Codable, Equatable, Identifiable {
    let id: String
    let title: String
    let kind: XiangqiHuluPlanetRewardKind
    let affectsCoreProgress: Bool
}

enum XiangqiHuluPlanetRewardKind: String, Codable, CaseIterable {
    case decoration
    case lightHeart
}

struct XiangqiHuluPlanetResourceBoundary: Codable, Equatable {
    let allowedRewardKinds: Set<XiangqiHuluPlanetRewardKind>
    let forbiddenEffects: [String]
    let requiresParentGateForExport: Bool
}

struct XiangqiHuluPlanetSaveProtocol: Codable, Equatable {
    let schemaVersion: Int
    let exportKeyPrefix: String
    let requiredFields: [String]
    let optionalFields: [String]
    let requiresHuluPlanetPodAtRuntime: Bool
}

struct XiangqiSharedLibraryEvaluation: Codable, Equatable {
    let candidates: [String]
    let adoptBeforeOnePointZero: Bool
    let reason: String
}

struct XiangqiAppIndependencePolicy: Codable, Equatable {
    let xiangqiBuildsStandalone: Bool
    let huluPlanetBuildsStandalone: Bool
    let noCrossAppRuntimeDependencyInOnePointZero: Bool
    let testBoundary: String
}
