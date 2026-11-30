#if os(macOS)
import LumiUI
import SwiftUI

/// macOS 工具栏里的猜图形颜色设置入口：滑块按钮放在窗口工具栏右侧，
/// popover 直接锚定按钮，主界面只留题卡与本轮操作。
struct GuessShapeColorToolbarSettingsButton: View {
    @ObservedObject var viewModel: GuessShapeColorViewModel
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
        .accessibilityHint("打开玩法、答案、成绩和规则设置")
        .popover(isPresented: $showingSettings, arrowEdge: .top) {
            GuessShapeColorSettingsPanel(viewModel: viewModel)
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