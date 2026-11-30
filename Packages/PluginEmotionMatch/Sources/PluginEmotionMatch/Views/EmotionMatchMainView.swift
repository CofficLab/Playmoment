import SwiftUI

/// 情绪配对主视图：棋盘背景 + 棋盘与侧栏。
///
/// 保留 EmotionMatch 原生的棋盘主题（RootView 背景 + 语义色），
/// 作为单视图注入 `ContentViewProviding`，不引入 Lumi 侧栏/工具栏壳。
struct EmotionMatchMainView: View {
    @ObservedObject var viewModel: EmotionMatchViewModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        RootView {
            EmotionMatchView(viewModel: viewModel)
        }
        .onChange(of: scenePhase) { _, newPhase in
            // 共享生命周期模式（同 SnakeKidsPodMainView）：离开前台停表。
            // 游戏没有暂停 UI，选择自动恢复——回到前台且有进行中的对局时
            // 直接续走计时，不把孩子丢在暂停态。
            if newPhase == .active {
                viewModel.resumeAfterInterruption()
            } else {
                viewModel.pauseForInterruption()
            }
        }
    }
}
