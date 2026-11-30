import Foundation
import GameActivityKit
import KernelCore
import ProviderContentView
import ProviderToolbar
import SwiftUI

/// 泡泡矿场插件 —— 面向儿童的扫雷启蒙寻宝游戏（DotMine 的 KernelCore 接入层）。
///
/// 单一内核架构（docs/plans/2026-09-03-appfactory-single-kernel.md Task 7）：
/// - `KernelCore` 是唯一 Provider 注册表：`onBoot` 将 `AppProvider` /
///   `PluginProvider` 逐个注册进内核，供跨插件 `resolveProvider`。
/// - `ProviderManager` 仅保留为视图层便捷引用（RootView 环境注入），
///   不再承担 Provider 注册表职责。
/// - 主视图：`AppTabView().inRootView(providers:)`；外观主题统一由宿主
///   ThemePack（设置-外观）提供，插件内不再自建主题系统。
/// - 设置入口与 XiangqiPod / SudokuPod 一致：macOS 把重开 / 提示 / 复盘与设置
///   挂到窗口工具栏右侧，popover 打开独立设置面板，页面只留棋盘。
@MainActor
public final class DotMinePlugin: SuperPlugin {
    public nonisolated static let pluginID = "com.coffic.appfactory.plugin.dotmine"

    /// macOS 工具栏对局命令与设置入口的稳定 id，供激活时注册、停用时移除。
    nonisolated static let toolbarRestartItemID = "\(pluginID).toolbar-restart"
    nonisolated static let toolbarHintItemID = "\(pluginID).toolbar-hint"
    nonisolated static let toolbarReviewItemID = "\(pluginID).toolbar-review"
    nonisolated static let toolbarSettingsItemID = "\(pluginID).toolbar-settings"

    /// 工具栏补充项：卸载时必须显式移除，避免残留按钮。
    nonisolated static let macOSSupplementaryToolbarItemIDs = [
        toolbarRestartItemID,
        toolbarHintItemID,
        toolbarReviewItemID,
        toolbarSettingsItemID,
    ]

    public let id: String
    public let order = 500
    public let metadata: PluginMetadata

    /// 视图层便捷引用：App/Plugin Provider（与 KernelCore 注册的实例相同）。
    private let manager: ProviderManager

    /// 合集 App 的 ActivityBar 入口；nil 表示独立 App 模式。
    private let activityEntry: GameActivityEntry?

    public var name: String { "泡泡矿场" }

    /// - Parameters:
    ///   - policy: 启用策略由宿主决定。
    ///   - activityEntry: 非 nil 时以 ActivityBar 入口形式贡献游戏（合集 App），
    ///     nil 时保持独立 App 的直接内容注入。
    public init(policy: PluginEnablePolicy = .disabledByDefault, activityEntry: GameActivityEntry? = nil) {
        self.activityEntry = activityEntry
        let m = ProviderManager()
        manager = m
        id = Self.pluginID
        metadata = PluginMetadata(
            id: Self.pluginID,
            name: "泡泡矿场",
            description: "面向儿童的扫雷启蒙寻宝游戏。",
            category: .general,
            stage: .preview,
            policy: policy
        )
    }

    // MARK: - Lifecycle

    public func onBoot(kernel: KernelCoreContainer) throws {
        // KernelCore 作为唯一 Provider 注册表：逐个注册，供跨插件解析。
        try kernel.registerProvider(AppProvider.self, manager.app)
        try kernel.registerProvider(PluginProvider.self, manager.plugin)
        // ProviderManager 保留为视图层便捷引用（与上面注册的实例相同）。
        try kernel.registerProvider(ProviderManager.self, manager)
        if let activityEntry {
            GameActivityInstaller.install(
                kernel: kernel,
                pluginID: id,
                entry: activityEntry,
                surfaces: .all,
                macOSToolbarItems: Self.macOSToolbarItemsFactory()
            ) { [manager] in
                AnyView(AppTabView().inRootView(providers: manager, embedded: true))
            }
        } else {
            #if os(macOS)
            // 独立 App 模式没有 ActivityBar 生命周期钩子，开机即挂工具栏入口。
            kernel.resolveProvider((any ToolbarProviding).self)?
                .addToolbarItems(Self.macOSToolbarItemsFactory()?() ?? [])
            #endif
            kernel.resolveProvider((any ContentViewProviding).self)?
                .setContentView(AnyView(
                    AppTabView().inRootView(providers: manager)
                ))
        }
    }

    public func onShutdown(kernel: KernelCoreContainer) throws {
        if let activityEntry {
            GameActivityInstaller.uninstall(
                kernel: kernel,
                entry: activityEntry,
                macOSToolbarItemIDs: Self.macOSSupplementaryToolbarItemIDs
            )
        } else {
            #if os(macOS)
            kernel.resolveProvider((any ToolbarProviding).self)?
                .removeToolbarItems(ids: Set(Self.macOSSupplementaryToolbarItemIDs))
            #endif
            kernel.resolveProvider((any ContentViewProviding).self)?.setContentView(nil)
        }
    }

    // MARK: - macOS Toolbar

    private static func macOSToolbarItemsFactory() -> (@MainActor () -> [ProviderToolbar.ToolbarItem])? {
        #if os(macOS)
        let viewModel = MinesweeperPlugin.sharedViewModel
        return {
            [
                ProviderToolbar.ToolbarItem(
                    id: toolbarRestartItemID,
                    title: "重新开始",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 240
                ) {
                    MinesweeperToolbarCommandButton(viewModel: viewModel, command: .restart)
                },
                ProviderToolbar.ToolbarItem(
                    id: toolbarHintItemID,
                    title: "提示一下",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 250
                ) {
                    MinesweeperToolbarCommandButton(viewModel: viewModel, command: .hint)
                },
                ProviderToolbar.ToolbarItem(
                    id: toolbarReviewItemID,
                    title: "再看一次数字朋友",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 260
                ) {
                    MinesweeperToolbarCommandButton(viewModel: viewModel, command: .review)
                },
                ProviderToolbar.ToolbarItem(
                    id: toolbarSettingsItemID,
                    title: "设置",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 280
                ) {
                    MinesweeperToolbarSettingsButton(viewModel: viewModel)
                },
            ]
        }
        #else
        return nil
        #endif
    }
}
