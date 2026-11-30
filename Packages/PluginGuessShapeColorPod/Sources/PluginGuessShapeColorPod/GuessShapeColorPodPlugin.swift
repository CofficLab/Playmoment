import Foundation
import GameActivityKit
import KernelCore
import ProviderContentView
import ProviderToolbar
import SwiftUI

/// 猜图形颜色插件 —— 亲子颜色 / 形状猜猜看。
///
/// 参照 ChessPodPlugin / XiangqiPodPlugin 的模式：插件在 `onBoot` 阶段把业务
/// ViewModel 注册进 KernelCore Provider 注册表（供宿主 commands 与视图访问），
/// 并把主视图注入 `ContentViewProviding` 的内容区；设置入口在 macOS 挂到窗口
/// 工具栏右侧。外观主题统一由宿主 ThemePack（设置-外观）提供，插件内不再自建
/// 主题系统。
@MainActor
public final class GuessShapeColorPodPlugin: SuperPlugin {
    public nonisolated static let pluginID = "com.coffic.appfactory.plugin.guessshapecolor"

    /// macOS 工具栏设置入口的稳定 id，供激活时注册、停用时移除。
    nonisolated static let toolbarSettingsItemID = "\(pluginID).toolbar-settings"

    public let id: String
    public let order = 880
    public let metadata: PluginMetadata

    /// 插件级唯一的对局状态机，主视图直接引用它。
    private let sharedViewModel: GuessShapeColorViewModel

    /// 合集 App 的 ActivityBar 入口；nil 表示独立 App 模式。
    private let activityEntry: GameActivityEntry?

    public var name: String { "猜图形颜色" }

    /// - Parameters:
    ///   - policy: 启用策略由宿主决定。
    ///   - activityEntry: 非 nil 时以 ActivityBar 入口形式贡献游戏（合集 App），
    ///     nil 时保持独立 App 的直接内容注入。
    public init(policy: PluginEnablePolicy = .disabledByDefault, activityEntry: GameActivityEntry? = nil) {
        self.activityEntry = activityEntry
        self.sharedViewModel = GuessShapeColorViewModel()
        id = Self.pluginID
        metadata = PluginMetadata(
            id: Self.pluginID,
            name: "猜图形颜色",
            description: "亲子颜色与形状猜猜看游戏。",
            category: .general,
            stage: .preview,
            policy: policy
        )
    }

    // MARK: - Lifecycle

    public func onBoot(kernel: KernelCoreContainer) throws {
        try kernel.registerProvider(GuessShapeColorViewModel.self, sharedViewModel)
        if let activityEntry {
            // 猜猜看 iOS 自管滚动：底部主操作栏用 safeAreaInset(edge: .bottom)
            // 钉在屏幕底部，内容区自带纵向 ScrollView，因此退出共享壳
            // （GameContentShell）的全页滚动；macOS 共享壳行为不变。
            var entry = activityEntry
            entry.scrollsContent = false
            GameActivityInstaller.install(
                kernel: kernel,
                pluginID: id,
                entry: entry,
                surfaces: .all,
                macOSToolbarItems: Self.macOSToolbarItemsFactory(viewModel: sharedViewModel)
            ) { [sharedViewModel] in
                AnyView(
                    GuessShapeColorView(viewModel: sharedViewModel)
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
                    GuessShapeColorView(viewModel: sharedViewModel)
                ))
        }
    }

    public func onShutdown(kernel: KernelCoreContainer) throws {
        if let activityEntry {
            GameActivityInstaller.uninstall(
                kernel: kernel,
                entry: activityEntry,
                macOSToolbarItemIDs: [Self.toolbarSettingsItemID]
            )
        } else {
            #if os(macOS)
            kernel.resolveProvider((any ToolbarProviding).self)?
                .removeToolbarItems(ids: [Self.toolbarSettingsItemID])
            #endif
            kernel.resolveProvider((any ContentViewProviding).self)?.setContentView(nil)
        }
    }

    // MARK: - macOS Toolbar

    private static func macOSToolbarItemsFactory(
        viewModel: GuessShapeColorViewModel
    ) -> (@MainActor () -> [ProviderToolbar.ToolbarItem])? {
        #if os(macOS)
        return {
            [
                ToolbarItem(
                    id: toolbarSettingsItemID,
                    title: "设置",
                    placement: .trailing,
                    ownerPluginID: pluginID,
                    order: 280
                ) {
                    GuessShapeColorToolbarSettingsButton(viewModel: viewModel)
                },
            ]
        }
        #else
        return nil
        #endif
    }
}
