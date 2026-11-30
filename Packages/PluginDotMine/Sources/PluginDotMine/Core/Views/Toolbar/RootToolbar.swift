import LumiUI
import SwiftUI

struct RootToolbar: ToolbarContent {
    @EnvironmentObject var p: PluginProvider

    var body: some ToolbarContent {
        let buttons = p.getToolBarButtons()

        ToolbarItemGroup(placement: .automatic) {
            Spacer()

            if !buttons.isEmpty {
                ForEach(buttons, id: \.id) { item in
                    item.view
                }
            }
        }
    }
}

// MARK: - Preview

#Preview("App") {
    ContentLayout()
        .hideTabPicker()
        .inRootView()
        .withDebugBar()
}
