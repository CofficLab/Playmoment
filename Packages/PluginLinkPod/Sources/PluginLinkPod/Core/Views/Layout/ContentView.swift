import OSLog
import SwiftUI

/// 主内容视图，管理应用的整体布局
struct ContentView: View {
    /// emoji 标识符
    nonisolated static let emoji = "📱"
    /// 是否启用详细日志输出
    nonisolated static let verbose = false

    @EnvironmentObject var app: AppProvider
    @EnvironmentObject var pluginProvider: PluginProvider

    var body: some View {
        AppTabView()
    }
}

// MARK: - Preview

#Preview("App") {
    ContentLayout()
        .inRootView()
}
