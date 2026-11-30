#if os(iOS)
import SwiftUI

struct MinesweeperCellView: View {
    let cell: Cell
    @ObservedObject var viewModel: MinesweeperViewModel
    @ObservedObject var soundPlayer: MinesweeperSoundEffectPlayer
    let size: CGFloat
    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion

    var body: some View {
        Button {
            // 插旗模式下轻点 = 插旗 / 取消小旗；普通模式轻点 = 打开。
            // 长按插旗始终保留（0.35s）。
            if viewModel.isFlagModeEnabled {
                soundPlayer.play(viewModel.toggleFlag(row: cell.row, col: cell.col))
            } else {
                soundPlayer.play(viewModel.revealCell(row: cell.row, col: cell.col))
            }
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
                    .fill(backgroundColor)
                    .overlay(cellHighlight)
                    .shadow(
                        color: cell.state == .hidden ? MinesweeperStyle.hiddenCellShadow.opacity(0.28) : .clear,
                        radius: 0,
                        x: 0,
                        y: MinesweeperStyle.cellShadowYOffset(reduceMotion: accessibilityReduceMotion)
                    )

                content
            }
            .frame(width: size, height: size)
            .animation(
                MinesweeperStyle.cellStateAnimation(reduceMotion: accessibilityReduceMotion),
                value: cell.state
            )
        }
        .buttonStyle(.plain)
        .disabled(viewModel.gameState == .won || viewModel.gameState == .lost)
        .simultaneousGesture(LongPressGesture(minimumDuration: 0.35).onEnded { _ in
            soundPlayer.play(viewModel.toggleFlag(row: cell.row, col: cell.col))
        })
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint(accessibilityHint)
        .frame(minWidth: MinesweeperStyle.minimumTouchTarget, minHeight: MinesweeperStyle.minimumTouchTarget)
    }

    var backgroundColor: Color {
        if cell.state == .revealed {
            if cell.isMine && cell.isExploded {
                return MinesweeperStyle.explodedCell
            }
            return MinesweeperStyle.revealedCell
        } else {
            return MinesweeperStyle.hiddenCell
        }
    }

    @ViewBuilder
    var cellHighlight: some View {
        if cell.state == .hidden {
            RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
                .stroke(Color.white.opacity(0.7), lineWidth: 2)
                .padding(2)
        }
    }

    @ViewBuilder
    var content: some View {
        switch cell.state {
        case .hidden:
            Image(systemName: "leaf.fill")
                .font(.system(size: size * 0.36, weight: .bold))
                .foregroundStyle(Color.white.opacity(0.75))
        case .flagged:
            Image(systemName: "flag.fill")
                .foregroundColor(MinesweeperStyle.flag)
                .font(.system(size: size * 0.48, weight: .heavy))
        case .revealed:
            if cell.isMine {
                Image(systemName: cell.isExploded ? "sparkles" : "seal.fill")
                    .foregroundColor(cell.isExploded ? .white : Color(red: 0.34, green: 0.28, blue: 0.22))
                    .font(.system(size: size * 0.44, weight: .heavy))
            } else if cell.adjacentMines > 0 {
                Text("\(cell.adjacentMines)")
                    .font(.system(size: size * 0.48, weight: .heavy, design: .rounded))
                    .foregroundColor(numberColor)
            }
        }
    }

    var numberColor: Color {
        MinesweeperStyle.numberColor(cell.adjacentMines)
    }

    private var accessibilityLabel: String {
        let coordinate = "\(cell.row + 1) 行 \(cell.col + 1) 列"
        switch cell.state {
        case .hidden: return "\(coordinate)，未打开的草地方块"
        case .flagged: return "\(coordinate)，已经插旗的方块"
        case .revealed where cell.isMine: return "\(coordinate)，惊喜点"
        case .revealed where cell.adjacentMines == 0: return "\(coordinate)，安全空地"
        case .revealed: return "\(coordinate)，附近有 \(cell.adjacentMines) 个惊喜点"
        }
    }

    private var accessibilityHint: String {
        switch cell.state {
        case .hidden:
            return viewModel.isFlagModeEnabled ? "轻点插旗，也可以长按插旗" : "轻点打开，长按插旗"
        case .flagged:
            return viewModel.isFlagModeEnabled ? "轻点可以取消小旗" : "长按可以取消小旗"
        case .revealed:
            return "观察这个数字，判断周围草地"
        }
    }
}

// MARK: - Preview

#Preview("App") {
    ContentLayout()
        .hideTabPicker()
        .inRootView()
        .withDebugBar()
}
#endif
