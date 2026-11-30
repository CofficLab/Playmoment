import Foundation

enum XiangqiAcademyEngine {
    static let dialogueLines: [XiangqiDialogueLine] = [
        dialogue("welcome-kalak", .kalak, .welcome, "欢迎来到小将军棋馆。"),
        dialogue("welcome-keeper", .hallKeeper, .welcome, "今天从一小步开始。"),
        dialogue("start-kalak", .kalak, .lessonStart, "我陪你一起找线索。"),
        dialogue("start-red", .redGeneral, .lessonStart, "我来带你看进攻路线。"),
        dialogue("start-black", .blackGeneral, .lessonStart, "先慢慢观察，再走棋。"),
        dialogue("start-referee", .starReferee, .lessonStart, "规则星光已经亮起。"),
        dialogue("start-keeper", .hallKeeper, .lessonStart, "这张棋桌准备好了。"),
        dialogue("complete-kalak", .kalak, .lessonComplete, "星星已经记住你的努力。"),
        dialogue("complete-keeper", .hallKeeper, .lessonComplete, "徽章墙又亮了一格。"),
        dialogue("replay-referee", .starReferee, .lessonReplay, "这关已经完成，可以再观察一次。"),
        dialogue("warning-referee", .starReferee, .ruleWarning, "这一步先停一停，看看规则。")
    ]

    static let badges: [XiangqiAcademyBadge] = [
        XiangqiAcademyBadge(id: "stargate-first-step", title: "星门第一步", symbolName: "sparkles", colorHex: "1B9AAA"),
        XiangqiAcademyBadge(id: "rook-runner", title: "小车快跑", symbolName: "arrow.left.and.right", colorHex: "256EFF"),
        XiangqiAcademyBadge(id: "horse-jumper", title: "马步小跳", symbolName: "point.3.connected.trianglepath.dotted", colorHex: "7AC943"),
        XiangqiAcademyBadge(id: "cannon-star", title: "星炮训练", symbolName: "scope", colorHex: "FFB000"),
        XiangqiAcademyBadge(id: "general-guard", title: "小将军守护", symbolName: "shield.fill", colorHex: "E33D4E"),
        XiangqiAcademyBadge(id: "galaxy-puzzle", title: "星河观察员", symbolName: "star.circle.fill", colorHex: "8F6BFF"),
        XiangqiAcademyBadge(id: "family-table", title: "亲子棋桌", symbolName: "person.2.fill", colorHex: "F29E4C")
    ]

    static let lessons: [XiangqiAcademyLesson] = [
        lesson(1, "认识棋盘", .starGateHall, .introFiveToSix, "认识九路、十行和河界", [.spatialReasoning, .patienceAndFocus], "跟着卡拉克点亮棋盘上的星路。", "你找到棋盘的星路了。", "stargate-first-step"),
        lesson(2, "红黑小队", .starGateHall, .introFiveToSix, "区分红方和黑方", [.ruleAwareness, .spatialReasoning], "把小红队和小黑队认出来。", "两个小队都准备好了。", "stargate-first-step"),
        lesson(3, "车的直线", .pieceTrainingBay, .introFiveToSix, "学习车横竖直走", [.spatialReasoning, .ruleAwareness], "让小车沿着亮线前进。", "小车跑得又直又稳。", "rook-runner"),
        lesson(4, "马的跳步", .pieceTrainingBay, .introFiveToSix, "学习马走日和蹩马腿", [.spatialReasoning, .logicalPlanning], "帮马找到没有被挡住的小跳步。", "马步跳成功了。", "horse-jumper"),
        lesson(5, "炮架星光", .pieceTrainingBay, .introFiveToSix, "学习炮移动和隔山打子", [.spatialReasoning, .logicalPlanning], "找到炮和目标中间的炮架。", "星炮找到了炮架。", "cannon-star"),
        lesson(6, "相象守河", .pieceTrainingBay, .introFiveToSix, "学习相象走田和不过河", [.ruleAwareness, .spatialReasoning], "让相象守在自己的星河这边。", "相象把家守好了。", "general-guard"),
        lesson(7, "士的斜路", .pieceTrainingBay, .introFiveToSix, "学习士在九宫斜走", [.ruleAwareness, .spatialReasoning], "沿着九宫里的斜线走一步。", "小卫士站到位置了。", "general-guard"),
        lesson(8, "帅和将", .generalCommandRoom, .introFiveToSix, "认识帅将和九宫", [.riskJudgment, .spatialReasoning], "帮小将军留在九宫里。", "小将军很安全。", "general-guard"),
        lesson(9, "过河小兵", .pieceTrainingBay, .introFiveToSix, "学习兵卒前进和过河后横走", [.ruleAwareness, .logicalPlanning], "让小兵过河后看看新路线。", "小兵发现了新方向。", "rook-runner"),
        lesson(10, "轮流走棋", .familyStargazingTable, .introFiveToSix, "学习轮流和吃子", [.ruleAwareness, .familyCommunication, .emotionalRegulation], "和家人轮流走一步。", "你们完成了一次公平轮流。", "family-table"),
        lesson(11, "什么是将军", .generalCommandRoom, .fullRulesSevenToNine, "识别将军", [.riskJudgment, .ruleAwareness], "找出哪颗棋子让小将军遇到危险。", "你看到了将军信号。", "general-guard"),
        lesson(12, "如何应将", .generalCommandRoom, .fullRulesSevenToNine, "学习解除将军", [.riskJudgment, .logicalPlanning], "先保护小将军，再继续前进。", "危险解除，小将军安全了。", "general-guard"),
        lesson(13, "避免照面", .generalCommandRoom, .fullRulesSevenToNine, "理解将帅照面", [.ruleAwareness, .riskJudgment], "不要让两个小将军隔空相望。", "你挡住了危险星路。", "general-guard"),
        lesson(14, "一步吃子", .galaxyPuzzleTable, .fullRulesSevenToNine, "寻找安全吃子", [.riskJudgment, .logicalPlanning], "观察哪一步能吃子又不让帅危险。", "这一步又稳又聪明。", "galaxy-puzzle"),
        lesson(15, "保护小将军", .generalCommandRoom, .fullRulesSevenToNine, "保护己方帅将", [.riskJudgment, .patienceAndFocus], "先看小将军身边有没有危险。", "你守住了指挥室。", "general-guard"),
        lesson(16, "车马配合", .galaxyPuzzleTable, .fullRulesSevenToNine, "理解车马基础配合", [.logicalPlanning, .spatialReasoning], "让车和马一起照亮路线。", "车马配合成功。", "galaxy-puzzle"),
        lesson(17, "炮架小题", .galaxyPuzzleTable, .fullRulesSevenToNine, "寻找炮架和目标", [.spatialReasoning, .logicalPlanning], "数一数炮和目标中间是不是一颗棋子。", "你找到了正确炮架。", "cannon-star"),
        lesson(18, "过河兵小题", .galaxyPuzzleTable, .fullRulesSevenToNine, "使用过河兵制造威胁", [.logicalPlanning, .riskJudgment], "让过河小兵选择最安全的方向。", "小兵帮上忙了。", "rook-runner"),
        lesson(19, "一步将死", .galaxyPuzzleTable, .fullRulesSevenToNine, "寻找一步将死", [.riskJudgment, .logicalPlanning], "找到让对方小将军无路可走的一步。", "你完成了星河将死题。", "galaxy-puzzle"),
        lesson(20, "小将军综合挑战", .familyStargazingTable, .fullRulesSevenToNine, "综合练习观察、应将和复盘", [.reviewSkill, .familyCommunication, .emotionalRegulation], "和家人一起完成最后的棋馆挑战。", "小将军棋馆为你点亮徽章墙。", "family-table")
    ]

    static func lesson(id: String) -> XiangqiAcademyLesson? {
        lessons.first { $0.id == id }
    }

    static func badge(id: String) -> XiangqiAcademyBadge? {
        badges.first { $0.id == id }
    }

    static func dialogue(for moment: XiangqiDialogueMoment, speaker: XiangqiAcademyCharacter? = nil) -> XiangqiDialogueLine {
        let momentLines = dialogueLines.filter { $0.moment == moment }
        if let speaker, let speakerLine = momentLines.first(where: { $0.speaker == speaker }) {
            return speakerLine
        }
        return momentLines.first ?? dialogueLines[0]
    }

    static func lessonStartText(for lesson: XiangqiAcademyLesson) -> String {
        let line = dialogue(for: .lessonStart, speaker: mentor(for: lesson))
        return "\(line.speaker.title)：\(line.text) \(lesson.area.title)：\(lesson.prompt)"
    }

    static func lessonCompletionText(
        for lesson: XiangqiAcademyLesson,
        badgeTitle: String,
        starCount: Int,
        alreadyCompleted: Bool
    ) -> String {
        if alreadyCompleted {
            let line = dialogue(for: .lessonReplay)
            return "\(line.speaker.title)：\(line.text) \(badgeTitle)徽章已经点亮，累计\(starCount)颗星。"
        }
        let line = dialogue(for: .lessonComplete)
        return "\(line.speaker.title)：\(lesson.successMessage) \(line.text) 收到1颗星和\(badgeTitle)徽章，累计\(starCount)颗星。"
    }

    private static func mentor(for lesson: XiangqiAcademyLesson) -> XiangqiAcademyCharacter {
        switch lesson.area {
        case .starGateHall: .kalak
        case .pieceTrainingBay: lesson.order <= 5 ? .redGeneral : .blackGeneral
        case .generalCommandRoom: .starReferee
        case .galaxyPuzzleTable: .kalak
        case .familyStargazingTable: .hallKeeper
        }
    }

    private static func dialogue(
        _ id: String,
        _ speaker: XiangqiAcademyCharacter,
        _ moment: XiangqiDialogueMoment,
        _ text: String
    ) -> XiangqiDialogueLine {
        XiangqiDialogueLine(id: id, speaker: speaker, moment: moment, text: text)
    }

    private static func lesson(
        _ order: Int,
        _ title: String,
        _ area: XiangqiAcademyArea,
        _ ageBand: XiangqiAcademyAgeBand,
        _ learningGoal: String,
        _ learningValues: [XiangqiLearningValue],
        _ prompt: String,
        _ successMessage: String,
        _ rewardBadgeID: String
    ) -> XiangqiAcademyLesson {
        XiangqiAcademyLesson(
            id: "lesson-\(String(format: "%02d", order))",
            order: order,
            title: title,
            area: area,
            ageBand: ageBand,
            targetMinutes: ageBand.targetMinutes,
            interactionStyle: ageBand.interactionStyle,
            learningGoal: learningGoal,
            learningValues: learningValues,
            prompt: prompt,
            successMessage: successMessage,
            rewardBadgeID: rewardBadgeID
        )
    }
}

private extension XiangqiAcademyAgeBand {
    var targetMinutes: ClosedRange<Int> {
        switch self {
        case .introFiveToSix: 1...2
        case .fullRulesSevenToNine: 2...3
        }
    }

    var interactionStyle: XiangqiLessonInteractionStyle {
        switch self {
        case .introFiveToSix: .recognizeTapObserve
        case .fullRulesSevenToNine: .rulesAndStrategy
        }
    }
}
