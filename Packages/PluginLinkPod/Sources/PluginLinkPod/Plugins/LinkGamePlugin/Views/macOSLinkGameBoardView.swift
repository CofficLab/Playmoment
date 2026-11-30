import SwiftUI

#if os(macOS)
/// macOS 版本的游戏面板视图，支持泛型叠加层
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
            Color(NSColor.underPageBackgroundColor)

            if viewModel.grid.isEmpty {
                Text("点「新局」开始，可在设置里调整难度")
                    .foregroundColor(.secondary)
            } else {
                GeometryReader { geometry in
                    let rows = viewModel.grid.count
                    let cols = viewModel.grid[0].count
                    let tileSize = min(geometry.size.width / CGFloat(cols), geometry.size.height / CGFloat(rows))
                    let boardWidth = tileSize * CGFloat(cols)
                    let boardHeight = tileSize * CGFloat(rows)

                    ZStack {
                        // 游戏网格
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

                        // 连接路径
                        if let path = viewModel.connectingPath {
                            LinkGamePathView(path: path, tileSize: tileSize)
                                .transition(.opacity)
                        }

                        // 提示路径
                        if let path = viewModel.hintPath {
                            LinkGamePathView(path: path, tileSize: tileSize, color: .yellow)
                                .transition(.opacity)
                        }
                    }
                    .frame(width: boardWidth, height: boardHeight)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                    .overlay(gameOverOverlay)
                }
                .padding()
            }
        }
        .clipped()
    }
}
#endif
