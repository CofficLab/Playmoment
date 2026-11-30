import Foundation
import SwiftUI

/// 视图层便捷引用（不再是内核/注册表）。
///
/// 单一内核架构（Task 7）：`AppProvider` / `PluginProvider` 已由插件 `onBoot`
/// 逐个注册进 `KernelCoreContainer`，本管理器仅聚合同一批实例供 `RootView`
/// 做环境注入，避免重复创建。外观主题统一由宿主的 ThemePack 提供。
@MainActor
public final class ProviderManager: ObservableObject {
    /// 应用状态提供者
    public let app: AppProvider

    /// 插件提供者
    public let plugin: PluginProvider

    /// 初始化 ProviderManager
    public init() {
        self.app = AppProvider()
        self.plugin = PluginProvider()
    }
}
