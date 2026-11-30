import SwiftUI

#if os(iOS)
    /// iOS 主界面：紧凑头部（标题 / 状态 / 设置）、棋盘与命令条。
    ///
    /// 难度等配置收进头部齿轮打开的设置面板，正文不再内联配置控件。
    struct LinkGameView: View {
        @ObservedObject var viewModel: LinkGameViewModel
        @Environment(\.scenePhase) private var scenePhase

        var body: some View {
            VStack(spacing: 0) {
                LinkGameHeaderView(viewModel: viewModel)

                LinkGameBoardView(viewModel: viewModel) {
                    LinkGameOverOverlayView(viewModel: viewModel)
                }

                LinkGameControlsView(viewModel: viewModel)
            }
            // 高度锁定为滚动壳的视口高度：头部 / 控制条占据固定空间，
            // 棋盘拿到真实剩余高度后可整体放进屏幕（见 iOSLinkGameBoardView）。
            .containerRelativeFrame(.vertical)
            .onChange(of: scenePhase) { _, newPhase in
                // 退到后台 / 被打断时自动暂停并落盘；回前台不自动恢复，
                // 由用户通过控制条的 Resume 手动继续。
                if newPhase != .active, viewModel.gameState == .playing {
                    viewModel.pauseGame()
                }
            }
            .onDisappear {
                // 共享状态机在视图消失后仍存活：切走时暂停并落盘。
                viewModel.pauseGame()
            }
        }
    }
#endif

// MARK: - Preview

#Preview("App") {
    ContentLayout()
        .hideTabPicker()
        .inRootView()
        .withDebugBar()
}