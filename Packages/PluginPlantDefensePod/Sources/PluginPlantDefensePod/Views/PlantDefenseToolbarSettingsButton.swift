#if os(macOS)
import SwiftUI

/// macOS 工具栏里的植物防线设置入口：popover 锚定工具栏按钮，
/// 主界面只留草坪、植物栏与对局命令。
struct PlantDefenseToolbarSettingsButton: View {
    @ObservedObject var viewModel: PlantDefenseViewModel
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
        .accessibilityHint("打开难度、战场信息和规则设置")
        .popover(isPresented: $showingSettings, arrowEdge: .top) {
            PlantDefenseSettingsPanel(viewModel: viewModel)
                .frame(
                    minWidth: 320,
                    idealWidth: 360,
                    maxWidth: 400,
                    minHeight: 380,
                    idealHeight: 520,
                    maxHeight: 640
                )
        }
    }
}
#endif