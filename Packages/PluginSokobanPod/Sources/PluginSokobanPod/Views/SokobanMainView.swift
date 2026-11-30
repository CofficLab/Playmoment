import LumiUI
import SwiftUI

/// 推箱子主视图：宿主主题背景 + 棋盘、方向键与侧栏。
struct SokobanMainView: View {
    @ObservedObject var viewModel: SokobanViewModel
    @LumiTheme private var theme

    var body: some View {
        ZStack {
            theme.background.ignoresSafeArea()
            SokobanView(viewModel: viewModel)
        }
        .foregroundStyle(theme.textPrimary)
        .tint(theme.primary)
    }
}