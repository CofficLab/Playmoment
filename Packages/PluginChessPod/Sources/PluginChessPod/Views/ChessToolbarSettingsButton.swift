#if os(macOS)
import SwiftUI

/// macOS 工具栏里的国际象棋设置入口：popover 锚定工具栏按钮，
/// 内容区只保留棋盘与对局命令。
struct ChessToolbarSettingsButton: View {
    @ObservedObject var viewModel: ChessViewModel
    @State private var showingSettings = false

    var body: some View {
        Button {
            showingSettings.toggle()
        } label: {
            Image(systemName: "slider.horizontal.3")
                .font(.system(size: 14, weight: .semibold))
                .frame(width: 28, height: 28)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help("设置")
        .accessibilityLabel("设置")
        .accessibilityHint("打开模式、难度、棋谱和规则设置")
        .popover(isPresented: $showingSettings, arrowEdge: .top) {
            ChessSettingsPanel(viewModel: viewModel)
                .frame(
                    minWidth: 340,
                    idealWidth: 380,
                    maxWidth: 420,
                    minHeight: 440,
                    idealHeight: 600,
                    maxHeight: 720
                )
        }
    }
}
#endif