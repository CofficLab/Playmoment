import Foundation
import GameActivityKit
import KernelCore
import ProviderContentView
import ProviderToolbar
import SwiftUI

/// 华容道插件 —— 4×5 滑块，三套经典布局，点选 / 拖拽移动，步数与悔棋。
///
/// 与 XiangqiPod / SudokuPod 一致：`onBoot` 把主视图注入内容区，重开/悔棋
/// 与设置入口在 macOS 挂到窗口工具栏右侧，外观统一由宿主 ThemePack 提供。
@MainActor
public final class KlotskiPodPlugin: SuperPlugin {
    public nonisolated static let pluginID = "com.coffic.appfactory.plugin.klotski"

    /// macOS 工具栏对局命令与设置入口的稳定 id，供激活时注册、停用时移除。
    nonisolated static let toolbarRestartItemID = "\(pluginID).toolbar-restart"
    nonisolated static let toolbarUndoItemID = "\(pluginID).toolbar-undo"
    nonisolated static let toolbarSettingsItemID = "\(pluginID).toolbar-settings"

    /// 工具栏补充项：卸载时必须显式移除，避免残留按钮。
    nonisolated static let macOSSupplementaryToolbarItemIDs = [
        toolbarRestartItemID,
        toolbarUndoItemID,
        toolbarSettingsItemID,
    ]

    public let id: String
    public let order = 895
    public let metadata: PluginMetadata

    /// 插件级唯一的对局状态机，主视图直接引用它。
    private let sharedViewModel = KlotskiViewModel()

    /// 合集 App 的 ActivityBar 入口；nil 表示独立 App 模式。
    private let activityEntry: GameActivityEntry?

    public var name: String { "华容道" }

    /// - Parameters:
    ///   - policy: 启用策略由宿主决定。
    ///   - activityEntry: 非 nil 时以 ActivityBar 入口形式贡献游戏（合集 App），
    ///     nil 时保持独立 App 的直接内容注入。
    public init(policy: PluginEnablePolicy = .disabledByDefault, activityEntry: GameActivityEntry? = nil) {
        self.activityEntry = activityEntry
        id = Self.pluginID
        metadata = PluginMetadata(
            id: Self.pluginID,
            name: "华容道",
            description: "经典 4×5 滑块：三套布局，拖动棋子挪开去路，帮曹操逃出底部出口。",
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
                AnyView(KlotskiMainView(viewModel: sharedViewModel))
            }
        } else {
            #if os(macOS)
            // 独立 App 模式没有 ActivityBar 生命周期钩子，开机即挂工具栏入口。
            kernel.resolveProvider((any ToolbarProviding).self)?
                .addToolbarItems(Self.macOSToolbarItemsFactory(viewModel: sharedViewModel)?() ?? [])
            #endif
            kernel.resolveProvider((any ContentViewProviding).self)?
                .setContentView(AnyView(KlotskiMainView(viewModel: sharedViewModel)))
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
        viewModel: KlotskiViewModel
    ) -> (@MainActor () -> [ProviderToolbar.ToolbarItem])? {
        #if os(macOS)
        return {
            [
                ToolbarItem(
                    id: toolbarRestartItemID,
                    title: "重开",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 240
                ) {
                    KlotskiToolbarCommandButton(viewModel: viewModel, command: .restart)
                },
                ToolbarItem(
                    id: toolbarUndoItemID,
                    title: "悔棋",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 250
                ) {
                    KlotskiToolbarCommandButton(viewModel: viewModel, command: .undo)
                },
                ToolbarItem(
                    id: toolbarSettingsItemID,
                    title: "设置",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 280
                ) {
                    KlotskiToolbarSettingsButton(viewModel: viewModel)
                },
            ]
        }
        #else
        return nil
        #endif
    }
}