import CoreGraphics

enum XiangqiAccessibilitySpec {
    static let minimumTouchTarget: CGFloat = 44
    static let lowReadingTextLimit = 12

    static let mainControlLabels = [
        "主题选择",
        "设置",
        "当前棋局状态",
        "星星提示",
        "低阅读模式",
        "静音开关",
        "跟随系统静音",
        "音量控制",
        "玩法选择",
        "电脑难度选择",
        "完成课堂关卡",
        "新局",
        "提示",
        "复盘",
        "悔棋",
        "小脚印记录"
    ]

    static func hasMainControlLabel(_ label: String) -> Bool {
        mainControlLabels.contains(label)
    }

    static func lowReadingStatus(from statusText: String) -> String {
        if statusText.contains("电脑") { return "电脑想想" }
        if statusText.contains("观察") { return "看一看" }
        if statusText.contains("平局") { return "一起看看" }
        if statusText.contains("完成") { return "完成啦" }
        if statusText.contains("小黑") { return "黑方走" }
        return "红方走"
    }

    static func lowReadingGuidance(from guidanceText: String) -> String {
        if guidanceText.contains("不安全") || guidanceText.contains("危险") { return "先保护小将军" }
        if guidanceText.contains("点一颗棋子") || guidanceText.contains("点亮") { return "点棋子，看星星" }
        if guidanceText.contains("复盘") || guidanceText.contains("脚印") { return "看刚才一步" }
        if guidanceText.contains("徽章") || guidanceText.contains("星星") { return "星星亮啦" }
        if guidanceText.contains("轮到小黑") { return "黑方走" }
        if guidanceText.contains("轮到小红") { return "红方走" }
        if guidanceText.contains("将军") { return "小将军危险" }
        return "慢慢看，再走棋"
    }
}
