#if os(macOS)
    import SwiftUI

    /// macOS 主界面：只保留棋盘。
    ///
    /// 标题、分数、难度等配置全部移出正文——标题由宿主工具栏居中展示，
    /// 新局 / 暂停继续 / 提示与难度 / 规则 / 进度收进工具栏右侧。
    struct LinkGameView: View {
        @ObservedObject var viewModel: LinkGameViewModel

        var body: some View {
            LinkGameBoardView(viewModel: viewModel) {
                LinkGameOverOverlayView(viewModel: viewModel)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(16)
            .onDisappear {
                // 共享状态机在视图消失后仍存活：切走时暂停并落盘，
                // 避免计时器在后台继续倒计时。
                viewModel.pauseGame()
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

#endif