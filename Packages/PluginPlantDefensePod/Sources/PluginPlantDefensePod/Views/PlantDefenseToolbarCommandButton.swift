#if os(macOS)
import SwiftUI

/// macOS 工具栏里的植物保卫战对局命令：开始/重开、暂停/继续。
///
/// 草坪页不再保留命令栏，植物栏仍留在下方，这两个入口只在窗口工具栏出现。
struct PlantDefenseToolbarCommandButton: View {
    enum Command {
        case newGame
        case pause
    }

    @ObservedObject var viewModel: PlantDefenseViewModel
    let command: Command

    var body: some View {
        Button(action: perform) {
            Label(title, systemImage: systemImage)
                .font(.system(size: 12, weight: .semibold))
                .padding(.horizontal, 6)
                .frame(height: 28)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityHint(hint)
        .accessibilityIdentifier(identifier)
    }

    private var title: String {
        switch command {
        case .newGame: viewModel.canStart ? "开始" : "重开"
        case .pause: viewModel.status == .playing ? "暂停" : "继续"
        }
    }

    private var systemImage: String {
        switch command {
        case .newGame: "play.fill"
        case .pause: viewModel.status == .playing ? "pause.fill" : "playpause.fill"
        }
    }

    private var hint: String {
        switch command {
        case .newGame: "开始或重新开始一局植物防线"
        case .pause: "暂停或继续当前对局"
        }
    }

    private var identifier: String {
        switch command {
        case .newGame: "toybox.plantdefense.newGame"
        case .pause: "toybox.plantdefense.pause"
        }
    }

    private func perform() {
        switch command {
        case .newGame: viewModel.newGame()
        case .pause: viewModel.pauseOrResume()
        }
    }
}
#endif