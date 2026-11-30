import LumiUI
import SwiftUI

/// 推箱子棋盘：墙体、目标点、箱子与玩家，点击相邻格移动一步。
struct SokobanBoardView: View {
    @ObservedObject var viewModel: SokobanViewModel

    private var rows: Int { viewModel.level.rowCount }
    private var columns: Int { viewModel.level.columns }

    var body: some View {
        GeometryReader { proxy in
            let cell = min(
                proxy.size.width / CGFloat(columns),
                proxy.size.height / CGFloat(rows)
            )
            let boardWidth = cell * CGFloat(columns)
            let boardHeight = cell * CGFloat(rows)

            ZStack {
                SokobanPalette.frameColor
                VStack(spacing: 0) {
                    ForEach(0..<rows, id: \.self) { row in
                        HStack(spacing: 0) {
                            ForEach(0..<columns, id: \.self) { column in
                                cellView(row: row, column: column, cell: cell)
                            }
                        }
                    }
                }
                .frame(width: boardWidth, height: boardHeight)

                if viewModel.isSolved {
                    solvedBadge(cell: cell)
                        // 停在顶端墙带上，避免遮住已归位的箱子与玩家。
                        .offset(y: -(boardHeight - cell) / 2)
                }
            }
            .frame(width: boardWidth, height: boardHeight)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(SokobanPalette.frameBorder, lineWidth: 2)
            }
            .shadow(color: .black.opacity(0.3), radius: 22, y: 14)
            .animation(.snappy(duration: 0.16), value: viewModel.state)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .aspectRatio(CGFloat(columns) / CGFloat(rows), contentMode: .fit)
        .accessibilityIdentifier("toybox.sokoban.board")
        .accessibilityElement(children: .contain)
    }

    private func cellView(row: Int, column: Int, cell: CGFloat) -> some View {
        let position = SokobanCell(row: row, column: column)
        let isWall = viewModel.level.walls.contains(position)
        let isGoal = viewModel.level.goals.contains(position)
        let hasBox = viewModel.state.boxes.contains(position)
        let hasPlayer = viewModel.state.player == position
        let shape = RoundedRectangle(cornerRadius: cell * 0.08)

        return ZStack {
            if isWall {
                shape
                    .fill(SokobanPalette.wall)
                    .overlay {
                        shape.stroke(SokobanPalette.wallEdge, lineWidth: max(1, cell * 0.02))
                    }
            } else {
                shape
                    .fill(floorColor(row: row, column: column))
                    .overlay {
                        shape.stroke(SokobanPalette.grid, lineWidth: max(0.5, cell * 0.012))
                    }

                if isGoal {
                    goalMarker(cell: cell)
                }
                if hasBox {
                    boxView(onGoal: isGoal, cell: cell)
                } else if hasPlayer {
                    playerView(cell: cell)
                }
            }
        }
        .frame(width: cell, height: cell)
        .padding(cell * 0.015)
        .contentShape(Rectangle())
        .onTapGesture {
            viewModel.tap(row: row, column: column)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel(
            position: position,
            isWall: isWall,
            isGoal: isGoal,
            hasBox: hasBox,
            hasPlayer: hasPlayer
        ))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction {
            viewModel.tap(row: row, column: column)
        }
    }

    private func goalMarker(cell: CGFloat) -> some View {
        ZStack {
            Circle()
                .stroke(SokobanPalette.goal, lineWidth: max(1.5, cell * 0.04))
                .frame(width: cell * 0.5, height: cell * 0.5)
            Circle()
                .fill(SokobanPalette.goal.opacity(0.8))
                .frame(width: cell * 0.12, height: cell * 0.12)
        }
        .allowsHitTesting(false)
    }

    private func boxView(onGoal: Bool, cell: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: cell * 0.12)
        let colors = onGoal
            ? [SokobanPalette.boxOnGoalTop, SokobanPalette.boxOnGoalBottom]
            : [SokobanPalette.boxTop, SokobanPalette.boxBottom]

        return ZStack {
            shape.fill(LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom))
            shape.stroke(SokobanPalette.boxEdge, lineWidth: max(1, cell * 0.025))
            Image(systemName: onGoal ? "checkmark" : "shippingbox.fill")
                .font(.system(size: cell * 0.3, weight: .heavy))
                .foregroundStyle(SokobanPalette.cream)
        }
        .frame(width: cell * 0.76, height: cell * 0.76)
        .shadow(color: .black.opacity(0.2), radius: cell * 0.04, y: cell * 0.02)
        .allowsHitTesting(false)
    }

    private func playerView(cell: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(LinearGradient(
                    colors: [SokobanPalette.playerTop, SokobanPalette.playerBottom],
                    startPoint: .top,
                    endPoint: .bottom
                ))
            Circle()
                .stroke(Color.white.opacity(0.65), lineWidth: max(1, cell * 0.022))
            Image(systemName: "figure.stand")
                .font(.system(size: cell * 0.3, weight: .bold))
                .foregroundStyle(.white)
        }
        .frame(width: cell * 0.7, height: cell * 0.7)
        .shadow(color: .black.opacity(0.25), radius: cell * 0.04, y: cell * 0.02)
        .allowsHitTesting(false)
    }

    private func solvedBadge(cell: CGFloat) -> some View {
        Label("过关", systemImage: "checkmark.seal.fill")
            .font(.system(size: max(13, cell * 0.18), weight: .heavy))
            .foregroundStyle(.white)
            .padding(.horizontal, max(12, cell * 0.2))
            .padding(.vertical, max(8, cell * 0.1))
            .background(SokobanPalette.success.opacity(0.92), in: Capsule())
            .shadow(color: .black.opacity(0.25), radius: 10, y: 4)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func floorColor(row: Int, column: Int) -> Color {
        (row + column).isMultiple(of: 2) ? SokobanPalette.floorA : SokobanPalette.floorB
    }

    private func accessibilityLabel(
        position: SokobanCell,
        isWall: Bool,
        isGoal: Bool,
        hasBox: Bool,
        hasPlayer: Bool
    ) -> String {
        var parts = [position.positionTitle]
        if isWall {
            parts.append("墙")
        } else if hasBox {
            parts.append(isGoal ? "箱子在目标上" : "箱子")
        } else if hasPlayer {
            parts.append(isGoal ? "玩家在目标上" : "玩家")
        } else if isGoal {
            parts.append("目标点")
        } else {
            parts.append("地面")
        }
        return parts.joined(separator: "，")
    }
}

enum SokobanPalette {
    static let frameColor = Color(red: 0.24, green: 0.20, blue: 0.17)
    static let frameBorder = Color(red: 0.55, green: 0.44, blue: 0.30)
    static let floorA = Color(red: 0.93, green: 0.88, blue: 0.78)
    static let floorB = Color(red: 0.89, green: 0.84, blue: 0.73)
    static let grid = Color(red: 0.72, green: 0.64, blue: 0.51).opacity(0.6)
    static let wall = Color(red: 0.32, green: 0.28, blue: 0.24)
    static let wallEdge = Color(red: 0.46, green: 0.40, blue: 0.34)
    static let goal = Color(red: 0.82, green: 0.58, blue: 0.18)
    static let boxTop = Color(red: 0.84, green: 0.62, blue: 0.33)
    static let boxBottom = Color(red: 0.65, green: 0.42, blue: 0.18)
    static let boxOnGoalTop = Color(red: 0.42, green: 0.68, blue: 0.40)
    static let boxOnGoalBottom = Color(red: 0.24, green: 0.48, blue: 0.26)
    static let boxEdge = Color(red: 0.36, green: 0.22, blue: 0.09)
    static let cream = Color(red: 1.0, green: 0.96, blue: 0.87)
    static let playerTop = Color(red: 0.30, green: 0.56, blue: 0.72)
    static let playerBottom = Color(red: 0.15, green: 0.36, blue: 0.54)
    static let success = Color(red: 0.25, green: 0.52, blue: 0.30)
}