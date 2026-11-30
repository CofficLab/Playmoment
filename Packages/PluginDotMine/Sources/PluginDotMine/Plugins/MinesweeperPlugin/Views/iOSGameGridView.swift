#if os(iOS)
import SwiftUI

/// 游戏网格组件：仅横向滚动的扫雷游戏区域。
/// 纵向不再内嵌滚动（外层 GameContentShell 的页面滚动负责垂直方向），
/// 棋盘按内容自身高度撑开，替换原先固定的 minHeight 340。
struct GameGridView: View {
    @ObservedObject var viewModel: MinesweeperViewModel
    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion
    @StateObject private var soundPlayer = MinesweeperSoundEffectPlayer()
    /// 面板全宽（含外层 14pt padding 与棋盘内层 8pt padding 的修正量在外部扣除）。
    @State private var panelWidth: CGFloat = 0

    /// 外层 padding(14)×2 + gridContent 内层 padding(8)×2。
    private static let widthAllowance: CGFloat = 44

    var body: some View {
        let cellSize = MinesweeperStyle.cellSize(
            availableWidth: max(0, panelWidth - Self.widthAllowance),
            rows: viewModel.rows,
            cols: viewModel.cols
        )
        let contentHeight = cellSize * CGFloat(viewModel.rows)
            + MinesweeperStyle.boardSpacing * CGFloat(max(viewModel.rows - 1, 0))
            + 16 // gridContent 内层 padding(8)×2

        ScrollView(.horizontal, showsIndicators: false) {
            gridContent(cellSize: cellSize)
        }
        .frame(height: contentHeight)
        .frame(maxWidth: .infinity)
        .padding(14)
        .background(MinesweeperStyle.panel, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(MinesweeperStyle.panelStroke, lineWidth: 2)
        )
        .background(
            GeometryReader { geometry in
                Color.clear
                    .onAppear { panelWidth = geometry.size.width }
                    .onChange(of: geometry.size.width) { _, newWidth in panelWidth = newWidth }
            }
        )
    }

    // MARK: - Grid Content

    private func gridContent(cellSize: CGFloat) -> some View {
        VStack(spacing: MinesweeperStyle.boardSpacing) {
            ForEach(0..<viewModel.rows, id: \.self) { row in
                HStack(spacing: MinesweeperStyle.boardSpacing) {
                    ForEach(0..<viewModel.cols, id: \.self) { col in
                        MinesweeperCellView(
                            cell: viewModel.grid[row][col],
                            viewModel: viewModel,
                            soundPlayer: soundPlayer,
                            size: cellSize
                        )
                    }
                }
            }
        }
        .padding(8)
        .background(Color(red: 0.32, green: 0.62, blue: 0.40), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(
            color: Color.black.opacity(0.12),
            radius: MinesweeperStyle.boardShadowRadius(reduceMotion: accessibilityReduceMotion),
            y: MinesweeperStyle.boardShadowYOffset(reduceMotion: accessibilityReduceMotion)
        )
    }
}

// MARK: - Preview

#Preview("Game Grid") {
    GameGridView(viewModel: MinesweeperViewModel())
}
#endif
