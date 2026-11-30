import SwiftUI

/// 植物保卫战主视图：棋盘背景 + 草坪页（草坪、植物栏、对局命令）。
///
/// 保留 PlantDefensePod 原生的棋盘主题（RootView 背景 + 语义色），
/// 作为单视图注入 `ContentViewProviding`，不引入 Lumi 侧栏/工具栏壳。
struct PlantDefensePodMainView: View {
    @ObservedObject var viewModel: PlantDefenseViewModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        RootView {
            PlantDefenseView(viewModel: viewModel)
        }
        .onChange(of: scenePhase) { _, newPhase in
            // 共享生命周期模式（同 SnakeKidsPodMainView）：离开前台即暂停，
            // 回到前台保持暂停，由玩家通过侧栏“继续”按钮恢复。
            guard newPhase != .active else { return }
            viewModel.pauseForInterruption()
        }
    }
}
