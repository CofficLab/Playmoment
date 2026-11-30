import SwiftUI

/// 找不同主视图：棋盘背景 + 棋盘与侧栏。
///
/// 保留 SpotDifferencePod 原生的棋盘主题（RootView 背景 + 语义色），
/// 作为单视图注入 `ContentViewProviding`，不引入 Lumi 侧栏/工具栏壳。
struct SpotDifferencePodMainView: View {
    @ObservedObject var viewModel: SpotDifferenceViewModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        RootView {
            SpotDifferenceView(viewModel: viewModel)
        }
        .onChange(of: scenePhase) { _, newPhase in
            // 共享生命周期模式（同 SnakeKidsPodMainView）：离开前台即暂停，
            // 回到前台保持暂停，由玩家通过侧栏“继续”按钮恢复。
            guard newPhase != .active else { return }
            viewModel.pauseForInterruption()
        }
    }
}
