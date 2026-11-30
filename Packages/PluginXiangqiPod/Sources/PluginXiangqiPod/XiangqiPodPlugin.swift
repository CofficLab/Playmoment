import Foundation
import GameActivityKit
import KernelCore
import ProviderContentView
import ProviderToolbar
import SwiftUI

/// 彩豆中国象棋插件 —— 面向儿童的中国象棋对弈与启蒙。
///
/// 参照 ChessPodPlugin / GuessShapeColorPodPlugin 的模式：插件在 `onBoot`
/// 阶段把业务 ViewModel 注册进 KernelCore Provider 注册表，并把主视图注入
/// `ContentViewProviding` 的内容区。外观主题统一由宿主 ThemePack
/// （设置-外观）提供，插件内不再自建主题系统。
@MainActor
public final class XiangqiPodPlugin: SuperPlugin {
    public nonisolated static let pluginID = "com.coffic.appfactory.plugin.xiangqi"

    /// macOS 工具栏项的稳定 id，供激活时注册、停用时移除。
    nonisolated static let toolbarNewGameItemID = "\(pluginID).toolbar-new-game"
    nonisolated static let toolbarHintItemID = "\(pluginID).toolbar-hint"
    nonisolated static let toolbarReviewItemID = "\(pluginID).toolbar-review"
    nonisolated static let toolbarUndoItemID = "\(pluginID).toolbar-undo"
    nonisolated static let toolbarSettingsItemID = "\(pluginID).toolbar-settings"

    nonisolated static let macOSSupplementaryToolbarItemIDs = [
        toolbarNewGameItemID,
        toolbarHintItemID,
        toolbarReviewItemID,
        toolbarUndoItemID,
        toolbarSettingsItemID,
    ]

    public let id: String
    public let order = 880
    public let metadata: PluginMetadata

    /// 插件级唯一的对局状态机，主视图直接引用它。
    private let sharedViewModel: XiangqiViewModel
    /// 发布截图场景（命令行参数解析，无则 nil）。
    private let releaseScreenshotScenario: XiangqiReleaseScreenshotScenario?

    /// 合集 App 的 ActivityBar 入口；nil 表示独立 App 模式。
    private let activityEntry: GameActivityEntry?

    public var name: String { "彩豆中国象棋" }

    /// - Parameters:
    ///   - policy: 启用策略由宿主决定。
    ///   - activityEntry: 非 nil 时以 ActivityBar 入口形式贡献游戏（合集 App），
    ///     nil 时保持独立 App 的直接内容注入。
    public init(policy: PluginEnablePolicy = .disabledByDefault, activityEntry: GameActivityEntry? = nil) {
        self.activityEntry = activityEntry
        let scenario = XiangqiReleaseScreenshotScenario.current()
        releaseScreenshotScenario = scenario

        // 对局 ViewModel：发布截图场景使用隔离的 UserDefaults 域。
        if scenario != nil,
           let defaults = UserDefaults(suiteName: "com.coffic.xiangqipod.release-screenshots") {
            defaults.removePersistentDomain(forName: "com.coffic.xiangqipod.release-screenshots")
            sharedViewModel = XiangqiViewModel(defaults: defaults)
        } else {
            sharedViewModel = XiangqiViewModel()
        }

        id = Self.pluginID
        metadata = PluginMetadata(
            id: Self.pluginID,
            name: "彩豆中国象棋",
            description: "面向儿童的中国象棋对弈与启蒙。",
            category: .general,
            stage: .preview,
            policy: policy
        )
    }

    // MARK: - Lifecycle

    public func onBoot(kernel: KernelCoreContainer) throws {
        try kernel.registerProvider(XiangqiViewModel.self, sharedViewModel)
        if let activityEntry {
            GameActivityInstaller.install(
                kernel: kernel,
                pluginID: id,
                entry: activityEntry,
                surfaces: .all,
                macOSToolbarItems: Self.macOSToolbarItemsFactory(viewModel: sharedViewModel)
            ) { [sharedViewModel, releaseScreenshotScenario] in
                AnyView(
                    XiangqiView(
                        viewModel: sharedViewModel,
                        releaseScreenshotScenario: releaseScreenshotScenario
                    )
                )
            }
        } else {
            #if os(macOS)
            // 独立 App 模式没有 ActivityBar 生命周期钩子，开机即挂工具栏入口。
            kernel.resolveProvider((any ToolbarProviding).self)?
                .addToolbarItems(Self.macOSToolbarItemsFactory(viewModel: sharedViewModel)?() ?? [])
            #endif
            kernel.resolveProvider((any ContentViewProviding).self)?
                .setContentView(AnyView(
                    XiangqiView(
                        viewModel: sharedViewModel,
                        releaseScreenshotScenario: releaseScreenshotScenario
                    )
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

    private static func macOSToolbarItemsFactory(
        viewModel: XiangqiViewModel
    ) -> (@MainActor () -> [ProviderToolbar.ToolbarItem])? {
        #if os(macOS)
        return {
            [
                ToolbarItem(
                    id: toolbarNewGameItemID,
                    title: "新局",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 200
                ) {
                    XiangqiToolbarCommandButton(viewModel: viewModel, command: .newGame)
                },
                ToolbarItem(
                    id: toolbarHintItemID,
                    title: "提示",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 210
                ) {
                    XiangqiToolbarCommandButton(viewModel: viewModel, command: .hint)
                },
                ToolbarItem(
                    id: toolbarReviewItemID,
                    title: "复盘",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 220
                ) {
                    XiangqiToolbarCommandButton(viewModel: viewModel, command: .review)
                },
                ToolbarItem(
                    id: toolbarUndoItemID,
                    title: "悔棋",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 230
                ) {
                    XiangqiToolbarCommandButton(viewModel: viewModel, command: .undo)
                },
                ToolbarItem(
                    id: toolbarSettingsItemID,
                    title: "设置",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 280
                ) {
                    XiangqiToolbarSettingsButton(viewModel: viewModel)
                },
            ]
        }
        #else
        return nil
        #endif
    }
}
