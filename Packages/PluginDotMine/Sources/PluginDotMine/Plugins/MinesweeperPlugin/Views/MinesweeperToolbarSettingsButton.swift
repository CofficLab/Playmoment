#if os(macOS)
import SwiftUI

/// macOS 工具栏里的挖雷设置入口：齿轮放在窗口工具栏右侧，
/// popover 直接锚定按钮，主界面只留棋盘、地图条和对局命令。
struct MinesweeperToolbarSettingsButton: View {
    @ObservedObject var viewModel: MinesweeperViewModel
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
        .accessibilityHint("打开难度、声音、提示和战绩设置")
        .popover(isPresented: $showingSettings, arrowEdge: .top) {
            MinesweeperSettingsPanel(viewModel: viewModel)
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