import SwiftUI

#if os(iOS)
/// 游戏面板视图，负责渲染网格、连接路径及叠加层
struct LinkGameBoardView<Overlay: View>: View {
    @ObservedObject var viewModel: LinkGameViewModel
    let gameOverOverlay: Overlay

    /// 初始化游戏面板
    /// - Parameters:
    ///   - viewModel: 游戏逻辑模型
    ///   - gameOverOverlay: 游戏结束时显示的叠加视图
    init(viewModel: LinkGameViewModel, @ViewBuilder gameOverOverlay: () -> Overlay) {
        self.viewModel = viewModel
        self.gameOverOverlay = gameOverOverlay()
    }

    var body: some View {
        ZStack {
            Color(.secondarySystemBackground)
                .ignoresSafeArea(edges: .bottom)

            if viewModel.grid.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "gamecontroller")
                        .font(.system(size: 60))
                        .foregroundColor(.secondary)
                    Text("点「新游戏」开始")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
            } else {
                GeometryReader { geometry in
                    let rows = viewModel.grid.count
                    let cols = viewModel.grid[0].count
                    let padding: CGFloat = 10
                    let availableWidth = geometry.size.width - (padding * 2)
                    let availableHeight = geometry.size.height - (padding * 2)
                    // 双向适配：同时受宽度与高度约束，优先让整块棋盘放进可用区域；
                    // 26pt 格子下限在小屏上放不下时再退化为双向滚动（内容壳不再包裹滚动）。
                    let fittedSize = min(availableWidth / CGFloat(cols), availableHeight / CGFloat(rows))
                    let tileSize = max(26, min(64, fittedSize))
                    let boardWidth = tileSize * CGFloat(cols)
                    let boardHeight = tileSize * CGFloat(rows)
                    let boardContent = ZStack {
                        VStack(spacing: 0) {
                            ForEach(0 ..< rows, id: \.self) { r in
                                HStack(spacing: 0) {
                                    ForEach(0 ..< cols, id: \.self) { c in
                                        LinkGameTileView(tile: viewModel.grid[r][c], size: tileSize) {
                                            viewModel.selectTile(at: GridPoint(r: r, c: c))
                                        }
                                    }
                                }
                            }
                        }

                        if let path = viewModel.connectingPath {
                            LinkGamePathView(path: path, tileSize: tileSize)
                                .transition(.opacity)
                        }

                        if let path = viewModel.hintPath {
                            LinkGamePathView(path: path, tileSize: tileSize, color: .yellow)
                                .transition(.opacity)
                        }
                    }
                    .frame(width: boardWidth, height: boardHeight)
                    .overlay(gameOverOverlay)

                    if boardHeight <= availableHeight + 0.5 {
                        // 棋盘完整放得下：直接渲染，不滚动。
                        boardContent
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .padding(padding)
                    } else {
                        // 26pt 下限仍放不下时（小屏）双向滚动，保证底行格子也能点。
                        ScrollView([.horizontal, .vertical], showsIndicators: false) {
                            boardContent
                                .frame(
                                    minWidth: geometry.size.width,
                                    minHeight: geometry.size.height
                                )
                        }
                        .scrollBounceBehavior(.basedOnSize)
                    }
                }
            }
        }
    }
}

struct LinkGameBoardView_Previews: PreviewProvider {
    static var previews: some View {
        LinkGameBoardView(viewModel: LinkGameViewModel()) {
            Color.clear // 使用 Color.clear 替代 EmptyView 以获得更好的预览效果
        }
        .previewLayout(.sizeThatFits)
    }
}
#endif
