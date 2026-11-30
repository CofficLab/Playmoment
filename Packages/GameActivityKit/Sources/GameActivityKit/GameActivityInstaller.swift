import KernelCore
import ProviderActivityBar
import ProviderRootView
import ProviderToolbar
import SwiftUI

/// 游戏入口的统一装配器。
///
/// 插件通过 `surfaces` 显式声明这次贡献出现在哪些界面：macOS 入口栏、
/// iOS 游戏库，或两者皆有。宿主按平台注册对应能力，插件无需判断平台；
/// 解析不到某个能力时该平台自动跳过，因此只实现一端也不会影响另一端。
///
/// 入口激活时把游戏视图注入内容区。注入必须走 nil → set + `.id`
/// 两步：`WorkbenchRootViewProviding` 会跳过「有值 → 有值」的重复注入，
/// 且不同游戏的内容视图类型可能相同，缺少身份标记时 SwiftUI 会复用上一个
/// 游戏的 `@State` / `@StateObject`，表现为切换入口后内容没有变化。
@MainActor
public enum GameActivityInstaller {

    /// 注册游戏入口（幂等：同 id 入口保留先注册者）。
    ///
    /// - Parameter macOSToolbarItems: 仅 macOS 生效的附加工具栏项，随入口激活
    ///   添加、随入口停用/卸载移除，用于承载游戏自己的工具栏入口（如设置）。
    public static func install(
        kernel: KernelCoreContainer,
        pluginID: String,
        entry: GameActivityEntry,
        surfaces: GameSurface,
        macOSToolbarItems: (@MainActor () -> [ProviderToolbar.ToolbarItem])? = nil,
        makeView: @escaping @MainActor () -> AnyView
    ) {
        if surfaces.contains(.activityBar) {
            installActivityBar(
                kernel: kernel,
                pluginID: pluginID,
                entry: entry,
                macOSToolbarItems: macOSToolbarItems,
                makeView: makeView
            )
        }
        if surfaces.contains(.mobileLibrary) {
            installMobileLibrary(
                kernel: kernel,
                pluginID: pluginID,
                entry: entry,
                makeView: makeView
            )
        }
    }

    /// 撤回游戏入口；若被撤回的入口正处于激活态，同时清空内容区。
    ///
    /// - Parameter macOSToolbarItemIDs: 与 `install` 中提供的附加工具栏项一一对应的 id。
    public static func uninstall(
        kernel: KernelCoreContainer,
        entry: GameActivityEntry,
        macOSToolbarItemIDs: [String] = []
    ) {
        #if os(macOS)
        removeToolbarTitle(kernel: kernel, entry: entry)
        removeToolbarItems(kernel: kernel, ids: macOSToolbarItemIDs)
        #endif
        if let activityBar = kernel.resolveProvider((any ActivityBarProviding).self) {
            let wasActive = activityBar.activeItemID == entry.id
            // 先清空再撤回：撤回会触发剩余首项的回退激活并注入新内容，
            // 顺序颠倒会把回退游戏刚注入的视图一并清掉。
            if wasActive {
                kernel.resolveProvider((any RootViewProviding).self)?.setContentView(nil)
            }
            activityBar.removeItems(ids: [entry.id])
        }
        kernel.resolveProvider((any MobileGameLibraryProviding).self)?
            .removeItems(ids: [entry.id])
    }

    // MARK: - Surfaces

    private static func installActivityBar(
        kernel: KernelCoreContainer,
        pluginID: String,
        entry: GameActivityEntry,
        macOSToolbarItems: (@MainActor () -> [ProviderToolbar.ToolbarItem])?,
        makeView: @escaping @MainActor () -> AnyView
    ) {
        guard let activityBar = kernel.resolveProvider((any ActivityBarProviding).self) else {
            return
        }
        #if os(macOS)
        let supplementaryItemIDs = macOSToolbarItems?().map(\.id) ?? []
        #endif
        let item = ActivityBarItem(
            id: entry.id,
            title: entry.title,
            systemImage: entry.systemImage,
            order: entry.order,
            ownerPluginID: pluginID
        ) { [weak kernel] state in
            #if os(macOS)
            // 工具栏中间只展示当前激活游戏的名字：切换入口时先撤回旧标题，
            // 再由新入口的激活回调注入自己的标题。
            switch state {
            case .activated:
                addToolbarTitle(kernel: kernel, pluginID: pluginID, entry: entry)
                if let macOSToolbarItems, let kernel {
                    addToolbarItems(
                        kernel: kernel,
                        pluginID: pluginID,
                        items: macOSToolbarItems()
                    )
                }
            case .deactivated:
                removeToolbarTitle(kernel: kernel, entry: entry)
                removeToolbarItems(kernel: kernel, ids: supplementaryItemIDs)
            }
            #endif
            guard state == .activated, let kernel else { return }
            guard let root = kernel.resolveProvider((any RootViewProviding).self) else { return }
            root.setContentView(nil)
            root.setContentView(AnyView(GameContentShell(content: makeView(), scrollsContent: entry.scrollsContent).id(entry.id)))
        }
        activityBar.addItems([item])
    }

    // MARK: - Toolbar Title (macOS)

    #if os(macOS)
    private static func toolbarTitleItemID(for entry: GameActivityEntry) -> String {
        "\(entry.id).toolbar-title"
    }

    private static func addToolbarTitle(
        kernel: KernelCoreContainer?,
        pluginID: String,
        entry: GameActivityEntry
    ) {
        guard let kernel,
              let toolbar = kernel.resolveProvider((any ToolbarProviding).self) else { return }
        toolbar.addToolbarItems([
            ToolbarItem(
                id: toolbarTitleItemID(for: entry),
                title: entry.title,
                placement: .center,
                ownerPluginID: pluginID,
                order: 0
            ) {
                Text(entry.title)
                    .font(.system(size: 13, weight: .semibold))
                    .accessibilityIdentifier("toybox.toolbar.game-title")
            },
        ])
    }

    private static func removeToolbarTitle(
        kernel: KernelCoreContainer?,
        entry: GameActivityEntry
    ) {
        guard let kernel else { return }
        kernel.resolveProvider((any ToolbarProviding).self)?
            .removeToolbarItems(ids: [toolbarTitleItemID(for: entry)])
    }

    private static func addToolbarItems(
        kernel: KernelCoreContainer,
        pluginID: String,
        items: [ProviderToolbar.ToolbarItem]
    ) {
        guard let toolbar = kernel.resolveProvider((any ToolbarProviding).self) else { return }
        // 统一打上插件归属，插件被禁用时由 ToolbarProviding 自动隐藏。
        let owned = items.map { item -> ProviderToolbar.ToolbarItem in
            var copy = item
            copy.ownerPluginID = pluginID
            return copy
        }
        toolbar.addToolbarItems(owned)
    }

    private static func removeToolbarItems(
        kernel: KernelCoreContainer?,
        ids: [String]
    ) {
        guard !ids.isEmpty, let kernel else { return }
        kernel.resolveProvider((any ToolbarProviding).self)?.removeToolbarItems(ids: Set(ids))
    }
    #endif

    private static func installMobileLibrary(
        kernel: KernelCoreContainer,
        pluginID: String,
        entry: GameActivityEntry,
        makeView: @escaping @MainActor () -> AnyView
    ) {
        guard let library = kernel.resolveProvider((any MobileGameLibraryProviding).self) else {
            return
        }
        library.addItems([
            MobileGameItem(
                id: entry.id,
                title: entry.title,
                systemImage: entry.systemImage,
                order: entry.order,
                ownerPluginID: pluginID
            ) {
                AnyView(GameContentShell(content: makeView(), scrollsContent: entry.scrollsContent).id(entry.id))
            }
        ])
    }
}
