import LumiUI
import SwiftUI

/// 五子棋主界面：棋盘与对局命令；设置收进独立按钮。
///
/// macOS 只保留棋盘，新局/悔棋与设置都在窗口工具栏；iOS 保留头部与棋盘下方的命令栏。
struct GomokuMainView: View {
    @ObservedObject var viewModel: GomokuViewModel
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
        let maxBoardWidth: CGFloat = isWide ? min(760, contentWidth) : min(620, contentWidth)
        #if os(iOS)
        let controlWidth: CGFloat = min(maxBoardWidth, isWide ? 520 : maxBoardWidth)
        #endif

        return VStack(spacing: spacing) {
            #if os(iOS)
            header
            GomokuBoardView(viewModel: viewModel)
                .frame(width: maxBoardWidth, height: maxBoardWidth)
            commandBar
                .frame(maxWidth: controlWidth)
            #else
            // macOS 无头部与命令栏：棋盘按剩余高度自适应，新局/悔棋在窗口工具栏。
            GomokuBoardView(viewModel: viewModel)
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
            .accessibilityIdentifier("toybox.gomoku.newGame")

            Button {
                viewModel.undo()
            } label: {
                Label("悔棋", systemImage: "arrow.uturn.backward")
                    .frame(maxWidth: .infinity)
            }
            .disabled(!viewModel.canUndo)
            .accessibilityIdentifier("toybox.gomoku.undo")
        }
        .controlSize(.large)
    }
    #endif

    #if os(iOS)
    /// iOS 头部：游戏名、状态与设置入口；macOS 全部收进工具栏。
    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            Text("五子棋")
                .font(.system(size: 34, weight: .heavy))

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
            .accessibilityHint("打开模式、电脑强度、棋谱和规则设置")
            .popover(isPresented: $showingSettings, arrowEdge: .bottom) {
                GomokuSettingsPanel(viewModel: viewModel)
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
            systemImage: viewModel.status == .playing ? "circle.grid.cross.fill" : "crown.fill"
        )
        .font(.headline.weight(.heavy))
        .foregroundStyle(theme.textPrimary)
        .padding(.horizontal, 16)
        .frame(height: 44)
        .background(theme.surface, in: RoundedRectangle(cornerRadius: 8))
        .overlay { RoundedRectangle(cornerRadius: 8).stroke(theme.divider) }
        .accessibilityIdentifier("toybox.gomoku.status")
    }
    #endif
}