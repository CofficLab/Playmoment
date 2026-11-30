import LumiUI
import GameLogKit
import OSLog
import SwiftUI

/// 应用主标签页视图，整合所有插件提供的功能模块
struct AppTabView: View, SuperLog, SuperThread {
    nonisolated static let emoji = "📑"
    nonisolated static let verbose = false

    /// 插件提供者
    @EnvironmentObject var p: PluginProvider

    /// 当前选中的标签页标识
    @State private var tab: String = ""

    @LumiTheme private var theme

    var body: some View {
        let tabItems = p.plugins.compactMap { plugin -> (id: String, iconName: String, view: AnyView, label: String)? in
            guard let tabInfo = plugin.addTabView(reason: self.className, currentSceneName: p.currentSceneName, demoMode: false) else {
                return nil
            }
            return (plugin.id, plugin.iconName, tabInfo.view, tabInfo.label)
        }

        Group {
            if tabItems.count <= 1 {
                // 仅有一个插件时，直接展示第一个插件的视图
                if let tabInfo = tabItems.first {
                    tabInfo.view
                } else {
                    // 如果没有插件或无法加载，显示空状态（可选）
                    ContentUnavailableView("无可用内容", systemImage: "puzzlepiece")
                }
            } else {
                // 多个插件时，使用 TabView 进行切换
                TabView(selection: $tab) {
                    ForEach(tabItems, id: \.id) { item in
                        item.view
                            .tag(item.id)
                            .tabItem {
                                Label(item.label, systemImage: item.iconName)
                            }
                    }
                }
            }
        }
        .frame(maxHeight: .infinity)
        #if os(macOS)
            .padding(.top, 2)
            .tabViewStyle(.automatic)
        #endif
        .background(theme.background.opacity(0.72))
        .onAppear {
            if tab.isEmpty {
                tab = tabItems.first?.id ?? ""
            }
        }
        .onChange(of: p.plugins.count) { _, _ in
            if !tabItems.contains(where: { $0.id == tab }) {
                tab = tabItems.first?.id ?? ""
            }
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