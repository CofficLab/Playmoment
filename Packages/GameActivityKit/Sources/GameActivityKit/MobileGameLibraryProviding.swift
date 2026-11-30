import Foundation
import SwiftUI

// MARK: - Events

@MainActor
public enum MobileGameLibraryEvent {
    case itemsChanged
    case activeItemChanged(String?)
    case contentChanged
}

@MainActor
public protocol MobileGameLibraryObserverHandle: AnyObject {
    func cancel()
}

// MARK: - Capability

/// iOS 专属游戏库能力。
///
/// 只在 iOS 注册；插件解析不到该 Provider 即表示本平台没有游戏库界面，
/// 与 macOS 入口栏互不牵连。宿主只负责渲染注册表，不做平台镜像。
@MainActor
public protocol MobileGameLibraryProviding: AnyObject {
    /// 当前已贡献的卡片（按 order、id 排序）。
    var items: [MobileGameItem] { get }

    /// 当前激活卡片；无卡片时为 nil。
    var activeItemID: String? { get }

    /// 当前激活卡片的游戏页内容。
    var contentView: AnyView? { get }

    @discardableResult
    func addMobileLibraryObserver(
        _ callback: @escaping (MobileGameLibraryEvent) -> Void
    ) -> any MobileGameLibraryObserverHandle

    /// 替换全部卡片（同 id 保留先注册者，由调用方负责合并时用 `addItems`）。
    func registerItems(_ items: [MobileGameItem])

    /// 追加卡片，保留已有项。
    func addItems(_ items: [MobileGameItem])

    /// 按 id 撤回卡片。
    func removeItems(ids: Set<String>)

    /// 激活指定卡片；未知 id 忽略，nil 表示清除激活与内容。
    func activateItem(id: String?)

    /// 按插件 id 隐藏卡片（插件被禁用时调用），保留以便重新启用时恢复。
    func hideItems(forPluginID pluginID: String)

    /// 恢复此前被隐藏的卡片。
    func restoreItems(forPluginID pluginID: String)
}

// MARK: - Default implementation

@MainActor
public final class DefaultMobileGameLibraryProviding: MobileGameLibraryProviding {
    public private(set) var items: [MobileGameItem] = []
    public private(set) var activeItemID: String?
    public private(set) var contentView: AnyView?

    private var hiddenItems: [String: [MobileGameItem]] = [:]
    private var observers: [UUID: (MobileGameLibraryEvent) -> Void] = [:]

    public init() {}

    @discardableResult
    public func addMobileLibraryObserver(
        _ callback: @escaping (MobileGameLibraryEvent) -> Void
    ) -> any MobileGameLibraryObserverHandle {
        let id = UUID()
        observers[id] = callback
        return ObserverHandle { [weak self] in
            self?.observers.removeValue(forKey: id)
        }
    }

    public func registerItems(_ items: [MobileGameItem]) {
        self.items = items.sorted { lhs, rhs in
            lhs.order == rhs.order ? lhs.id < rhs.id : lhs.order < rhs.order
        }

        let nextActiveID: String?
        if let activeItemID, self.items.contains(where: { $0.id == activeItemID }) {
            nextActiveID = activeItemID
        } else {
            nextActiveID = self.items.first?.id
        }
        setActiveItemID(nextActiveID)
        notify(.itemsChanged)
    }

    public func addItems(_ newItems: [MobileGameItem]) {
        var merged = items
        for item in newItems where !merged.contains(where: { $0.id == item.id }) {
            merged.append(item)
        }
        registerItems(merged)
    }

    public func removeItems(ids: Set<String>) {
        registerItems(items.filter { !ids.contains($0.id) })
    }

    public func activateItem(id: String?) {
        guard id == nil || items.contains(where: { $0.id == id }) else { return }
        setActiveItemID(id)
    }

    public func hideItems(forPluginID pluginID: String) {
        let hidden = items.filter { $0.ownerPluginID == pluginID }
        guard !hidden.isEmpty else { return }
        hiddenItems[pluginID, default: []].append(contentsOf: hidden)
        registerItems(items.filter { $0.ownerPluginID != pluginID })
    }

    public func restoreItems(forPluginID pluginID: String) {
        guard let cached = hiddenItems.removeValue(forKey: pluginID), !cached.isEmpty else { return }
        addItems(cached)
    }

    private func setActiveItemID(_ id: String?) {
        guard activeItemID != id else { return }
        activeItemID = id
        if let id, let item = items.first(where: { $0.id == id }) {
            // 切换游戏先清空再注入：不同游戏的内容视图类型可能相同，
            // 缺少这一步 SwiftUI 会复用上一局游戏的 @State / @StateObject。
            contentView = nil
            contentView = item.makeContent()
        } else {
            contentView = nil
        }
        notify(.activeItemChanged(id))
        notify(.contentChanged)
    }

    private func notify(_ event: MobileGameLibraryEvent) {
        observers.values.forEach { $0(event) }
    }

    private final class ObserverHandle: MobileGameLibraryObserverHandle {
        private var cancellation: (() -> Void)?

        init(cancellation: @escaping () -> Void) {
            self.cancellation = cancellation
        }

        func cancel() {
            cancellation?()
            cancellation = nil
        }
    }
}