import KernelCore
import ProviderPluginManaging

/// 让 iOS 游戏库跟随插件启停，职责与 `PluginActivityBar` 对入口栏一致。
///
/// 禁用插件只会触发 `onDisable`，不会执行 `onShutdown`，安装器无法自行撤回
/// 卡片，因此这里按 `ownerPluginID` 隐藏卡片，重新启用时再恢复。
@MainActor
public final class MobileGameLibraryPlugin: SuperPlugin {
    public nonisolated static let pluginID = "com.coffic.toybox.plugin.mobile-game-library"

    public let id = MobileGameLibraryPlugin.pluginID
    public let order = 20
    public let metadata = PluginMetadata(
        id: pluginID,
        name: "Mobile Game Library",
        description: "",
        category: .core,
        stage: .stable,
        policy: .alwaysOn
    )

    private var observationHandle: (any PluginManagingObserverHandle)?
    private var lastKnownEnabledPluginIDs: Set<String> = []

    public init() {}

    public func onReady(kernel: KernelCoreContainer) throws {
        guard let library = kernel.resolveProvider((any MobileGameLibraryProviding).self),
              let manager = kernel.resolveProvider((any PluginManaging).self) else {
            return
        }

        lastKnownEnabledPluginIDs = Self.enabledPluginIDs(manager)
        observationHandle = manager.addPluginObserver { [weak self, weak library, weak manager] _ in
            guard let self, let library, let manager else { return }
            let current = Self.enabledPluginIDs(manager)
            for pluginID in self.lastKnownEnabledPluginIDs.subtracting(current) {
                library.hideItems(forPluginID: pluginID)
            }
            for pluginID in current.subtracting(self.lastKnownEnabledPluginIDs) {
                library.restoreItems(forPluginID: pluginID)
            }
            self.lastKnownEnabledPluginIDs = current
        }
    }

    public func onShutdown(kernel: KernelCoreContainer) throws {
        observationHandle?.cancel()
        observationHandle = nil
    }

    private static func enabledPluginIDs(_ manager: any PluginManaging) -> Set<String> {
        Set(
            manager.allPlugins
                .filter { manager.isEnabled(id: $0.id) }
                .map(\.id)
        )
    }
}