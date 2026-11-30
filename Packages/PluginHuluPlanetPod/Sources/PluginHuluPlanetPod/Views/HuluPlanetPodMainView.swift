import SwiftUI

/// 葫芦星球主视图：棋盘背景 + 地图主界面。
///
/// 保留 HuluPlanetPod 原生的棋盘主题（RootView 背景 + 语义色），
/// 作为单视图注入 `ContentViewProviding`，设置收进工具栏/齿轮 popover。
struct HuluPlanetPodMainView: View {
    @ObservedObject var viewModel: HuluPlanetViewModel

    var body: some View {
        RootView {
            HuluPlanetView(viewModel: viewModel)
        }
    }
}
