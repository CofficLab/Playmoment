import Foundation

enum XiangqiChildProfileAssessment {
    static let releaseDecision = XiangqiChildProfileDecision(
        version: "1.0",
        recommendation: .deferred,
        rationale: "1.0 优先保持离线、低设置成本和亲子即开即玩；多儿童档案会增加删除档案、身份区分和家长说明复杂度。",
        requiredBeforeAdoption: [
            "每个档案只使用本地昵称或图标，不要求姓名、生日或账号。",
            "创建、切换、重命名和删除档案必须在本地完成。",
            "删除档案使用儿童友好确认，不能误删其他档案。",
            "隐私摘要、家长说明、儿童安全说明和 App Store 隐私答案同步更新。",
            "迁移测试覆盖单档案存档升级为多档案存档。"
        ]
    )

    static let proposedLimits = XiangqiChildProfileLimits(
        maximumLocalProfiles: 4,
        allowedIdentifiers: [.avatar, .color, .localNickname],
        forbiddenIdentifiers: [.realName, .birthdate, .account, .preciseAge],
        requiresParentGateForExport: true
    )

    static let affectedDataScopes: [XiangqiChildProfileDataScope] = [
        .currentGame,
        .academyProgress,
        .localStats,
        .badges,
        .themeUnlocks
    ]

    static let requiredTestGates: [XiangqiChildProfileTestGate] = [
        gate("profile-isolation", "一个档案完成课程、获得星星或删除数据时，不影响其他档案。"),
        gate("single-profile-migration", "现有单档案存档升级后进入默认儿童档案，不丢失棋局、课程、星星、徽章或主题。"),
        gate("corrupt-profile-recovery", "任一档案损坏时只丢弃该档案，不清空其他档案。"),
        gate("offline-only", "多档案不引入账号、iCloud、网络同步或儿童数据上传。"),
        gate("parent-docs", "隐私摘要、家长说明、儿童安全说明和 App Store metadata 同步描述多档案行为。")
    ]

    private static func gate(_ id: String, _ requirement: String) -> XiangqiChildProfileTestGate {
        XiangqiChildProfileTestGate(id: id, requirement: requirement)
    }
}

struct XiangqiChildProfileDecision: Codable, Equatable {
    let version: String
    let recommendation: XiangqiChildProfileRecommendation
    let rationale: String
    let requiredBeforeAdoption: [String]
}

enum XiangqiChildProfileRecommendation: String, Codable, Equatable {
    case adopt
    case deferred
}

struct XiangqiChildProfileLimits: Codable, Equatable {
    let maximumLocalProfiles: Int
    let allowedIdentifiers: [XiangqiChildProfileIdentifier]
    let forbiddenIdentifiers: [XiangqiChildProfileIdentifier]
    let requiresParentGateForExport: Bool
}

enum XiangqiChildProfileIdentifier: String, Codable, Equatable {
    case account
    case avatar
    case birthdate
    case color
    case localNickname
    case preciseAge
    case realName
}

enum XiangqiChildProfileDataScope: String, Codable, Equatable, CaseIterable {
    case academyProgress
    case badges
    case currentGame
    case localStats
    case themeUnlocks
}

struct XiangqiChildProfileTestGate: Codable, Equatable, Identifiable {
    let id: String
    let requirement: String
}
