import LumiUI
import SwiftUI

/// 数独主视图：宿主主题背景 + 棋盘、键盘与侧栏。
struct SudokuMainView: View {
    @ObservedObject var viewModel: SudokuViewModel
    @LumiTheme private var theme

    var body: some View {
        ZStack {
            theme.background.ignoresSafeArea()
            SudokuView(viewModel: viewModel)
        }
        .foregroundStyle(theme.textPrimary)
        .tint(theme.primary)
    }
}