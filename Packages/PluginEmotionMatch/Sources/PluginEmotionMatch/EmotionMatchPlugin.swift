import Foundation
import GameActivityKit
import KernelCore
import ProviderContentView
import ProviderToolbar
import SwiftUI

/// 情绪配对插件 —— 把心情和场景连起来。
///
/// 参照 XiangqiPodPlugin / SudokuPodPlugin 的模式：插件在 `onBoot` 阶段把主
/// 视图注入 `ContentViewProviding` 的内容区；新一轮与设置入口在 macOS 挂到
/// 窗口工具栏右侧，iOS 留在头部，外观统一由宿主 ThemePack 提供。
@MainActor
public final class EmotionMatchPlugin: SuperPlugin {
    public nonisolated static let pluginID = "com.coffic.appfactory.plugin.emotionmatch"

    /// macOS 工具栏对局命令与设置入口的稳定 id，供激活时注册、停用时移除。
    nonisolated static let toolbarNewRoundItemID = "\(pluginID).toolbar-new-round"
    nonisolated static let toolbarSettingsItemID = "\(pluginID).toolbar-settings"

    /// 工具栏补充项：卸载时必须显式移除，避免残留按钮。
    nonisolated static let macOSSupplementaryToolbarItemIDs = [
        toolbarNewRoundItemID,
        toolbarSettingsItemID,
    ]

    public let id: String
    public let order = 880
    public let metadata: PluginMetadata

    /// 插件级唯一的对局状态机，主视图直接引用它。
    private let sharedViewModel = EmotionMatchViewModel()

    /// 合集 App 的 ActivityBar 入口；nil 表示独立 App 模式。
    private let activityEntry: GameActivityEntry?

    public var name: String { "情绪配对" }

    /// - Parameters:
    ///   - policy: 启用策略由宿主决定。
    ///   - activityEntry: 非 nil 时以 ActivityBar 入口形式贡献游戏（合集 App），
    ///     nil 时保持独立 App 的直接内容注入。
    public init(policy: PluginEnablePolicy = .disabledByDefault, activityEntry: GameActivityEntry? = nil) {
        self.activityEntry = activityEntry
        id = Self.pluginID
        metadata = PluginMetadata(
            id: Self.pluginID,
            name: "情绪配对",
            description: "把心情和场景连起来：先说表情名字，再说说场景为什么是这种心情。",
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
                AnyView(EmotionMatchMainView(viewModel: sharedViewModel))
            }
        } else {
            #if os(macOS)
            // 独立 App 模式没有 ActivityBar 生命周期钩子，开机即挂工具栏入口。
            kernel.resolveProvider((any ToolbarProviding).self)?
                .addToolbarItems(Self.macOSToolbarItemsFactory(viewModel: sharedViewModel)?() ?? [])
            #endif
            kernel.resolveProvider((any ContentViewProviding).self)?
                .setContentView(AnyView(EmotionMatchMainView(viewModel: sharedViewModel)))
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
        viewModel: EmotionMatchViewModel
    ) -> (@MainActor () -> [ProviderToolbar.ToolbarItem])? {
        #if os(macOS)
        return {
            [
                ToolbarItem(
                    id: toolbarNewRoundItemID,
                    title: "新一轮",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 240
                ) {
                    EmotionMatchToolbarCommandButton(viewModel: viewModel)
                },
                ToolbarItem(
                    id: toolbarSettingsItemID,
                    title: "设置",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 280
                ) {
                    EmotionMatchToolbarSettingsButton(viewModel: viewModel)
                },
            ]
        }
        #else
        return nil
        #endif
    }
}
