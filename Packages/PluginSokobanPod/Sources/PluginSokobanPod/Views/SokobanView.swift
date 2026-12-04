import LumiUI
import SwiftUI

/// 推箱子主界面：棋盘、方向键与对局命令；设置收进独立按钮。
///
/// macOS 只保留棋盘与方向键，重开/悔棋与设置入口都在窗口工具栏；
/// iOS 保留头部与棋盘下方的命令栏。
struct SokobanView: View {
    @ObservedObject var viewModel: SokobanViewModel
    @LumiTheme private var theme
    #if os(iOS)
    @State private var showingSettings = false
    #endif

    private var aspect: CGFloat {
        CGFloat(viewModel.level.columns) / CGFloat(viewModel.level.rowCount)
    }

    var body: some View {
        #if os(iOS)
        // 内容壳不代管滚动；矮屏 / 横屏时自行滚动，避免棋盘被压缩。
        GeometryReader { proxy in
            ScrollView(.vertical) {
                content(width: proxy.size.width)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .toolbar { settingsToolbarItem }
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
        let controlWidth: CGFloat = min(maxBoardWidth, 460)

        return VStack(spacing: spacing) {
            #if os(iOS)
            header
            SokobanBoardView(viewModel: viewModel)
                .frame(width: maxBoardWidth, height: maxBoardWidth / aspect)
            #else
            // macOS 无头部与命令栏：棋盘按剩余高度自适应，重开/悔棋在窗口工具栏。
            SokobanBoardView(viewModel: viewModel)
                .frame(maxWidth: maxBoardWidth, maxHeight: .infinity)
            #endif

            SokobanDirectionPad(viewModel: viewModel)
                .frame(maxWidth: controlWidth)

            #if os(iOS)
            commandBar
                .frame(maxWidth: controlWidth)
            #endif
        }
        .frame(width: min(1200, contentWidth))
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, verticalPadding)
    }

    #if os(iOS)
    /// iOS 的重开/悔棋：留在棋盘下方；macOS 已移入窗口工具栏。
    private var commandBar: some View {
        HStack(spacing: 8) {
            Button {
                viewModel.restart()
            } label: {
                Label("重开", systemImage: "arrow.counterclockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("toybox.sokoban.restart")

            Button {
                viewModel.undo()
            } label: {
                Label("悔棋", systemImage: "arrow.uturn.backward")
                    .frame(maxWidth: .infinity)
            }
            .disabled(!viewModel.canUndo)
            .accessibilityIdentifier("toybox.sokoban.undo")
        }
        .controlSize(.large)
    }
    #endif

    #if os(iOS)
    /// iOS 头部：游戏名与状态；设置入口在导航栏右上角，macOS 全部收进工具栏。
    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Sokoban")
                    .font(.caption.weight(.heavy))
                    .foregroundStyle(theme.primary)
                Text("推箱子")
                    .font(.system(size: 34, weight: .heavy))
            }

            Spacer()

            statusPill
        }
        .frame(maxWidth: .infinity)
    }

    /// iOS 导航栏右上角的设置入口，popover 锚定按钮，紧凑宽度降级为 sheet。
    @ToolbarContentBuilder
    private var settingsToolbarItem: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                showingSettings.toggle()
            } label: {
                Image(systemName: "slider.horizontal.3")
            }
            .accessibilityLabel("设置")
            .accessibilityHint("打开关卡、进度和规则设置")
            .popover(isPresented: $showingSettings, arrowEdge: .bottom) {
                SokobanSettingsPanel(viewModel: viewModel)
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
    }

    private var statusPill: some View {
        Label(
            viewModel.statusText,
            systemImage: viewModel.isSolved ? "checkmark.seal.fill" : "shippingbox.fill"
        )
        .font(.headline.weight(.heavy))
        .foregroundStyle(viewModel.isSolved ? theme.success : theme.textPrimary)
        .padding(.horizontal, 16)
        .frame(height: 44)
        .background(theme.surface, in: RoundedRectangle(cornerRadius: 8))
        .overlay { RoundedRectangle(cornerRadius: 8).stroke(theme.divider) }
        .accessibilityIdentifier("toybox.sokoban.status")
    }
    #endif
}