import Foundation
import GameActivityKit
import KernelCore
import ProviderContentView
import ProviderToolbar
import SwiftUI

/// 找不同插件 —— 对照两幅画面找出隐藏差异。
///
/// 参照 XiangqiPod / SudokuPod 的模式：插件在 `onBoot` 阶段把主视图注入
/// `ContentViewProviding` 的内容区；设置入口在 macOS 挂到窗口工具栏右侧，
/// 外观统一由宿主提供。宿主（SpotDifferencePod 专用 App）以 `.required`
/// 策略装配本插件，Lumi 主 App 可将其作为可选功能。
@MainActor
public final class SpotDifferencePodPlugin: SuperPlugin {
    public nonisolated static let pluginID = "com.coffic.appfactory.plugin.spotdifferencepod"

    /// macOS 工具栏设置入口的稳定 id，供激活时注册、停用时移除。
    nonisolated static let toolbarSettingsItemID = "\(pluginID).toolbar-settings"
    nonisolated static let toolbarHintItemID = "\(pluginID).toolbar-hint"
    nonisolated static let toolbarPauseItemID = "\(pluginID).toolbar-pause"
    nonisolated static let toolbarNewLevelItemID = "\(pluginID).toolbar-new-level"

    /// 合集 App 下需要随入口一并卸载的工具栏项。
    nonisolated static let macOSSupplementaryToolbarItemIDs = [
        toolbarHintItemID,
        toolbarPauseItemID,
        toolbarNewLevelItemID,
    ]

    public let id: String
    public let order = 880
    public let metadata: PluginMetadata

    /// 插件级唯一的对局状态机，主视图直接引用它。
    private let sharedViewModel = SpotDifferenceViewModel()

    /// 合集 App 的 ActivityBar 入口；nil 表示独立 App 模式。
    private let activityEntry: GameActivityEntry?

    public var name: String { "找不同" }

    /// - Parameters:
    ///   - policy: 启用策略由宿主决定。
    ///   - activityEntry: 非 nil 时以 ActivityBar 入口形式贡献游戏（合集 App），
    ///     nil 时保持独立 App 的直接内容注入。
    public init(policy: PluginEnablePolicy = .disabledByDefault, activityEntry: GameActivityEntry? = nil) {
        self.activityEntry = activityEntry
        id = Self.pluginID
        metadata = PluginMetadata(
            id: Self.pluginID,
            name: "找不同",
            description: "对照两幅画面找出藏起来的不同处，练观察也练耐心。",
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
                AnyView(SpotDifferencePodMainView(viewModel: sharedViewModel))
            }
        } else {
            #if os(macOS)
            // 独立 App 模式没有 ActivityBar 生命周期钩子，开机即挂工具栏入口。
            kernel.resolveProvider((any ToolbarProviding).self)?
                .addToolbarItems(Self.macOSToolbarItemsFactory(viewModel: sharedViewModel)?() ?? [])
            #endif
            kernel.resolveProvider((any ContentViewProviding).self)?
                .setContentView(AnyView(SpotDifferencePodMainView(viewModel: sharedViewModel)))
        }
    }

    public func onShutdown(kernel: KernelCoreContainer) throws {
        if let activityEntry {
            GameActivityInstaller.uninstall(
                kernel: kernel,
                entry: activityEntry,
                macOSToolbarItemIDs: Self.macOSSupplementaryToolbarItemIDs + [Self.toolbarSettingsItemID]
            )
        } else {
            #if os(macOS)
            kernel.resolveProvider((any ToolbarProviding).self)?
                .removeToolbarItems(ids: Set(Self.macOSSupplementaryToolbarItemIDs + [Self.toolbarSettingsItemID]))
            #endif
            kernel.resolveProvider((any ContentViewProviding).self)?.setContentView(nil)
        }
    }

    // MARK: - macOS Toolbar

    private static func macOSToolbarItemsFactory(
        viewModel: SpotDifferenceViewModel
    ) -> (@MainActor () -> [ProviderToolbar.ToolbarItem])? {
        #if os(macOS)
        return {
            [
                ToolbarItem(
                    id: toolbarHintItemID,
                    title: "提示一下",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 240
                ) {
                    SpotDifferenceToolbarCommandButton(viewModel: viewModel, command: .hint)
                },
                ToolbarItem(
                    id: toolbarPauseItemID,
                    title: "暂停",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 250
                ) {
                    SpotDifferenceToolbarCommandButton(viewModel: viewModel, command: .pause)
                },
                ToolbarItem(
                    id: toolbarNewLevelItemID,
                    title: "新关卡",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 260
                ) {
                    SpotDifferenceToolbarCommandButton(viewModel: viewModel, command: .newLevel)
                },
                ToolbarItem(
                    id: toolbarSettingsItemID,
                    title: "设置",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 280
                ) {
                    SpotDifferenceToolbarSettingsButton(viewModel: viewModel)
                },
            ]
        }
        #else
        return nil
        #endif
    }
}
