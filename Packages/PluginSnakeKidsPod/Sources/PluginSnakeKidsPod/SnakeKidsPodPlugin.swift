import Foundation
import GameActivityKit
import KernelCore
import ProviderContentView
import ProviderToolbar
import SwiftUI

/// 贪吃蛇插件 —— 棋盘对局能力。
///
/// 参照 XiangqiPod / SudokuPod 的模式：插件在 `onBoot` 阶段把主视图注入
/// `ContentViewProviding` 的内容区，开始/暂停、重来与设置在 macOS 挂到窗口
/// 工具栏右侧；宿主（SnakeKidsPod 专用 App）以 `.required` 策略装配本插件，
/// Lumi 主 App 可将其作为可选功能。
@MainActor
public final class SnakeKidsPodPlugin: SuperPlugin {
    public nonisolated static let pluginID = "com.coffic.appfactory.plugin.snakekidspod"

    /// macOS 工具栏对局命令与设置入口的稳定 id，供激活时注册、停用时移除。
    nonisolated static let toolbarStartPauseItemID = "\(pluginID).toolbar-start-pause"
    nonisolated static let toolbarNewGameItemID = "\(pluginID).toolbar-new-game"
    nonisolated static let toolbarSettingsItemID = "\(pluginID).toolbar-settings"

    /// 工具栏补充项：卸载时必须显式移除，避免残留按钮。
    nonisolated static let macOSSupplementaryToolbarItemIDs = [
        toolbarStartPauseItemID,
        toolbarNewGameItemID,
        toolbarSettingsItemID,
    ]

    public let id: String
    public let order = 880
    public let metadata: PluginMetadata

    /// 插件级唯一的对局状态机，主视图直接引用它。
    private let sharedViewModel = SnakeKidsViewModel()

    /// 合集 App 的 ActivityBar 入口；nil 表示独立 App 模式。
    private let activityEntry: GameActivityEntry?

    public var name: String { "贪吃蛇" }

    /// - Parameters:
    ///   - policy: 启用策略由宿主决定。
    ///   - activityEntry: 非 nil 时以 ActivityBar 入口形式贡献游戏（合集 App），
    ///     nil 时保持独立 App 的直接内容注入。
    public init(policy: PluginEnablePolicy = .disabledByDefault, activityEntry: GameActivityEntry? = nil) {
        self.activityEntry = activityEntry
        id = Self.pluginID
        metadata = PluginMetadata(
            id: Self.pluginID,
            name: "贪吃蛇",
            description: "彩虹小蛇边吃边长，局内收集星光碎片、挑战最高分。",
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
                AnyView(SnakeKidsPodMainView(viewModel: sharedViewModel))
            }
        } else {
            #if os(macOS)
            // 独立 App 模式没有 ActivityBar 生命周期钩子，开机即挂工具栏入口。
            kernel.resolveProvider((any ToolbarProviding).self)?
                .addToolbarItems(Self.macOSToolbarItemsFactory(viewModel: sharedViewModel)?() ?? [])
            #endif
            kernel.resolveProvider((any ContentViewProviding).self)?
                .setContentView(AnyView(SnakeKidsPodMainView(viewModel: sharedViewModel)))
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
        viewModel: SnakeKidsViewModel
    ) -> (@MainActor () -> [ProviderToolbar.ToolbarItem])? {
        #if os(macOS)
        return {
            [
                ToolbarItem(
                    id: toolbarStartPauseItemID,
                    title: "开始",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 240
                ) {
                    SnakeKidsToolbarCommandButton(viewModel: viewModel, command: .startPause)
                },
                ToolbarItem(
                    id: toolbarNewGameItemID,
                    title: "重来",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 250
                ) {
                    SnakeKidsToolbarCommandButton(viewModel: viewModel, command: .newGame)
                },
                ToolbarItem(
                    id: toolbarSettingsItemID,
                    title: "设置",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 280
                ) {
                    SnakeKidsToolbarSettingsButton(viewModel: viewModel)
                },
            ]
        }
        #else
        return nil
        #endif
    }
}