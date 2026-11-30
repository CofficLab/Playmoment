#if os(macOS)
import SwiftUI

/// 扫雷游戏主视图 - macOS 平台
///
/// 棋盘是页面焦点：没有页头，矿场地图收成横向一条，
/// 重开 / 提示 / 复盘、难度 / 声音 / 战绩都收进工具栏。
struct MinesweeperView: View {
    @ObservedObject var viewModel: MinesweeperViewModel
    @StateObject private var ambientPlayer = MinesweeperBackgroundMusicPlayer()
    @State private var activeLevelID: String?
    @AppStorage("dotmine.showsHintCards") private var showsHintCards = true

    var body: some View {
        GeometryReader { proxy in
            content(width: proxy.size.width)
                .frame(minHeight: proxy.size.height, alignment: .top)
        }
        .background(MinesweeperStyle.background.ignoresSafeArea())
        .onAppear {
            ambientPlayer.play(.gentleMeadow)
        }
    }

    private func content(width: CGFloat) -> some View {
        let isWide = width >= 980
        let horizontalPadding: CGFloat = isWide ? 28 : 16
        let contentWidth = max(0, width - horizontalPadding * 2)
        let spacing: CGFloat = isWide ? 14 : 10
        let boardWidth: CGFloat = min(760, contentWidth)

        return VStack(spacing: spacing) {
            MinesweeperLevelMapView(activeLevelID: activeLevelID) { plan in
                startLevel(plan)
            }

            MinesweeperStatusStrip(viewModel: viewModel)

            GameGridView_Mac(viewModel: viewModel)
                .frame(maxWidth: boardWidth, maxHeight: .infinity)

            if showsHintCards, let hint = viewModel.hint {
                MinesweeperHintCard(hint: hint)
                    .frame(maxWidth: boardWidth)
            }
        }
        .frame(width: min(1200, contentWidth))
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, 14)
    }

    private func startLevel(_ plan: MinesweeperLevelPlayPlan) {
        activeLevelID = plan.levelID
        ambientPlayer.play(plan.ambientCue)
        viewModel.difficulty = plan.nearestDifficulty
        viewModel.resetGame()
    }
}

// MARK: - Preview

#Preview("Minesweeper macOS") {
    MinesweeperView(viewModel: MinesweeperViewModel())
        .frame(width: 900, height: 760)
}
#endif