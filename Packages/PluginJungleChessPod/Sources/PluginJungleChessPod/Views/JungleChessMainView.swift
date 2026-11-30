import LumiUI
import SwiftUI

/// 斗兽棋主视图：宿主主题背景 + 棋盘与对局命令。
struct JungleChessMainView: View {
    @ObservedObject var viewModel: JungleChessViewModel
    @LumiTheme private var theme

    var body: some View {
        ZStack {
            theme.background.ignoresSafeArea()
            JungleChessView(viewModel: viewModel)
        }
        .foregroundStyle(theme.textPrimary)
        .tint(theme.primary)
    }
}