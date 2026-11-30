#if os(iOS)
    import SwiftUI
    import UIKit
    actor iOSLinkGamePlugin: LinkPodSuperPlugin {
        // MARK: - Basic Properties

        /// 插件的唯一标识符
        nonisolated var id: String { "LinkGame" }

        /// 插件的标签（用于显示和标识）
        nonisolated var label: String { "连连看" }

        /// 插件的标题
        nonisolated var title: String { "经典连连看" }

        /// 插件的描述
        nonisolated var description: String { "针对 iOS 优化的连连看游戏" }

        /// 插件的图标名称
        nonisolated var iconName: String { "heart.square" }

        /// 插件注册顺序
        static var order: Int { 21 }

        static var category: PluginCategory { .game }

        /// 插件是否应该注册到系统中
        static var shouldRegister: Bool {
            return true
        }

        // MARK: - Instance

        static let shared = iOSLinkGamePlugin()

        // MARK: - View Methods

        /// 添加标签页视图
        @MainActor func addTabView(reason: String, currentSceneName: String?, demoMode: Bool) -> (view: AnyView, label: String)? {
            return (view: AnyView(LinkGameView(viewModel: LinkGameViewModel.shared)), label: self.label)
        }
    }

    // MARK: - Preview

    #Preview("App") {
        ContentLayout()
            .hideTabPicker()
            .inRootView()
            .withDebugBar()
    }

#endif
