import SwiftUI

/// 国际象棋主界面：棋盘与对局命令；设置收进独立入口。
///
/// macOS 只保留棋盘，新局/悔棋与设置入口都挂在窗口工具栏；
/// iOS 头部保留游戏名、状态与齿轮设置按钮，命令栏留在棋盘下方。
struct ChessView: View {
    @ObservedObject var viewModel: ChessViewModel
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
        let controlWidth: CGFloat = min(maxBoardWidth, isWide ? 460 : maxBoardWidth)
        #endif

        return VStack(spacing: spacing) {
            #if os(iOS)
            header
            ChessBoardView(viewModel: viewModel)
                .frame(width: maxBoardWidth, height: maxBoardWidth)
            commandBar
                .frame(maxWidth: controlWidth)
            #else
            // macOS 无头部与命令栏：棋盘按剩余高度自适应，新局/悔棋在窗口工具栏。
            ChessBoardView(viewModel: viewModel)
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
                Label("新局", systemImage: "play")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityLabel("新局")
            .accessibilityHint("开始一盘新的国际象棋")
            .accessibilityIdentifier("toybox.chess.newGame")

            Button {
                viewModel.undo()
            } label: {
                Label("悔棋", systemImage: "arrow.uturn.backward")
                    .frame(maxWidth: .infinity)
            }
            .disabled(!viewModel.canUndo)
            .accessibilityLabel("悔棋")
            .accessibilityHint("退回上一手棋")
            .accessibilityIdentifier("toybox.chess.undo")
        }
        .controlSize(.large)
    }
    #endif

    #if os(iOS)
    /// iOS 头部：游戏名、状态与设置入口；macOS 全部收进工具栏。
    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("ChessPod")
                    .font(.caption.weight(.heavy))
                    .foregroundStyle(Color.chessAccent)
                Text("国际象棋")
                    .font(.title.weight(.heavy))
            }

            Spacer()

            statusPill

            Button {
                showingSettings.toggle()
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 16, weight: .semibold))
                    .frame(width: 36, height: 36)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                    .overlay { RoundedRectangle(cornerRadius: 8).stroke(.black.opacity(0.12)) }
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("设置")
            .accessibilityHint("打开模式、难度、棋谱和规则设置")
            .popover(isPresented: $showingSettings, arrowEdge: .bottom) {
                ChessSettingsPanel(viewModel: viewModel)
                    .frame(
                        minWidth: 340,
                        idealWidth: 380,
                        maxWidth: 420,
                        minHeight: 440,
                        idealHeight: 600,
                        maxHeight: 720
                    )
                    .presentationCompactAdaptation(.sheet)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var statusPill: some View {
        Label(viewModel.statusText, systemImage: viewModel.status == .playing ? "scope" : "crown")
            .font(.subheadline.weight(.heavy))
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 12)
            .frame(minHeight: 44)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
            .overlay { RoundedRectangle(cornerRadius: 8).stroke(.black.opacity(0.12)) }
            .accessibilityLabel("当前棋局状态，\(viewModel.statusText)")
            .accessibilityIdentifier("toybox.chess.status")
    }
    #endif
}

private struct ChessBoardView: View {
    @ObservedObject var viewModel: ChessViewModel

    var body: some View {
        GeometryReader { proxy in
            let length = min(proxy.size.width, proxy.size.height)
            let cell = length / 8
            ZStack {
                ForEach(0..<8, id: \.self) { row in
                    ForEach(0..<8, id: \.self) { col in
                        let isLight = (row + col).isMultiple(of: 2)
                        Rectangle()
                            .fill(isLight ? Color(red: 0.88, green: 0.80, blue: 0.66) : Color(red: 0.47, green: 0.57, blue: 0.43))
                            .overlay(selectionOverlay(row: row, col: col))
                            .frame(width: cell, height: cell)
                            .position(x: CGFloat(col) * cell + cell / 2, y: CGFloat(row) * cell + cell / 2)
                            .onTapGesture { viewModel.tap(row: row, col: col) }

                        if let piece = viewModel.piece(row: row, col: col) {
                            Text(piece.symbol)
                                .font(.system(size: cell * 0.62, weight: .semibold))
                                .foregroundStyle(piece.side == .white ? .white : .black)
                                .shadow(color: .black.opacity(piece.side == .white ? 0.55 : 0.18), radius: 2, y: 1)
                                .frame(width: cell, height: cell)
                                .position(x: CGFloat(col) * cell + cell / 2, y: CGFloat(row) * cell + cell / 2)
                                .allowsHitTesting(false)
                        }
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay { RoundedRectangle(cornerRadius: 8).stroke(.black.opacity(0.24), lineWidth: 2) }
            .shadow(color: .black.opacity(0.16), radius: 28, y: 18)
            .frame(width: length, height: length)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    @ViewBuilder
    private func selectionOverlay(row: Int, col: Int) -> some View {
        if viewModel.isSelected(row: row, col: col) {
            Rectangle().fill(Color.yellow.opacity(0.42))
        } else if viewModel.isTarget(row: row, col: col) {
            Circle().fill(Color.chessAccent.opacity(0.34)).frame(width: 18, height: 18)
        }
    }
}