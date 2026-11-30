import SwiftUI

/// 贪吃蛇主视图：棋盘背景 + 棋盘与侧栏。
///
/// 保留 SnakeKidsPod 原生的棋盘主题（RootView 背景 + 语义色），
/// 作为单视图注入 `ContentViewProviding`，不引入 Lumi 侧栏/工具栏壳。
struct SnakeKidsPodMainView: View {
    @ObservedObject var viewModel: SnakeKidsViewModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        RootView {
            SnakeKidsView(viewModel: viewModel)
        }
        .onChange(of: scenePhase) { _, newPhase in
            guard newPhase != .active else { return }
            viewModel.pauseForInterruption()
        }
    }
}
