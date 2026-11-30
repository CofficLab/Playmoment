#if os(macOS)
import SwiftUI

/// macOS 工具栏里的呼噜星球设置入口：滑块图标放在窗口工具栏右侧，
/// popover 直接锚定按钮，不再占用地图页头部。
struct HuluPlanetToolbarSettingsButton: View {
    @ObservedObject var viewModel: HuluPlanetViewModel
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
        .accessibilityHint("打开剧情、存档、建造、任务和声音设置")
        .popover(isPresented: $showingSettings, arrowEdge: .top) {
            HuluPlanetSettingsPanel(viewModel: viewModel)
                .frame(
                    minWidth: 360,
                    idealWidth: 400,
                    maxWidth: 460,
                    minHeight: 500,
                    idealHeight: 680,
                    maxHeight: 780
                )
        }
    }
}
#endif