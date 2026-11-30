import Foundation
import GameActivityKit
import KernelCore
import ProviderContentView
import ProviderToolbar
import SwiftUI

/// 数独插件 —— 单人数独，三档难度，题目随机生成且保证唯一解。
///
/// 与 XiangqiPod 一致：`onBoot` 把主视图注入内容区，新局/悔棋与设置入口
/// 在 macOS 挂到窗口工具栏右侧，外观统一由宿主 ThemePack 提供。
@MainActor
public final class SudokuPodPlugin: SuperPlugin {
    public nonisolated static let pluginID = "com.coffic.appfactory.plugin.sudoku"

    /// macOS 工具栏对局命令与设置入口的稳定 id，供激活时注册、停用时移除。
    nonisolated static let toolbarNewGameItemID = "\(pluginID).toolbar-new-game"
    nonisolated static let toolbarUndoItemID = "\(pluginID).toolbar-undo"
    nonisolated static let toolbarSettingsItemID = "\(pluginID).toolbar-settings"

    /// 工具栏补充项：卸载时必须显式移除，避免残留按钮。
    nonisolated static let macOSSupplementaryToolbarItemIDs = [
        toolbarNewGameItemID,
        toolbarUndoItemID,
        toolbarSettingsItemID,
    ]

    public let id: String
    public let order = 890
    public let metadata: PluginMetadata

    /// 插件级唯一的对局状态机，主视图直接引用它。
    private let sharedViewModel = SudokuViewModel()

    /// 合集 App 的 ActivityBar 入口；nil 表示独立 App 模式。
    private let activityEntry: GameActivityEntry?

    public var name: String { "数独" }

    /// - Parameters:
    ///   - policy: 启用策略由宿主决定。
    ///   - activityEntry: 非 nil 时以 ActivityBar 入口形式贡献游戏（合集 App），
    ///     nil 时保持独立 App 的直接内容注入。
    public init(policy: PluginEnablePolicy = .disabledByDefault, activityEntry: GameActivityEntry? = nil) {
        self.activityEntry = activityEntry
        id = Self.pluginID
        metadata = PluginMetadata(
            id: Self.pluginID,
            name: "数独",
            description: "经典九宫格：三档难度、唯一解题目，冲突提示与悔棋。",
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
                AnyView(SudokuMainView(viewModel: sharedViewModel))
            }
        } else {
            #if os(macOS)
            kernel.resolveProvider((any ToolbarProviding).self)?
                .addToolbarItems(Self.macOSToolbarItemsFactory(viewModel: sharedViewModel)?() ?? [])
            #endif
            kernel.resolveProvider((any ContentViewProviding).self)?
                .setContentView(AnyView(SudokuMainView(viewModel: sharedViewModel)))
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
        viewModel: SudokuViewModel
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
                    SudokuToolbarCommandButton(viewModel: viewModel, command: .newGame)
                },
                ToolbarItem(
                    id: toolbarUndoItemID,
                    title: "悔棋",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 250
                ) {
                    SudokuToolbarCommandButton(viewModel: viewModel, command: .undo)
                },
                ToolbarItem(
                    id: toolbarSettingsItemID,
                    title: "设置",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 280
                ) {
                    SudokuToolbarSettingsButton(viewModel: viewModel)
                },
            ]
        }
        #else
        return nil
        #endif
    }
}