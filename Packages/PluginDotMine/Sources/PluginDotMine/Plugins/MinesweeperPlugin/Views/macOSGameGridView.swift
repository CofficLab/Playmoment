#if os(macOS)
import SwiftUI

/// 游戏网格组件 - macOS 平台
/// 负责渲染扫雷游戏的单元格矩阵
struct GameGridView_Mac: View {
    @ObservedObject var viewModel: MinesweeperViewModel
    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion
    @StateObject private var soundPlayer = MinesweeperSoundEffectPlayer()

    var body: some View {
        GeometryReader { proxy in
            let size = MinesweeperStyle.cellSize(
                availableWidth: proxy.size.width - 28,
                availableHeight: proxy.size.height - 28,
                rows: viewModel.rows,
                cols: viewModel.cols
            )

            VStack {
                gridContent(cellSize: size)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(14)
            .background(MinesweeperStyle.panel, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(MinesweeperStyle.panelStroke, lineWidth: 2)
            )
        }
        .frame(minHeight: 360)
    }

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

#Preview("Game Grid Mac") {
    GameGridView_Mac(viewModel: MinesweeperViewModel())
}
#endif
