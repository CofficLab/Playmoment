#if os(macOS)
import SwiftUI

/// macOS 工具栏里的贪吃蛇对局命令：开始/暂停、重来。
///
/// 棋盘页不再保留命令栏，这两个入口只在窗口工具栏出现；方向键仍在棋盘下方。
struct SnakeKidsToolbarCommandButton: View {
    enum Command {
        case startPause
        case newGame
    }

    @ObservedObject var viewModel: SnakeKidsViewModel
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
        .accessibilityLabel(accessibilityTitle)
        .accessibilityHint(hint)
        .accessibilityIdentifier(identifier)
    }

    private var title: String {
        switch command {
        case .startPause: viewModel.isRunning ? "暂停" : "开始"
        case .newGame: "重来"
        }
    }

    private var accessibilityTitle: String {
        switch command {
        case .startPause: viewModel.isRunning ? "暂停游戏" : "开始游戏"
        case .newGame: "重来"
        }
    }

    private var systemImage: String {
        switch command {
        case .startPause: viewModel.isRunning ? "pause.fill" : "play.fill"
        case .newGame: "arrow.clockwise"
        }
    }

    private var hint: String {
        switch command {
        case .startPause: "控制彩虹小蛇是否移动"
        case .newGame: "重新开始当前玩法"
        }
    }

    private var identifier: String {
        switch command {
        case .startPause: "toybox.snake.startPause"
        case .newGame: "toybox.snake.newGame"
        }
    }

    private func perform() {
        switch command {
        case .startPause: viewModel.pauseOrResume()
        case .newGame: viewModel.newGame()
        }
    }
}
#endif