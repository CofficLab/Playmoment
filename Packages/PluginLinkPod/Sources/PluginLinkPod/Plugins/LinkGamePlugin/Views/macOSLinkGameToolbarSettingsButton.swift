#if os(macOS)
    import SwiftUI

    /// macOS 工具栏里的连连看设置入口：滑块图标放在窗口工具栏右侧，
    /// popover 直接锚定按钮，不再占用棋盘页正文。
    struct LinkGameToolbarSettingsButton: View {
        @ObservedObject var viewModel: LinkGameViewModel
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
            .accessibilityHint("打开难度、规则和对局进度设置")
            .popover(isPresented: $showingSettings, arrowEdge: .top) {
                LinkGameSettingsPanel(viewModel: viewModel)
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