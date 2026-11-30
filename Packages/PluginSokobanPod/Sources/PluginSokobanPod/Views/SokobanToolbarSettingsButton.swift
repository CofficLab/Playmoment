#if os(macOS)
import LumiUI
import SwiftUI

/// macOS 工具栏里的推箱子设置入口：popover 锚定工具栏按钮，主界面只留棋盘与方向键。
struct SokobanToolbarSettingsButton: View {
    @ObservedObject var viewModel: SokobanViewModel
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
        .accessibilityHint("打开关卡、进度和规则设置")
        .popover(isPresented: $showingSettings, arrowEdge: .top) {
            SokobanSettingsPanel(viewModel: viewModel)
                .frame(
                    minWidth: 320,
                    idealWidth: 360,
                    maxWidth: 400,
                    minHeight: 420,
                    idealHeight: 560,
                    maxHeight: 680
                )
        }
    }
}
#endif