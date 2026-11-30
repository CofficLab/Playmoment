#if os(iOS)
import SwiftUI

/// 扫雷游戏主视图 - iOS 平台
///
/// 紧凑页头只放标题、当前难度和设置入口；难度 / 声音 / 提示等配置
/// 都收进设置面板。棋盘和矿场地图仍是页面主体。
struct MinesweeperView: View {
    @ObservedObject var viewModel: MinesweeperViewModel
    @StateObject private var ambientPlayer = MinesweeperBackgroundMusicPlayer()
    @State private var activeLevelID: String?
    @State private var showingSettings = false
    @AppStorage("dotmine.showsHintCards") private var showsHintCards = true

    var body: some View {
        VStack(spacing: 12) {
            header

            MinesweeperStatusStrip(viewModel: viewModel)

            MinesweeperLevelMapView(activeLevelID: activeLevelID) { plan in
                startLevel(plan)
            }

            GameGridView(viewModel: viewModel)

            if showsHintCards, let hint = viewModel.hint {
                MinesweeperHintCard(hint: hint)
            }

            MinesweeperCommandBar(viewModel: viewModel)
        }
        .padding(16)
        .frame(maxWidth: 700)
        .frame(maxWidth: .infinity)
        .background(MinesweeperStyle.background.ignoresSafeArea())
        .onAppear {
            ambientPlayer.play(.gentleMeadow)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("DotMine")
                    .font(.caption.weight(.heavy))
                    .foregroundStyle(MinesweeperStyle.ink.opacity(0.72))
                Text("泡泡矿场")
                    .font(.system(size: 28, weight: .heavy))
                    .foregroundStyle(MinesweeperStyle.ink)
            }

            Spacer(minLength: 0)

            statusPill

            settingsButton
        }
        .frame(maxWidth: .infinity)
    }

    /// 当前难度（等级）与对局状态。
    private var statusPill: some View {
        Label(
            viewModel.difficulty.title,
            systemImage: viewModel.gameState.mascotSymbol
        )
        .font(.subheadline.weight(.heavy))
        .foregroundStyle(MinesweeperStyle.ink)
        .padding(.horizontal, 12)
        .frame(minHeight: 40)
        .background(Color.white.opacity(0.72), in: Capsule())
        .overlay {
            Capsule().stroke(MinesweeperStyle.panelStroke, lineWidth: 1.5)
        }
        .accessibilityLabel("当前难度 \(viewModel.difficulty.title)")
    }

    private var settingsButton: some View {
        Button {
            showingSettings.toggle()
        } label: {
            Image(systemName: "slider.horizontal.3")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(MinesweeperStyle.ink)
                .frame(width: 40, height: 40)
                .background(Color.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(MinesweeperStyle.panelStroke, lineWidth: 1.5)
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("设置")
        .accessibilityHint("打开难度、声音、提示和战绩设置")
        .popover(isPresented: $showingSettings, arrowEdge: .bottom) {
            MinesweeperSettingsPanel(viewModel: viewModel)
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

    // MARK: - Helpers

    private func startLevel(_ plan: MinesweeperLevelPlayPlan) {
        activeLevelID = plan.levelID
        ambientPlayer.play(plan.ambientCue)
        viewModel.difficulty = plan.nearestDifficulty
        viewModel.resetGame()
    }
}

// MARK: - Preview

#Preview("Minesweeper iOS") {
    MinesweeperView(viewModel: MinesweeperViewModel())
}
#endif