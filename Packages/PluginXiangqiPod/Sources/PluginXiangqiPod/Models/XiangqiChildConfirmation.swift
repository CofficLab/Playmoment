import Foundation

enum XiangqiChildConfirmationKind: String, CaseIterable {
    case resetGame
    case leaveLesson
}

struct XiangqiChildConfirmation: Equatable, Identifiable {
    let kind: XiangqiChildConfirmationKind
    let targetLessonID: String?

    var id: String {
        [kind.rawValue, targetLessonID].compactMap(\.self).joined(separator: ":")
    }

    var title: String {
        switch kind {
        case .resetGame: "要重新摆棋盘吗？"
        case .leaveLesson: "要换到另一关吗？"
        }
    }

    var message: String {
        switch kind {
        case .resetGame: "现在的小脚印会清空。可以先复盘看看，也可以重新开始。"
        case .leaveLesson: "当前课堂目标会收起来。已经获得的星星和徽章会保留。"
        }
    }

    var confirmLabel: String {
        switch kind {
        case .resetGame: "重新开始"
        case .leaveLesson: "换一关"
        }
    }

    var cancelLabel: String {
        switch kind {
        case .resetGame: "先不重来"
        case .leaveLesson: "留在本关"
        }
    }
}
