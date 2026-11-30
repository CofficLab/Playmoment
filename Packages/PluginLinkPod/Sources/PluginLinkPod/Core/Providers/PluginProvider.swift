import LumiUI
import Combine
import Foundation
import GameLogKit
import ObjectiveC.runtime
import OSLog
import SwiftUI

/// 插件提供者，管理插件的生命周期和UI贡献
@MainActor
public final class PluginProvider: ObservableObject, SuperLog {
    /// 日志标识符
    nonisolated public static let emoji = "🔌"

    /// 是否启用详细日志输出
    nonisolated public static let verbose = false

    /// 已加载的插件列表
    @Published private(set) var plugins: [any LinkPodSuperPlugin] = []

    /// 插件是否已加载完成
    @Published private(set) var isLoaded: Bool = false

    /// 当前激活的场景名称
    @Published private(set) var currentSceneName: String?

    /// Combine 订阅集合
    private var cancellables = Set<AnyCancellable>()

    /// 初始化插件提供者（自动发现并注册所有插件）
    public init(autoDiscover: Bool = true) {
        if autoDiscover {
            autoDiscoverAndRegisterPlugins()
        }
    }

    // MARK: - View Aggregation

    /// 获取所有插件提供的标签页视图
    func getTabViews(reason: String, demoMode: Bool = false) -> [(view: AnyView, label: String)] {
        let tabViews = plugins.compactMap { plugin in
            plugin.addTabView(reason: reason, currentSceneName: currentSceneName, demoMode: demoMode)
        }
        return tabViews
    }

    /// 将内容依序用所有插件的 RootView 包裹（链式装配）
    func wrapWithCurrentRoot<Content>(@ViewBuilder content: () -> Content) -> AnyView? where Content: View {
        var wrapped: AnyView = AnyView(content())

        for plugin in plugins {
            wrapped = plugin.wrapRoot(wrapped)
        }

        return wrapped
    }

    /// 获取所有插件提供的工具栏按钮
    func getToolBarButtons() -> [(id: String, view: AnyView)] {
        let buttons = plugins.flatMap { $0.addToolBarButtons() }
        return buttons
    }

    func getPlugins(in category: PluginCategory) -> [any LinkPodSuperPlugin] {
        plugins.filter { type(of: $0).category == category }
    }

    /// 显式注册所有插件（SPM 包内无法依赖 objc 运行时自动发现）。
    private func autoDiscoverAndRegisterPlugins() {
        var discoveredItems: [(instance: any LinkPodSuperPlugin, order: Int)] = []
        // 游戏插件（按平台二选一：macOS 用 AppKit 实现，iOS 用 UIKit 实现）
        #if os(macOS)
        discoveredItems.append((macOSLinkGamePlugin.shared, type(of: macOSLinkGamePlugin.shared).order))
        #else
        discoveredItems.append((iOSLinkGamePlugin.shared, type(of: iOSLinkGamePlugin.shared).order))
        #endif
        discoveredItems.sort { $0.order < $1.order }

        let sortedPlugins = discoveredItems.map { $0.instance }
        self.plugins = sortedPlugins
        self.isLoaded = true

        for plugin in sortedPlugins {
            plugin.onRegister()
            plugin.onEnable()
        }

        NotificationCenter.default.post(
            name: NSNotification.Name("PluginsDidLoad"),
            object: self
        )

        if Self.verbose {
            os_log("\\(self.t)✅ Explicit registration complete. Loaded \\(sortedPlugins.count) plugins.")
        }
    }

    /// 获取所有插件提供的状态视图
    /// - Returns: 状态视图数组
    func getStateViews() -> [AnyView] {
        plugins.compactMap { $0.addStateView(currentSceneName: currentSceneName) }
    }

    /// 重新加载插件
    func reloadPlugins() {
        isLoaded = false
        autoDiscoverAndRegisterPlugins()
    }
}

// MARK: - Preview

#Preview("App") {
    ContentLayout()
        .hideTabPicker()
        .inRootView()
        .withDebugBar()
}