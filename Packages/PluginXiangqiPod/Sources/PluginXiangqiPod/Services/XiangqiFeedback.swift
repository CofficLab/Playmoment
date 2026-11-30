import Foundation

#if os(iOS)
import UIKit
#endif

enum XiangqiFeedbackEvent: String, CaseIterable {
    case selection
    case movePlaced
    case invalidMove

    var accessibilityPurpose: String {
        switch self {
        case .selection: "选中棋子"
        case .movePlaced: "完成落子"
        case .invalidMove: "提示错误"
        }
    }
}

@MainActor
protocol XiangqiFeedbackPerforming {
    func perform(_ event: XiangqiFeedbackEvent)
}

struct XiangqiFeedbackController: XiangqiFeedbackPerforming {
    func perform(_ event: XiangqiFeedbackEvent) {
        #if os(iOS)
        switch event {
        case .selection:
            UISelectionFeedbackGenerator().selectionChanged()
        case .movePlaced:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .invalidMove:
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        }
        #else
        _ = event
        #endif
    }
}
