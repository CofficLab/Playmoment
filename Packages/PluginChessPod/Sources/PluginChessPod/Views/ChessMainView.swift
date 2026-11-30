import SwiftUI

/// 国际象棋主视图：棋盘背景 + 棋盘与侧栏。
///
/// 保留 ChessPod 原生的棋盘主题（RootView 背景 + 语义色），
/// 作为单视图注入 `ContentViewProviding`，不引入 Lumi 侧栏/工具栏壳。
struct ChessMainView: View {
    @ObservedObject var viewModel: ChessViewModel

    var body: some View {
        RootView {
            ChessView(viewModel: viewModel)
        }
    }
}
