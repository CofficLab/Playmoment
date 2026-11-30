import Combine
import SwiftData
import SwiftUI

/// 应用级服务提供者，管理应用状态和全局服务
@MainActor
public final class AppProvider: ObservableObject {
}

// MARK: - Preview

#Preview("App") {
    ContentLayout()
        .hideTabPicker()
        .inRootView()
        .withDebugBar()
}
