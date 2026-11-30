import Foundation

/// 游戏入口元数据：由宿主清单声明，游戏插件在 ActivityBar 模式下消费。
///
/// 独立 App 不传入口（插件保持直接注入内容区的旧行为）；合集 App 为每个
/// 游戏声明一个入口，macOS 渲染为 ActivityBar 竖栏图标，iOS 渲染为游戏库卡片。
public struct GameActivityEntry: Sendable, Equatable {
    public let id: String
    public let title: String
    public let systemImage: String
    public let order: Int
    /// iOS 内容壳是否包一层纵向 ScrollView；棋盘游戏自管滚动与布局时置 false。
    public var scrollsContent: Bool = true

    public init(
        id: String,
        title: String,
        systemImage: String,
        order: Int,
        scrollsContent: Bool = true
    ) {
        self.id = id
        self.title = title
        self.systemImage = systemImage
        self.order = order
        self.scrollsContent = scrollsContent
    }
}