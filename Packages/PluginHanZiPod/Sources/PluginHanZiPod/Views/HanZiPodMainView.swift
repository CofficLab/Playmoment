import SwiftUI

/// 汉字识字主视图：棋盘背景 + 棋盘与侧栏。
///
/// 保留 HanZiPod 原生的棋盘主题（RootView 背景 + 语义色），
/// 作为单视图注入 `ContentViewProviding`，不引入 Lumi 侧栏/工具栏壳。
struct HanZiPodMainView: View {
    @ObservedObject var viewModel: HanZiPodViewModel

    var body: some View {
        RootView {
            HanZiPodView(viewModel: viewModel)
        }
    }
}
