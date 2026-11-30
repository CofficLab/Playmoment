import LumiUI
import SwiftUI

/// 五子棋棋盘：15×15 交叉点落子，Canvas 绘制网格与棋子，SpatialTapGesture 处理落子。
///
/// 棋盘本体（木色盘面、黑白棋子、星位、最近一手标记）保留游戏语义色，
/// 仅外框线接入主题，使其在 Lumi 主题间切换时保持协调。
struct GomokuBoardView: View {
    @ObservedObject var viewModel: GomokuViewModel
    @LumiTheme private var theme

    private let boardSize = GomokuEngine.boardSize

    var body: some View {
        GeometryReader { proxy in
            let length = min(proxy.size.width, proxy.size.height)
            let spacing = length / CGFloat(boardSize - 1)

            ZStack {
                boardGrid(length: length, spacing: spacing)
                stones(spacing: spacing)
                lastMoveMarker(spacing: spacing)
                tapTargets(spacing: spacing)
            }
            .frame(width: length, height: length)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    // MARK: - 命中区

    /// 每个交叉点一块隐形命中区：iPhone 网格间距约 25pt，低于 44pt 最小可点
    /// 目标，因此命中区取 max(44, spacing)。命中后仍按全局坐标就近吸附到
    /// 交叉点，相邻命中区重叠时不会误映射。
    private func tapTargets(spacing: CGFloat) -> some View {
        let side = max(44, spacing)
        return ZStack {
            ForEach(0..<boardSize, id: \.self) { row in
                ForEach(0..<boardSize, id: \.self) { col in
                    Color.clear
                        .frame(width: side, height: side)
                        .contentShape(Rectangle())
                        .gesture(
                            SpatialTapGesture()
                                .onEnded { event in
                                    let x = CGFloat(col) * spacing - side / 2 + event.location.x
                                    let y = CGFloat(row) * spacing - side / 2 + event.location.y
                                    let tappedCol = min(boardSize - 1, max(0, Int((x / spacing).rounded())))
                                    let tappedRow = min(boardSize - 1, max(0, Int((y / spacing).rounded())))
                                    viewModel.tap(row: tappedRow, col: tappedCol)
                                }
                        )
                        .position(x: CGFloat(col) * spacing, y: CGFloat(row) * spacing)
                }
            }
        }
    }

    // MARK: - 网格

    private func boardGrid(length: CGFloat, spacing: CGFloat) -> some View {
        Canvas { context, size in
            var path = Path()
            for i in 0..<boardSize {
                let p = CGFloat(i) * spacing
                path.move(to: CGPoint(x: p, y: 0))
                path.addLine(to: CGPoint(x: p, y: size.height))
                path.move(to: CGPoint(x: 0, y: p))
                path.addLine(to: CGPoint(x: size.width, y: p))
            }
            context.stroke(path, with: .color(Color.black.opacity(0.55)), lineWidth: 1)

            // 星位（天元 + 四星）
            let starPoints = [(7, 7), (3, 3), (3, 11), (11, 3), (11, 11)]
            for (r, c) in starPoints {
                let center = CGPoint(x: CGFloat(c) * spacing, y: CGFloat(r) * spacing)
                let rect = CGRect(x: center.x - 3, y: center.y - 3, width: 6, height: 6)
                context.fill(Path(ellipseIn: rect), with: .color(Color.black.opacity(0.55)))
            }
        }
        .background(Color(red: 0.91, green: 0.83, blue: 0.68))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay { RoundedRectangle(cornerRadius: 8).stroke(theme.textTertiary.opacity(0.5), lineWidth: 2) }
        .shadow(color: .black.opacity(0.15), radius: 24, y: 14)
    }

    // MARK: - 棋子

    private func stones(spacing: CGFloat) -> some View {
        ZStack {
            ForEach(0..<boardSize, id: \.self) { row in
                ForEach(0..<boardSize, id: \.self) { col in
                    if let stone = viewModel.piece(row: row, col: col) {
                        Circle()
                            .fill(stone == .black ? Color.black : Color.white)
                            .overlay(Circle().stroke(Color.black.opacity(0.45), lineWidth: 1))
                            .frame(width: spacing * 0.82, height: spacing * 0.82)
                            .position(x: CGFloat(col) * spacing, y: CGFloat(row) * spacing)
                            .shadow(color: .black.opacity(stone == .black ? 0.45 : 0.18), radius: 2, y: 1)
                            .allowsHitTesting(false)
                    }
                }
            }
        }
    }

    // MARK: - 最近一手标记

    private func lastMoveMarker(spacing: CGFloat) -> some View {
        ZStack {
            ForEach(0..<boardSize, id: \.self) { row in
                ForEach(0..<boardSize, id: \.self) { col in
                    if viewModel.isLastMove(row: row, col: col) {
                        Circle()
                            .stroke(Color.red.opacity(0.9), lineWidth: 2)
                            .frame(width: spacing * 0.82, height: spacing * 0.82)
                            .position(x: CGFloat(col) * spacing, y: CGFloat(row) * spacing)
                            .allowsHitTesting(false)
                    }
                }
            }
        }
    }
}
