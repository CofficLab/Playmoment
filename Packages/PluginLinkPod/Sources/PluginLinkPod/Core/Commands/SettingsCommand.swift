#if os(macOS)
import SwiftUI

struct SettingsCommand: Commands {
    @Environment(\.openWindow) private var openWindow

    var body: some Commands {
        CommandGroup(replacing: .appSettings) {
            Button("设置...") {
                openWindow(id: AppConfig.settingsWindowID)
            }
            .keyboardShortcut(",", modifiers: .command)
        }
    }
}
#endif
