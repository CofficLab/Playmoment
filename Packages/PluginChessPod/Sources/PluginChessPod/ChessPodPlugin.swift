import Foundation
import GameActivityKit
import KernelCore
import ProviderContentView
import ProviderToolbar
import SwiftUI

/// 国际象棋插件 —— 棋盘对局能力。
///
/// 参照 XiangqiPodPlugin / SudokuPodPlugin 的模式：插件在 `onBoot` 阶段把
/// 业务 ViewModel 注册进 KernelCore Provider 注册表，并把主视图注入
/// `ContentViewProviding` 的内容区；新局/悔棋与设置入口在 macOS 挂到窗口工具栏右侧。
@MainActor
public final class ChessPodPlugin: SuperPlugin {
    public nonisolated static let pluginID = "com.coffic.appfactory.plugin.chess"

    /// macOS 工具栏项的稳定 id，供激活时注册、停用时移除。
    nonisolated static let toolbarNewGameItemID = "\(pluginID).toolbar-new-game"
    nonisolated static let toolbarUndoItemID = "\(pluginID).toolbar-undo"
    nonisolated static let toolbarSettingsItemID = "\(pluginID).toolbar-settings"

    nonisolated static let macOSSupplementaryToolbarItemIDs = [
        toolbarNewGameItemID,
        toolbarUndoItemID,
        toolbarSettingsItemID,
    ]

    public let id: String
    public let order = 880
    public let metadata: PluginMetadata

    /// 插件级唯一的对局状态机，主视图直接引用它。
    private let sharedViewModel = ChessViewModel()

    /// 合集 App 的 ActivityBar 入口；nil 表示独立 App 模式。
    private let activityEntry: GameActivityEntry?

    public var name: String { "国际象棋" }

    /// - Parameters:
    ///   - policy: 启用策略由宿主决定。
    ///   - activityEntry: 非 nil 时以 ActivityBar 入口形式贡献游戏（合集 App），
    ///     nil 时保持独立 App 的直接内容注入。
    public init(policy: PluginEnablePolicy = .disabledByDefault, activityEntry: GameActivityEntry? = nil) {
        self.activityEntry = activityEntry
        id = Self.pluginID
        metadata = PluginMetadata(
            id: Self.pluginID,
            name: "国际象棋",
            description: "国际象棋：与 AI 或好友对弈，从开局练到残局。",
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
                AnyView(ChessMainView(viewModel: sharedViewModel))
            }
        } else {
            #if os(macOS)
            // 独立 App 模式没有 ActivityBar 生命周期钩子，开机即挂工具栏入口。
            kernel.resolveProvider((any ToolbarProviding).self)?
                .addToolbarItems(Self.macOSToolbarItemsFactory(viewModel: sharedViewModel)?() ?? [])
            #endif
            kernel.resolveProvider((any ContentViewProviding).self)?
                .setContentView(AnyView(ChessMainView(viewModel: sharedViewModel)))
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
        viewModel: ChessViewModel
    ) -> (@MainActor () -> [ProviderToolbar.ToolbarItem])? {
        #if os(macOS)
        return {
            [
                ToolbarItem(
                    id: toolbarNewGameItemID,
                    title: "新局",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 240
                ) {
                    ChessToolbarCommandButton(viewModel: viewModel, command: .newGame)
                },
                ToolbarItem(
                    id: toolbarUndoItemID,
                    title: "悔棋",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 250
                ) {
                    ChessToolbarCommandButton(viewModel: viewModel, command: .undo)
                },
                ToolbarItem(
                    id: toolbarSettingsItemID,
                    title: "设置",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 280
                ) {
                    ChessToolbarSettingsButton(viewModel: viewModel)
                },
            ]
        }
        #else
        return nil
        #endif
    }
}