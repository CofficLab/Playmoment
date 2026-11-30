#if os(macOS)
import SwiftUI

/// macOS 工具栏里的贪吃蛇设置入口：popover 锚定按钮，
/// 主界面只保留棋盘、方向键与对局命令条。
struct SnakeKidsToolbarSettingsButton: View {
    @ObservedObject var viewModel: SnakeKidsViewModel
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
        .accessibilityHint("打开玩法、速度、贴纸图鉴和声音设置")
        .popover(isPresented: $showingSettings, arrowEdge: .top) {
            SnakeKidsSettingsPanel(viewModel: viewModel)
                .frame(
                    minWidth: 340,
                    idealWidth: 380,
                    maxWidth: 420,
                    minHeight: 440,
                    idealHeight: 620,
                    maxHeight: 720
                )
        }
    }
}
#endif