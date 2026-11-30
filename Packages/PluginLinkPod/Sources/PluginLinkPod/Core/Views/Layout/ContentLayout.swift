import SwiftUI

/// 应用程序的主内容布局组件
/// 负责承载主视图容器 ContentView，并根据需要提供修饰符
struct ContentLayout: View {
    /// 应用状态提供者环境对象
    @EnvironmentObject var app: AppProvider

    /// 插件提供者环境对象
    @EnvironmentObject var pluginProvider: PluginProvider

    /// 视图主体
    var body: some View {
        ContentView()
            .frame(maxHeight: .infinity)
    }
}

// MARK: - Modifier

extension ContentLayout {
    /// 隐藏工具栏 (由于目前使用 TabView 布局，此修饰符暂时作为占位符保留或在需要时实现)
    /// - Returns: 当前布局实例
    func hideToolbar() -> ContentLayout {
        return self
    }

    /// 显示工具栏
    /// - Returns: 当前布局实例
    func showToolbar() -> ContentLayout {
        return self
    }

    /// 隐藏标签选择器
    /// - Returns: 当前布局实例
    func hideTabPicker() -> ContentLayout {
        return self
    }

    /// 显示标签选择器
    /// - Returns: 当前布局实例
    func showTabPicker() -> ContentLayout {
        return self
    }
}

// MARK: - Preview

#Preview("App") {
    ContentLayout()
        .hideTabPicker()
        .inRootView()
        .withDebugBar()
}
