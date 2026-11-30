#if os(macOS)
import SwiftUI

/// macOS 工具栏里的情绪配对设置入口：popover 锚定工具栏按钮，主界面只留配对板与命令栏。
struct EmotionMatchToolbarSettingsButton: View {
    @ObservedObject var viewModel: EmotionMatchViewModel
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
        .accessibilityHint("打开玩法说明和成绩设置")
        .popover(isPresented: $showingSettings, arrowEdge: .top) {
            EmotionMatchSettingsPanel(viewModel: viewModel)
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