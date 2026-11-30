#if os(macOS)
import LumiUI
import SwiftUI

/// macOS 工具栏里的象棋设置入口：齿轮放在窗口工具栏右侧，
/// popover 直接锚定按钮，不再占用棋盘页头部。
struct XiangqiToolbarSettingsButton: View {
    @ObservedObject var viewModel: XiangqiViewModel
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
        .accessibilityHint("打开玩法、难度、声音、课堂和成长记录设置")
        .popover(isPresented: $showingSettings, arrowEdge: .top) {
            XiangqiSettingsPanel(viewModel: viewModel)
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