import SwiftUI

#if os(iOS)
    /// iOS 主界面：紧凑头部（标题 / 状态）、棋盘与命令条。
    ///
    /// 难度等配置收进导航栏右上角设置按钮打开的设置面板，正文不再内联配置控件。
    struct LinkGameView: View {
        @ObservedObject var viewModel: LinkGameViewModel
        @Environment(\.scenePhase) private var scenePhase
        @State private var showingSettings = false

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
            .toolbar { settingsToolbarItem }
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

        /// 导航栏右上角的设置入口，popover 锚定按钮，紧凑宽度降级为 sheet。
        @ToolbarContentBuilder
        private var settingsToolbarItem: some ToolbarContent {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingSettings.toggle()
                } label: {
                    Image(systemName: "slider.horizontal.3")
                }
                .accessibilityLabel("设置")
                .accessibilityHint("打开难度、规则和对局进度设置")
                .accessibilityIdentifier("toybox.link.settings")
                .popover(isPresented: $showingSettings, arrowEdge: .bottom) {
                    LinkGameSettingsPanel(viewModel: viewModel)
                        .frame(
                            minWidth: 320,
                            idealWidth: 360,
                            maxWidth: 400,
                            minHeight: 420,
                            idealHeight: 560,
                            maxHeight: 680
                        )
                        .presentationCompactAdaptation(.sheet)
                }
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