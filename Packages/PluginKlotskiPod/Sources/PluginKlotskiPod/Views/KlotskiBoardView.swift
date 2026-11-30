import LumiUI
import SwiftUI

/// 华容道棋盘：4 列 × 5 行滑块、底部出口标记、点选与拖拽移动。
struct KlotskiBoardView: View {
    @ObservedObject var viewModel: KlotskiViewModel

    var body: some View {
        GeometryReader { proxy in
            let cell = min(
                proxy.size.width / CGFloat(KlotskiEngine.columns),
                proxy.size.height / CGFloat(KlotskiEngine.rows)
            )
            let boardWidth = cell * CGFloat(KlotskiEngine.columns)
            let boardHeight = cell * CGFloat(KlotskiEngine.rows)

            ZStack(alignment: .topLeading) {
                boardBackground(cell: cell, width: boardWidth, height: boardHeight)
                exitMarker(cell: cell)
                ForEach(viewModel.pieces) { piece in
                    pieceView(piece, cell: cell)
                        .frame(
                            width: cell * CGFloat(piece.width),
                            height: cell * CGFloat(piece.height)
                        )
                        .offset(
                            x: cell * CGFloat(piece.column),
                            y: cell * CGFloat(piece.row)
                        )
                }
            }
            .frame(width: boardWidth, height: boardHeight, alignment: .topLeading)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(KlotskiPalette.gold.opacity(0.5), lineWidth: 2)
            }
            .shadow(color: .black.opacity(0.3), radius: 22, y: 14)
            .animation(.snappy(duration: 0.16), value: viewModel.pieces)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .aspectRatio(
            CGFloat(KlotskiEngine.columns) / CGFloat(KlotskiEngine.rows),
            contentMode: .fit
        )
        .accessibilityIdentifier("toybox.klotski.board")
        .accessibilityElement(children: .contain)
    }

    private func boardBackground(cell: CGFloat, width: CGFloat, height: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            Rectangle().fill(KlotskiPalette.board)
            ForEach(0..<KlotskiEngine.rows, id: \.self) { row in
                ForEach(0..<KlotskiEngine.columns, id: \.self) { column in
                    RoundedRectangle(cornerRadius: cell * 0.1)
                        .fill(KlotskiPalette.pit)
                        .frame(width: cell * 0.92, height: cell * 0.92)
                        .offset(
                            x: cell * CGFloat(column) + cell * 0.04,
                            y: cell * CGFloat(row) + cell * 0.04
                        )
                }
            }
            RoundedRectangle(cornerRadius: 12)
                .stroke(KlotskiPalette.grid.opacity(0.6), lineWidth: 1)
        }
        .frame(width: width, height: height)
        .allowsHitTesting(false)
    }

    private func exitMarker(cell: CGFloat) -> some View {
        VStack(spacing: cell * 0.02) {
            Image(systemName: "arrow.down.to.line")
                .font(.system(size: cell * 0.22, weight: .bold))
            Text("出口")
                .font(.system(size: cell * 0.13, weight: .heavy))
        }
        .foregroundStyle(KlotskiPalette.exit.opacity(0.55))
        .frame(
            width: cell * CGFloat(KlotskiEngine.columns - 2),
            height: cell
        )
        .offset(
            x: cell * CGFloat(KlotskiEngine.exitColumn),
            y: cell * CGFloat(KlotskiEngine.rows - 1)
        )
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func pieceView(_ piece: KlotskiPiece, cell: CGFloat) -> some View {
        let isSelected = viewModel.selectedPieceID == piece.id
        let shape = RoundedRectangle(cornerRadius: cell * 0.12)

        return ZStack {
            shape.fill(fill(for: piece))
            shape.stroke(border(for: piece), lineWidth: max(1.2, cell * 0.025))
            if isSelected {
                shape.stroke(KlotskiPalette.selection, lineWidth: max(2.5, cell * 0.055))
            }
            if viewModel.isSolved, piece.role == .cao {
                shape.stroke(Color.white.opacity(0.9), lineWidth: max(2, cell * 0.04))
            }
            Text(piece.name)
                .font(.system(size: nameSize(for: piece, cell: cell), weight: .heavy))
                .foregroundStyle(textColor(for: piece))
                .minimumScaleFactor(0.6)
                .lineLimit(1)
        }
        .padding(cell * 0.03)
        .contentShape(shape)
        .onTapGesture { viewModel.select(piece.id) }
        .gesture(
            // 长按后再拖动：快速滑动交给外层 ScrollView 滚动，避免误把翻页手势
            // 当成棋子移动。
            LongPressGesture(minimumDuration: 0.15)
                .sequenced(before: DragGesture(minimumDistance: 6))
                .onEnded { value in
                    guard case .second(true, let drag?) = value else { return }
                    viewModel.drag(
                        pieceID: piece.id,
                        translation: drag.translation,
                        cellSize: cell
                    )
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel(for: piece, isSelected: isSelected))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { viewModel.select(piece.id) }
    }

    private func nameSize(for piece: KlotskiPiece, cell: CGFloat) -> CGFloat {
        let smallestSide = CGFloat(min(piece.width, piece.height))
        return cell * (0.24 + 0.1 * smallestSide)
    }

    private func fill(for piece: KlotskiPiece) -> LinearGradient {
        let colors: [Color]
        switch piece.role {
        case .cao:
            colors = [KlotskiPalette.caoTop, KlotskiPalette.caoBottom]
        case .guanYu:
            colors = [KlotskiPalette.guanTop, KlotskiPalette.guanBottom]
        case .general:
            colors = [KlotskiPalette.woodTop, KlotskiPalette.woodBottom]
        case .soldier:
            colors = [KlotskiPalette.soldierTop, KlotskiPalette.soldierBottom]
        }
        return LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom)
    }

    private func border(for piece: KlotskiPiece) -> Color {
        switch piece.role {
        case .cao: KlotskiPalette.gold
        case .guanYu: KlotskiPalette.ink.opacity(0.35)
        case .general, .soldier: KlotskiPalette.ink.opacity(0.25)
        }
    }

    private func textColor(for piece: KlotskiPiece) -> Color {
        switch piece.role {
        case .cao: KlotskiPalette.cream
        case .guanYu, .general, .soldier: KlotskiPalette.ink
        }
    }

    private func accessibilityLabel(for piece: KlotskiPiece, isSelected: Bool) -> String {
        var parts = [piece.name, piece.sizeTitle, piece.positionTitle]
        if isSelected { parts.append("已选中") }
        return parts.joined(separator: "，")
    }
}

enum KlotskiPalette {
    static let board = Color(red: 0.24, green: 0.16, blue: 0.11)
    static let pit = Color(red: 0.15, green: 0.09, blue: 0.06)
    static let grid = Color(red: 0.38, green: 0.27, blue: 0.18)
    static let caoTop = Color(red: 0.80, green: 0.28, blue: 0.20)
    static let caoBottom = Color(red: 0.55, green: 0.13, blue: 0.10)
    static let guanTop = Color(red: 0.87, green: 0.68, blue: 0.34)
    static let guanBottom = Color(red: 0.70, green: 0.48, blue: 0.19)
    static let woodTop = Color(red: 0.96, green: 0.91, blue: 0.81)
    static let woodBottom = Color(red: 0.86, green: 0.78, blue: 0.64)
    static let soldierTop = Color(red: 0.92, green: 0.87, blue: 0.76)
    static let soldierBottom = Color(red: 0.80, green: 0.72, blue: 0.58)
    static let ink = Color(red: 0.28, green: 0.17, blue: 0.10)
    static let cream = Color(red: 1.0, green: 0.96, blue: 0.88)
    static let gold = Color(red: 0.95, green: 0.78, blue: 0.40)
    static let selection = Color(red: 1.0, green: 0.84, blue: 0.30)
    static let exit = Color(red: 0.98, green: 0.86, blue: 0.55)
}