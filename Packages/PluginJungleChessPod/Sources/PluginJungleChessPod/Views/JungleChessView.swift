import LumiUI
import SwiftUI

/// 斗兽棋主界面：棋盘与对局命令；设置收进独立按钮。
///
/// macOS 只保留棋盘，新局/悔棋与设置都在窗口工具栏；iOS 保留头部与棋盘下方的命令栏。
struct JungleChessView: View {
    @ObservedObject var viewModel: JungleChessViewModel
    @LumiTheme private var theme
    #if os(iOS)
    @State private var showingSettings = false
    #endif

    var body: some View {
        #if os(iOS)
        // 内容壳不代管滚动；矮屏 / 横屏时自行滚动，避免棋盘被压缩。
        GeometryReader { proxy in
            ScrollView(.vertical) {
                content(width: proxy.size.width)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        #else
        GeometryReader { proxy in
            content(width: proxy.size.width)
                .frame(minHeight: proxy.size.height, alignment: .top)
        }
        #endif
    }

    private func content(width: CGFloat) -> some View {
        let isWide = width >= 980
        let horizontalPadding: CGFloat = isWide ? 28 : 16
        let contentWidth = max(0, width - horizontalPadding * 2)
        let verticalPadding: CGFloat = isWide ? 26 : 14
        let spacing: CGFloat = isWide ? 18 : 14
        let maxBoardWidth: CGFloat = isWide ? min(620, contentWidth) : min(560, contentWidth)
        #if os(iOS)
        let commandWidth: CGFloat = min(maxBoardWidth, isWide ? 460 : maxBoardWidth)
        #endif

        return VStack(spacing: spacing) {
            #if os(iOS)
            header
            JungleChessBoardView(viewModel: viewModel)
                .frame(width: maxBoardWidth, height: maxBoardWidth * 9 / 7)
            commandBar
                .frame(maxWidth: commandWidth)
            #else
            // macOS 无头部与命令栏：棋盘按剩余高度自适应，新局/悔棋在窗口工具栏。
            JungleChessBoardView(viewModel: viewModel)
                .frame(maxWidth: maxBoardWidth, maxHeight: .infinity)
            #endif
        }
        .frame(width: min(1200, contentWidth))
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, verticalPadding)
    }

    #if os(iOS)
    /// iOS 的新局/悔棋：留在棋盘下方；macOS 已移入窗口工具栏。
    private var commandBar: some View {
        HStack(spacing: 8) {
            Button {
                viewModel.newGame()
            } label: {
                Label("新局", systemImage: "arrow.counterclockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("toybox.junglechess.newGame")

            Button {
                viewModel.undo()
            } label: {
                Label("悔棋", systemImage: "arrow.uturn.backward")
                    .frame(maxWidth: .infinity)
            }
            .disabled(!viewModel.canUndo)
            .accessibilityIdentifier("toybox.junglechess.undo")
        }
        .controlSize(.large)
    }
    #endif

    #if os(iOS)
    /// iOS 头部：游戏名、状态与设置入口；macOS 全部收进工具栏。
    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("JungleChess")
                    .font(.caption.weight(.heavy))
                    .foregroundStyle(theme.primary)
                Text("斗兽棋")
                    .font(.system(size: 34, weight: .heavy))
            }

            Spacer()

            statusPill

            Button {
                showingSettings.toggle()
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 16, weight: .semibold))
                    .frame(width: 36, height: 36)
                    .background(theme.surface, in: RoundedRectangle(cornerRadius: 9))
                    .overlay {
                        RoundedRectangle(cornerRadius: 9).stroke(theme.divider)
                    }
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("设置")
            .accessibilityHint("打开子力、棋谱和规则设置")
            .popover(isPresented: $showingSettings, arrowEdge: .bottom) {
                JungleChessSettingsPanel(viewModel: viewModel)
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
        .frame(maxWidth: .infinity)
    }

    private var statusPill: some View {
        Label(
            viewModel.statusText,
            systemImage: viewModel.status == .playing ? "pawprint" : "flag.checkered"
        )
        .font(.headline.weight(.heavy))
        .padding(.horizontal, 16)
        .frame(height: 44)
        .background(theme.surface, in: RoundedRectangle(cornerRadius: 8))
        .overlay { RoundedRectangle(cornerRadius: 8).stroke(theme.divider) }
        .accessibilityIdentifier("toybox.junglechess.status")
    }
    #endif
}

// MARK: - Board

struct JungleChessBoardView: View {
    @ObservedObject var viewModel: JungleChessViewModel

    var body: some View {
        GeometryReader { proxy in
            let cell = min(
                proxy.size.width / CGFloat(JungleBoardMetrics.cols),
                proxy.size.height / CGFloat(JungleBoardMetrics.rows)
            )
            ZStack(alignment: .topLeading) {
                ForEach(0..<JungleBoardMetrics.rows, id: \.self) { row in
                    ForEach(0..<JungleBoardMetrics.cols, id: \.self) { col in
                        cellView(row: row, col: col, cell: cell)
                            .frame(width: cell, height: cell)
                            .offset(x: cell * CGFloat(col), y: cell * CGFloat(row))
                    }
                }
            }
            .frame(
                width: cell * CGFloat(JungleBoardMetrics.cols),
                height: cell * CGFloat(JungleBoardMetrics.rows),
                alignment: .topLeading
            )
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.black.opacity(0.26), lineWidth: 2)
            }
            .shadow(color: .black.opacity(0.18), radius: 24, y: 14)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .aspectRatio(
            CGFloat(JungleBoardMetrics.cols) / CGFloat(JungleBoardMetrics.rows),
            contentMode: .fit
        )
        .accessibilityIdentifier("toybox.junglechess.board")
        .accessibilityElement(children: .contain)
    }

    private func cellView(row: Int, col: Int, cell: CGFloat) -> some View {
        let square = JungleSquare(row: row, col: col)
        let terrain = JungleChessEngine.terrain(at: square)
        return ZStack {
            cellBackground(for: terrain, cell: cell, row: row, col: col)
            highlightOverlay(row: row, col: col, cell: cell)
            if let piece = viewModel.piece(row: row, col: col) {
                pieceView(piece, cell: cell)
            }
            Rectangle().stroke(Color.black.opacity(0.09), lineWidth: 0.5)
        }
        .contentShape(Rectangle())
        .onTapGesture { viewModel.tap(row: row, col: col) }
        .accessibilityLabel(accessibilityLabel(row: row, col: col))
        .accessibilityIdentifier("toybox.junglechess.cell.\(row).\(col)")
        .accessibilityAddTraits(.isButton)
    }

    @ViewBuilder
    private func cellBackground(for terrain: JungleTerrain, cell: CGFloat, row: Int, col: Int) -> some View {
        if let artwork = JungleCellArtwork.image(for: terrain) {
            artwork
                .resizable()
                .interpolation(.high)
                .scaledToFill()
                .clipped()
                .scaleEffect(x: isFlippedHorizontally(terrain, row: row, col: col) ? -1 : 1,
                             y: isFlippedVertically(terrain, row: row, col: col) ? -1 : 1)
                .overlay(alignment: .topTrailing) {
                    if let label = terrainLabel(for: terrain) {
                        Text(label)
                            .font(.system(size: cell * 0.18, weight: .heavy))
                            .foregroundStyle(terrainLabelColor(for: terrain))
                            .padding(cell * 0.07)
                    }
                }
                .allowsHitTesting(false)
        } else {
            Rectangle().fill(fillColor(for: terrain))
            terrainDecoration(for: terrain, cell: cell)
        }
    }

    /// 水面瓦片按行列镜像出四种朝向，避免整片河流看起来是同一张贴图。
    private func isFlippedHorizontally(_ terrain: JungleTerrain, row: Int, col: Int) -> Bool {
        guard case .water = terrain else { return false }
        return (row + col) % 2 == 1
    }

    private func isFlippedVertically(_ terrain: JungleTerrain, row: Int, col: Int) -> Bool {
        guard case .water = terrain else { return false }
        return row % 2 == 1
    }

    private func terrainLabel(for terrain: JungleTerrain) -> String? {
        switch terrain {
        case .trap: "陷阱"
        case .den: "兽穴"
        case .land, .water: nil
        }
    }

    private func terrainLabelColor(for terrain: JungleTerrain) -> Color {
        switch terrain {
        case .trap: JunglePalette.trapInk
        case .den(let owner): denColor(for: owner)
        case .land, .water: .clear
        }
    }

    @ViewBuilder
    private func highlightOverlay(row: Int, col: Int, cell: CGFloat) -> some View {
        if viewModel.isLastMove(row: row, col: col) {
            Rectangle().fill(Color.yellow.opacity(0.16))
        }
        if viewModel.isSelected(row: row, col: col) {
            Rectangle()
                .fill(Color.yellow.opacity(0.35))
                .overlay { Rectangle().stroke(Color.orange, lineWidth: 2) }
        } else if viewModel.isTarget(row: row, col: col) {
            if viewModel.isCaptureTarget(row: row, col: col) {
                Circle()
                    .stroke(JunglePalette.redSide.opacity(0.85), lineWidth: max(2, cell * 0.05))
                    .frame(width: cell * 0.92, height: cell * 0.92)
            } else {
                Circle()
                    .fill(JunglePalette.targetDot.opacity(0.6))
                    .frame(width: cell * 0.24, height: cell * 0.24)
            }
        }
    }

    private func pieceView(_ piece: JunglePiece, cell: CGFloat) -> some View {
        Group {
            if let artwork = JunglePieceArtwork.image(for: piece) {
                artwork
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
            } else {
                ZStack {
                    Circle().fill(pieceGradient(for: piece.side))
                    Circle().stroke(Color.white.opacity(0.75), lineWidth: max(1, cell * 0.018))
                    Text(piece.kind.title)
                        .font(.system(size: cell * 0.42, weight: .heavy))
                        .foregroundStyle(Color.white)
                }
            }
        }
        .frame(width: cell * 0.86, height: cell * 0.86)
        .shadow(color: .black.opacity(0.25), radius: cell * 0.06, y: cell * 0.03)
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func terrainDecoration(for terrain: JungleTerrain, cell: CGFloat) -> some View {
        switch terrain {
        case .trap(_):
            Text("陷")
                .font(.system(size: cell * 0.2, weight: .heavy))
                .foregroundStyle(JunglePalette.trapInk.opacity(0.7))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(cell * 0.06)
                .allowsHitTesting(false)
        case .den(let owner):
            Image(systemName: "house.fill")
                .font(.system(size: cell * 0.3, weight: .bold))
                .foregroundStyle(denColor(for: owner).opacity(0.45))
                .allowsHitTesting(false)
        case .water:
            Image(systemName: "water.waves")
                .font(.system(size: cell * 0.24))
                .foregroundStyle(Color.white.opacity(0.35))
                .allowsHitTesting(false)
        case .land:
            EmptyView()
        }
    }

    private func fillColor(for terrain: JungleTerrain) -> Color {
        switch terrain {
        case .land: JunglePalette.land
        case .water: JunglePalette.water
        case .trap(_): JunglePalette.trap
        case .den(let owner): denColor(for: owner).opacity(0.3)
        }
    }

    private func denColor(for side: JungleSide) -> Color {
        side == .red ? JunglePalette.redSide : JunglePalette.blueSide
    }

    private func pieceGradient(for side: JungleSide) -> LinearGradient {
        let colors = side == .red
            ? [Color(red: 0.84, green: 0.33, blue: 0.26), Color(red: 0.60, green: 0.14, blue: 0.12)]
            : [Color(red: 0.30, green: 0.53, blue: 0.83), Color(red: 0.12, green: 0.28, blue: 0.56)]
        return LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom)
    }

    private func accessibilityLabel(row: Int, col: Int) -> String {
        let square = JungleSquare(row: row, col: col)
        var parts: [String] = []
        switch JungleChessEngine.terrain(at: square) {
        case .land: break
        case .water: parts.append("河界")
        case .trap(let owner): parts.append("\(owner.title)陷阱")
        case .den(let owner): parts.append("\(owner.title)兽穴")
        }
        if let piece = viewModel.piece(row: row, col: col) {
            parts.append("\(piece.side.title)\(piece.kind.title)")
        } else {
            parts.append("空地")
        }
        parts.append(square.coordinate)
        return parts.joined(separator: "，")
    }
}

// MARK: - Palette

enum JunglePalette {
    static let land = Color(red: 0.95, green: 0.90, blue: 0.77)
    static let water = Color(red: 0.56, green: 0.78, blue: 0.87)
    static let trap = Color(red: 0.93, green: 0.76, blue: 0.48)
    static let trapInk = Color(red: 0.45, green: 0.30, blue: 0.12)
    static let redSide = Color(red: 0.74, green: 0.22, blue: 0.18)
    static let blueSide = Color(red: 0.16, green: 0.36, blue: 0.66)
    static let targetDot = Color(red: 0.20, green: 0.45, blue: 0.22)
}