import Foundation

enum XiangqiContentManifest {
    static let huluPlanetContentVersion = "xiangqi-1.0-offline"

    static let artAssetNaming = XiangqiAssetNamingRule(
        prefix: "xiangqi_art",
        pattern: "xiangqi_art_<area>_<subject>_<variant>",
        examples: [
            "xiangqi_art_stargate_hall_day",
            "xiangqi_art_character_kalak_wave",
            "xiangqi_art_badge_general_guard"
        ]
    )

    static let audioAssetNaming = XiangqiAssetNamingRule(
        prefix: "xiangqi_audio",
        pattern: "xiangqi_audio_<category>_<event>_<variant>",
        examples: [
            "xiangqi_audio_sfx_piece_place_soft",
            "xiangqi_audio_sfx_rule_warning_soft",
            "xiangqi_audio_bgm_hall_loop_calm",
            "xiangqi_audio_ambience_hall_soft"
        ]
    )

    static let qaChecklist: [XiangqiContentQAItem] = [
        qa("offline-safe", "内容不包含外链、网络请求、广告、购买或用户生成内容。"),
        qa("child-copy", "儿童可见文案短句、正向、不羞辱失败。"),
        qa("age-band", "每个关卡标注 5-6 岁启蒙或 7-9 岁完整规则。"),
        qa("rules", "棋局内容不违反将军、应将、将帅照面、困毙等完整规则。"),
        qa("accessibility", "关键棋盘信息不用颜色作为唯一表达。"),
        qa("reward", "奖励只使用星星、徽章、鼓励语或主题解锁。"),
        qa("parent", "涉及购买、外链、数据导出或诊断信息的内容先进入家长门评审。")
    ]

    static let seasonalThemeTemplate = XiangqiSeasonalContentTemplate(
        idPrefix: "season-",
        requiredFields: [
            "contentVersion",
            "seasonID",
            "displayName",
            "lessonIDs",
            "themePaletteID",
            "rewardBadgeID",
            "offlineOnly"
        ],
        qaGateIDs: qaChecklist.map(\.id)
    )

    private static func qa(_ id: String, _ text: String) -> XiangqiContentQAItem {
        XiangqiContentQAItem(id: id, text: text)
    }
}

struct XiangqiAssetNamingRule: Codable, Equatable {
    let prefix: String
    let pattern: String
    let examples: [String]
}

struct XiangqiContentQAItem: Codable, Equatable, Identifiable {
    let id: String
    let text: String
}

struct XiangqiSeasonalContentTemplate: Codable, Equatable {
    let idPrefix: String
    let requiredFields: [String]
    let qaGateIDs: [String]
}
