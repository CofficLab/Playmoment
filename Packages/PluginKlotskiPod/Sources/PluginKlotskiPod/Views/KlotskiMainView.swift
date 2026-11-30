import LumiUI
import SwiftUI

/// 华容道主视图：宿主主题背景 + 棋盘、方向键与命令栏。
struct KlotskiMainView: View {
    @ObservedObject var viewModel: KlotskiViewModel
    @LumiTheme private var theme

    var body: some View {
        ZStack {
            theme.background.ignoresSafeArea()
            KlotskiView(viewModel: viewModel)
        }
        .foregroundStyle(theme.textPrimary)
        .tint(theme.primary)
    }
}