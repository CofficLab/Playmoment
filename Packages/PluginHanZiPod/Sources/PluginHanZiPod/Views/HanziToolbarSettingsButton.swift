#if os(macOS)
import SwiftUI

/// macOS 工具栏里的识字设置入口：滑块图标放在窗口工具栏右侧，
/// popover 直接锚定按钮，不再占用学习页头部。
struct HanziToolbarSettingsButton: View {
    @ObservedObject var viewModel: HanZiPodViewModel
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
        .accessibilityHint("打开今日识字、陪学提示和学习数据")
        .popover(isPresented: $showingSettings, arrowEdge: .top) {
            HanziSettingsPanel(viewModel: viewModel)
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