#if os(macOS)
import SwiftUI

/// macOS 工具栏里的情绪配对命令：新一轮。
///
/// 配对板页不再保留命令栏，这个入口只在窗口工具栏出现。
struct EmotionMatchToolbarCommandButton: View {
    @ObservedObject var viewModel: EmotionMatchViewModel

    var body: some View {
        Button {
            viewModel.newRound()
        } label: {
            Label("新一轮", systemImage: "arrow.clockwise")
                .font(.system(size: 12, weight: .semibold))
                .padding(.horizontal, 6)
                .frame(height: 28)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("新一轮")
        .accessibilityHint("重新抽取一轮表情与场景")
        .accessibilityIdentifier("toybox.emotionmatch.newRound")
    }
}
#endif