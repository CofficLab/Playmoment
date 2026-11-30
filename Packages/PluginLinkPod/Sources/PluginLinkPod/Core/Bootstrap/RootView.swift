import LumiUI
import GameLogKit
import OSLog
import SwiftUI

/// 根视图容器，负责全局 UI 布局、插件视图包裹和环境对象注入
struct RootView<Content>: View, SuperLog, SuperThread where Content: View {
    nonisolated static var emoji: String { "🌳" }
    nonisolated static var verbose: Bool { false }

    /// 内容视图
    var content: Content

    /// 内嵌模式：合集 App 的工作台已是根壳，再套 NavigationStack 会把
    /// macOS 布局撑到内容理想高度（工具栏 / 入口栏被推出屏幕）。
    private let embedded: Bool

    /// 应用状态提供者
    @StateObject var appProvider: AppProvider

    /// 插件提供者
    @StateObject var pluginProvider: PluginProvider

    @LumiTheme private var theme

    /// 初始化 RootView
    /// - Parameters:
    ///   - providers: 可选的 Provider 管理器，如果为 nil 则创建新的实例（主要用于 Previews）
    ///   - embedded: true 时省略独立 App 的导航壳（供合集 App 内嵌）
    ///   - content: 内容视图
    init(providers: ProviderManager? = nil, embedded: Bool = false, @ViewBuilder content: () -> Content) {
        let manager = providers ?? ProviderManager()

        self.content = content()
        self.embedded = embedded
        self._appProvider = StateObject(wrappedValue: manager.app)
        self._pluginProvider = StateObject(wrappedValue: manager.plugin)
    }

    var body: some View {
        rootedContent
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(theme.background)
            .foregroundStyle(theme.textPrimary)
            .tint(theme.primary)
            .environmentObject(appProvider)
            .environmentObject(pluginProvider)
    }

    @ViewBuilder
    private var rootedContent: some View {
        if embedded {
            wrappedContent
        } else {
            NavigationStack {
                wrappedContent
                    .toolbar {
                        RootToolbar()
                    }
                    #if os(iOS)
                    .navigationBarTitleDisplayMode(.inline)
                    #endif
            }
        }
    }

    private var wrappedContent: some View {
        Group {
            if let wrapped = pluginProvider.wrapWithCurrentRoot(content: { content }) {
                wrapped
            } else {
                content
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .mystiqueBackground()
    }
}

// MARK: - View Extension

extension View {
    /// 将当前视图包装在 RootView 中
    /// 注入所有必要的环境对象，并应用根视图布局（NavigationStack、插件包装等）
    /// - Parameters:
    ///   - providers: 可选的 Provider 管理器
    ///   - embedded: true 时省略独立 App 的导航壳（供合集 App 内嵌）
    /// - Returns: 包装后的视图
    func inRootView(providers: ProviderManager? = nil, embedded: Bool = false) -> some View {
        RootView(providers: providers, embedded: embedded) {
            self
        }
    }
}

// MARK: - Preview

#Preview("App") {
    ContentLayout()
        .hideTabPicker()
        .inRootView()
        .withDebugBar()
}
