#if os(macOS)
import LumiUI
import SwiftUI

/// macOS 工具栏里的五子棋设置入口：设置按钮放在窗口工具栏右侧，
/// popover 直接锚定按钮，不再占用棋盘页头部。
struct GomokuToolbarSettingsButton: View {
    @ObservedObject var viewModel: GomokuViewModel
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
        .accessibilityHint("打开模式、电脑强度、棋谱和规则设置")
        .popover(isPresented: $showingSettings, arrowEdge: .top) {
            GomokuSettingsPanel(viewModel: viewModel)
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