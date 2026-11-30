import Foundation

enum XiangqiAcademyArea: String, Codable, CaseIterable, Identifiable {
    case starGateHall
    case pieceTrainingBay
    case generalCommandRoom
    case galaxyPuzzleTable
    case familyStargazingTable

    var id: String { rawValue }

    var title: String {
        switch self {
        case .starGateHall: "星门大厅"
        case .pieceTrainingBay: "棋子训练舱"
        case .generalCommandRoom: "将军指挥室"
        case .galaxyPuzzleTable: "星河残局台"
        case .familyStargazingTable: "亲子观星棋桌"
        }
    }
}

enum XiangqiAcademyAgeBand: String, Codable, CaseIterable, Identifiable {
    case introFiveToSix
    case fullRulesSevenToNine

    var id: String { rawValue }

    var title: String {
        switch self {
        case .introFiveToSix: "5-6 岁启蒙"
        case .fullRulesSevenToNine: "7-9 岁完整规则"
        }
    }
}

enum XiangqiLessonInteractionStyle: String, Codable, CaseIterable, Identifiable {
    case recognizeTapObserve
    case rulesAndStrategy

    var id: String { rawValue }

    var title: String {
        switch self {
        case .recognizeTapObserve: "识别 · 点击 · 观察"
        case .rulesAndStrategy: "完整规则 · 策略解释"
        }
    }
}

enum XiangqiLearningValue: String, Codable, CaseIterable, Identifiable {
    case ruleAwareness
    case spatialReasoning
    case logicalPlanning
    case riskJudgment
    case patienceAndFocus
    case reviewSkill
    case familyCommunication
    case emotionalRegulation

    var id: String { rawValue }

    var title: String {
        switch self {
        case .ruleAwareness: "规则意识"
        case .spatialReasoning: "空间推理"
        case .logicalPlanning: "逻辑规划"
        case .riskJudgment: "风险判断"
        case .patienceAndFocus: "耐心与专注"
        case .reviewSkill: "复盘能力"
        case .familyCommunication: "亲子沟通"
        case .emotionalRegulation: "情绪管理"
        }
    }

    var parentSummary: String {
        switch self {
        case .ruleAwareness: "通过轮流、合法移动、吃子和结束条件理解规则边界。"
        case .spatialReasoning: "通过横、竖、斜、九宫、河界和棋子路径观察空间关系。"
        case .logicalPlanning: "通过提示、AI 回合和复盘练习提前考虑下一步。"
        case .riskJudgment: "通过将军、被吃和将死提醒识别危险。"
        case .patienceAndFocus: "通过短关卡和温和提示鼓励先观察再下。"
        case .reviewSkill: "通过最后一步高亮和复盘看看回顾关键变化。"
        case .familyCommunication: "通过亲子观星棋桌引导一起讨论为什么应将。"
        case .emotionalRegulation: "通过鼓励语和无惩罚评价帮助孩子平稳面对输赢。"
        }
    }
}

enum XiangqiAcademyCharacter: String, Codable, CaseIterable, Identifiable {
    case redGeneral
    case blackGeneral
    case kalak
    case starReferee
    case hallKeeper

    var id: String { rawValue }

    var title: String {
        switch self {
        case .redGeneral: "小红将军"
        case .blackGeneral: "小黑将军"
        case .kalak: "卡拉克"
        case .starReferee: "星星裁判"
        case .hallKeeper: "棋馆馆长"
        }
    }
}

enum XiangqiDialogueMoment: String, Codable, CaseIterable, Identifiable {
    case welcome
    case lessonStart
    case lessonComplete
    case lessonReplay
    case ruleWarning

    var id: String { rawValue }
}

struct XiangqiAcademyBadge: Codable, Equatable, Identifiable {
    let id: String
    let title: String
    let symbolName: String
    let colorHex: String
}

struct XiangqiAcademyLesson: Codable, Equatable, Identifiable {
    let id: String
    let order: Int
    let title: String
    let area: XiangqiAcademyArea
    let ageBand: XiangqiAcademyAgeBand
    let targetMinutes: ClosedRange<Int>
    let interactionStyle: XiangqiLessonInteractionStyle
    let learningGoal: String
    let learningValues: [XiangqiLearningValue]
    let prompt: String
    let successMessage: String
    let rewardBadgeID: String
}

struct XiangqiEndgamePuzzle: Codable, Equatable, Identifiable {
    let id: String
    let order: Int
    let title: String
    let ageBand: XiangqiAcademyAgeBand
    let learningGoal: String
    let prompt: String
    let successMessage: String
    let board: XiangqiBoard
    let sideToMove: XiangqiSide
    let solution: XiangqiMove
}

struct XiangqiDialogueLine: Codable, Equatable, Identifiable {
    let id: String
    let speaker: XiangqiAcademyCharacter
    let moment: XiangqiDialogueMoment
    let text: String
}
