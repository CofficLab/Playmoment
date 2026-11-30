#if os(iOS)
    import SwiftUI

    /// 泡泡矿场插件，提供扫雷启蒙寻宝游戏的视图集成和工具栏功能
    actor MinesweeperPlugin: DotMineSuperPlugin {
        // MARK: - Basic Properties

        static let shared = MinesweeperPlugin()

        /// 插件级唯一对局状态机：主视图与设置面板共用同一实例。
        @MainActor static let sharedViewModel = MinesweeperViewModel()

        static var displayName: String { "泡泡矿场" }

        static var description: String { "扫雷启蒙寻宝游戏" }

        static var iconName: String { "flag.circle" }

        static var category: PluginCategory { .game }

        /// 插件的注册顺序
        nonisolated static var order: Int { 20 }

        // MARK: - Lifecycle

        /// 初始化扫雷插件
        init() {}

        // MARK: - View Methods

        /// 提供扫雷游戏的主标签页视图
        /// - Parameters:
        ///   - reason: 请求原因
        ///   - currentSceneName: 当前激活的场景名
        ///   - demoMode: 是否为演示模式
        /// - Returns: 包含视图和标签的元组
        @MainActor func addTabView(reason: String, currentSceneName: String?, demoMode: Bool) -> (view: AnyView, label: String)? {
            return (
                view: AnyView(MinesweeperView(viewModel: Self.sharedViewModel)),
                label: self.title
            )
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
