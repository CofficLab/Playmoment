import Foundation
import GameActivityKit
import KernelCore
import ProviderContentView
import ProviderToolbar
import SwiftUI

/// 植物保卫战插件 —— 棋盘对局能力。
///
/// 参照 XiangqiPodPlugin / SudokuPodPlugin 的模式：插件在 `onBoot` 阶段把主视图
/// 注入内容区；macOS 的开始/重开、暂停/继续与设置入口挂到窗口工具栏右侧，
/// iOS 由视图头部齿轮打开设置。
@MainActor
public final class PlantDefensePodPlugin: SuperPlugin {
    public nonisolated static let pluginID = "com.coffic.appfactory.plugin.plantdefensepod"

    /// macOS 工具栏对局命令与设置入口的稳定 id，供激活时注册、停用时移除。
    nonisolated static let toolbarNewGameItemID = "\(pluginID).toolbar-new-game"
    nonisolated static let toolbarPauseItemID = "\(pluginID).toolbar-pause"
    nonisolated static let toolbarSettingsItemID = "\(pluginID).toolbar-settings"

    /// 工具栏补充项：卸载时必须显式移除，避免残留按钮。
    nonisolated static let macOSSupplementaryToolbarItemIDs = [
        toolbarNewGameItemID,
        toolbarPauseItemID,
        toolbarSettingsItemID,
    ]

    public let id: String
    public let order = 880
    public let metadata: PluginMetadata

    /// 插件级唯一的对局状态机，主视图直接引用它。
    private let sharedViewModel = PlantDefenseViewModel()

    /// 合集 App 的 ActivityBar 入口；nil 表示独立 App 模式。
    private let activityEntry: GameActivityEntry?

    public var name: String { "植物保卫战" }

    /// - Parameters:
    ///   - policy: 启用策略由宿主决定。
    ///   - activityEntry: 非 nil 时以 ActivityBar 入口形式贡献游戏（合集 App），
    ///     nil 时保持独立 App 的直接内容注入。
    public init(policy: PluginEnablePolicy = .disabledByDefault, activityEntry: GameActivityEntry? = nil) {
        self.activityEntry = activityEntry
        id = Self.pluginID
        metadata = PluginMetadata(
            id: Self.pluginID,
            name: "植物保卫战",
            description: "植物防线：花阳光布置植物，守住一波波来犯的敌人。",
            category: .general,
            stage: .preview,
            policy: policy
        )
    }

    // MARK: - Lifecycle

    public func onBoot(kernel: KernelCoreContainer) throws {
        if let activityEntry {
            GameActivityInstaller.install(
                kernel: kernel,
                pluginID: id,
                entry: activityEntry,
                surfaces: .all,
                macOSToolbarItems: Self.macOSToolbarItemsFactory(viewModel: sharedViewModel)
            ) { [sharedViewModel] in
                AnyView(PlantDefensePodMainView(viewModel: sharedViewModel))
            }
        } else {
            #if os(macOS)
            // 独立 App 模式没有 ActivityBar 生命周期钩子，开机即挂工具栏入口。
            kernel.resolveProvider((any ToolbarProviding).self)?
                .addToolbarItems(Self.macOSToolbarItemsFactory(viewModel: sharedViewModel)?() ?? [])
            #endif
            kernel.resolveProvider((any ContentViewProviding).self)?
                .setContentView(AnyView(PlantDefensePodMainView(viewModel: sharedViewModel)))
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

    private static func macOSToolbarItemsFactory(
        viewModel: PlantDefenseViewModel
    ) -> (@MainActor () -> [ProviderToolbar.ToolbarItem])? {
        #if os(macOS)
        return {
            [
                ToolbarItem(
                    id: toolbarNewGameItemID,
                    title: "开始",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 240
                ) {
                    PlantDefenseToolbarCommandButton(viewModel: viewModel, command: .newGame)
                },
                ToolbarItem(
                    id: toolbarPauseItemID,
                    title: "暂停",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 250
                ) {
                    PlantDefenseToolbarCommandButton(viewModel: viewModel, command: .pause)
                },
                ToolbarItem(
                    id: toolbarSettingsItemID,
                    title: "设置",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 280
                ) {
                    PlantDefenseToolbarSettingsButton(viewModel: viewModel)
                },
            ]
        }
        #else
        return nil
        #endif
    }
}