import LumiUI
import OSLog
import SwiftUI

/// `SuperPlugin` 是 Cisum 应用的插件系统核心协议。
/// 所有插件必须实现此协议以便集成到应用程序中。
///
/// 该协议定义了插件的基本属性和行为，包括：
/// - 插件的标识和显示信息
/// - 插件在不同界面区域的视图渲染方法
/// - 插件的生命周期管理方法
protocol LinkPodSuperPlugin: Actor {
    static var shared: Self { get }

    // MARK: - Basic Properties

    static var id: String { get }

    static var displayName: String { get }

    static var description: String { get }

    static var iconName: String { get }

    static var category: PluginCategory { get }

    /// 插件的唯一标识符
    nonisolated var id: String { get }

    /// 插件的标签（用于显示和标识）
    nonisolated var label: String { get }

    /// 插件的标题
    nonisolated var title: String { get }

    /// 插件的描述
    nonisolated var description: String { get }

    /// 插件的图标名称
    nonisolated var iconName: String { get }

    /// 返回插件的场景名称，如果插件提供场景则返回场景名称，否则返回 nil
    @MainActor func addSceneItem() -> String?

    /// 插件注册顺序，数字越小越先注册
    static var order: Int { get }

    /// 插件是否应该注册到系统中
    /// 开发者可通过此属性控制插件是否启用
    static var shouldRegister: Bool { get }

    // MARK: - View Methods

    /// 添加根视图包裹
    @MainActor func wrapRoot(_ content: AnyView) -> AnyView

    /// 添加引导视图
    @MainActor func addGuideView() -> AnyView?

    /// 添加状态视图
    @MainActor func addStateView(currentSceneName: String?) -> AnyView?

    /// 添加海报视图
    @MainActor func addPosterView() -> AnyView?

    /// 添加标签页视图
    @MainActor func addTabView(reason: String, currentSceneName: String?, demoMode: Bool) -> (view: AnyView, label: String)?

    /// 添加状态栏视图
    @MainActor func addStatusView() -> AnyView?

    /// 添加工具栏按钮
    @MainActor func addToolBarButtons() -> [(id: String, view: AnyView)]

    // MARK: - Lifecycle Methods

    /// 插件注册完成后的回调
    nonisolated func onRegister()
    
    /// 插件被启用时的回调
    nonisolated func onEnable()
}

// MARK: - Default Implementations

extension LinkPodSuperPlugin {
    // MARK: - Basic Properties Defaults

    static var id: String {
        String(describing: self)
            .replacingOccurrences(of: "Plugin", with: "")
    }

    static var displayName: String { id }

    static var description: String { "" }

    static var iconName: String { "puzzlepiece" }

    static var category: PluginCategory { .general }

    nonisolated var id: String {
        Self.id
    }

    nonisolated var label: String { Self.displayName }
    nonisolated var title: String { Self.displayName }
    nonisolated var description: String { Self.description }
    nonisolated var iconName: String { Self.iconName }
    
    static var order: Int { 100 }
    static var shouldRegister: Bool { true }

    // MARK: - View Methods Defaults

    @MainActor func addSceneItem() -> String? { nil }
    
    @MainActor func wrapRoot(_ content: AnyView) -> AnyView { content }
    
    @MainActor func addGuideView() -> AnyView? { nil }
    
    @MainActor func addStateView(currentSceneName: String?) -> AnyView? { nil }
    
    @MainActor func addPosterView() -> AnyView? { nil }
    
    @MainActor func addTabView(reason: String, currentSceneName: String?, demoMode: Bool) -> (view: AnyView, label: String)? { nil }
    
    @MainActor func addStatusView() -> AnyView? { nil }
    
    @MainActor func addToolBarButtons() -> [(id: String, view: AnyView)] { [] }

    // MARK: - Lifecycle Methods Defaults

    nonisolated func onRegister() {}
    nonisolated func onEnable() {}
}

// MARK: - Preview

#Preview("App") {
    ContentLayout()
        .hideTabPicker()
        .inRootView()
        .withDebugBar()
}