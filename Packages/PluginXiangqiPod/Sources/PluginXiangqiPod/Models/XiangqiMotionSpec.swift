import SwiftUI

enum XiangqiMotionEvent: String, CaseIterable {
    case pieceSelection
    case piecePlacement
    case pieceCapture
    case checkAlert
    case badgeReward
    case lessonEntry

    var childPurpose: String {
        switch self {
        case .pieceSelection: "选棋时让孩子确认当前棋子。"
        case .piecePlacement: "落子时给出短暂完成反馈。"
        case .pieceCapture: "吃子时强调棋盘变化但不制造压力。"
        case .checkAlert: "将军提醒只提示危险，不闪烁惊吓。"
        case .badgeReward: "徽章获得时表达奖励和完成感。"
        case .lessonEntry: "进入关卡时帮助孩子理解场景切换。"
        }
    }

    var category: XiangqiMotionCategory {
        switch self {
        case .pieceSelection, .piecePlacement, .pieceCapture, .checkAlert:
            .boardFeedback
        case .badgeReward:
            .reward
        case .lessonEntry:
            .interface
        }
    }
}

enum XiangqiMotionCategory {
    case interface
    case boardFeedback
    case reward
}

enum XiangqiReducedMotionFallback: String {
    case none
    case staticHighlight
    case textOnly
}

struct XiangqiMotionGuideline: Equatable {
    let event: XiangqiMotionEvent
    let maximumDuration: Double
    let fallback: XiangqiReducedMotionFallback
}

enum XiangqiMotionSpec {
    static let guidelines: [XiangqiMotionGuideline] = [
        .init(event: .pieceSelection, maximumDuration: 0.22, fallback: .staticHighlight),
        .init(event: .piecePlacement, maximumDuration: 0.22, fallback: .staticHighlight),
        .init(event: .pieceCapture, maximumDuration: 0.24, fallback: .staticHighlight),
        .init(event: .checkAlert, maximumDuration: 0.24, fallback: .textOnly),
        .init(event: .badgeReward, maximumDuration: 0.28, fallback: .textOnly),
        .init(event: .lessonEntry, maximumDuration: 0.18, fallback: .none)
    ]

    static func interfaceAnimation(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .easeInOut(duration: 0.18)
    }

    static func boardFeedbackAnimation(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .spring(response: 0.22, dampingFraction: 0.82)
    }

    static func rewardAnimation(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .easeOut(duration: 0.28)
    }

    static func animation(for event: XiangqiMotionEvent, reduceMotion: Bool) -> Animation? {
        guard !reduceMotion else { return nil }
        switch event.category {
        case .interface: return interfaceAnimation(reduceMotion: false)
        case .boardFeedback: return boardFeedbackAnimation(reduceMotion: false)
        case .reward: return rewardAnimation(reduceMotion: false)
        }
    }

    static func guideline(for event: XiangqiMotionEvent) -> XiangqiMotionGuideline? {
        guidelines.first { $0.event == event }
    }
}
