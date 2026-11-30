import SwiftUI

/// iOS 游戏库卡片：插件对移动端界面的显式贡献。
///
/// 与 `GameActivityEntry` 分开定义，标题、图标、排序与内容都可独立演进；
/// 插件可以只往 iOS 添加卡片，或在 iOS 上提供与桌面不同的页面。
@MainActor
public struct MobileGameItem: Identifiable {
    public let id: String
    public let title: String
    public let systemImage: String
    public let order: Int
    /// 贡献该卡片的插件 id，用于插件禁用时隐藏、重新启用时恢复。
    public let ownerPluginID: String?
    /// 卡片被激活时构造游戏页内容。
    let makeContent: @MainActor () -> AnyView

    public init(
        id: String,
        title: String,
        systemImage: String,
        order: Int = 200,
        ownerPluginID: String? = nil,
        makeContent: @escaping @MainActor () -> AnyView
    ) {
        self.id = id
        self.title = title
        self.systemImage = systemImage
        self.order = order
        self.ownerPluginID = ownerPluginID
        self.makeContent = makeContent
    }
}