#if os(macOS)
import SwiftUI

/// macOS 工具栏里的找不同设置入口：按钮放在窗口工具栏右侧，
/// popover 直接锚定按钮，不再占用画面页头部。
struct SpotDifferenceToolbarSettingsButton: View {
    @ObservedObject var viewModel: SpotDifferenceViewModel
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
        .accessibilityHint("打开难度、成绩和规则设置")
        .popover(isPresented: $showingSettings, arrowEdge: .top) {
            SpotDifferenceSettingsPanel(viewModel: viewModel)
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