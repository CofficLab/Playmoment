import CoreGraphics

enum XiangqiInterfaceSpec {
    static let panelCornerRadius: CGFloat = 8
    static let panelPadding: CGFloat = 14
    static let sectionSpacing: CGFloat = 10
    static let groupedButtonPadding: CGFloat = 10
    static let minimumCommandHeight = XiangqiAccessibilitySpec.minimumTouchTarget
    static let compactPillCornerRadius: CGFloat = 8
    static let compactPillHorizontalPadding: CGFloat = 8
    static let compactPillVerticalPadding: CGFloat = 7
    static let lessonTileSide: CGFloat = 44
    static let smallScreenMinimumContentWidth: CGFloat = 320
    static let dynamicTypeCommandGridMinimumWidth: CGFloat = 76
    static let compactStatusMaxLines = 2
    static let guidanceMaxLines = 3
    static let warningMaxLines = 3

    static let segmentedControlPurposes = [
        "玩法选择",
        "电脑难度选择",
        "主题选择"
    ]

    static let commandButtonLabels = [
        "新局",
        "提示",
        "复盘",
        "悔棋",
        "完成课堂关卡",
        "设置"
    ]

    static let childConfirmationActionOrder = [
        "cancel",
        "destructiveConfirm"
    ]

    static func supportsReleaseTouchTargets(commandHeight: CGFloat) -> Bool {
        commandHeight >= XiangqiAccessibilitySpec.minimumTouchTarget
    }

    static func supportsSmallScreenDynamicTypeLayout(contentWidth: CGFloat) -> Bool {
        let twoColumnCommands = dynamicTypeCommandGridMinimumWidth * 2 + groupedButtonPadding * 2
        return contentWidth >= smallScreenMinimumContentWidth
            && twoColumnCommands <= contentWidth
            && compactStatusMaxLines >= 2
            && guidanceMaxLines >= 3
            && warningMaxLines >= 3
    }
}
