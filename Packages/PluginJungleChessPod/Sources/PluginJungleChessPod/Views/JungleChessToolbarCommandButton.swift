#if os(macOS)
import SwiftUI

/// macOS 工具栏里的斗兽棋对局命令：新局、悔棋。
///
/// 棋盘页不再保留命令栏，这两个入口只在窗口工具栏出现。
struct JungleChessToolbarCommandButton: View {
    enum Command {
        case newGame
        case undo
    }

    @ObservedObject var viewModel: JungleChessViewModel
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
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.4)
        .accessibilityLabel(title)
        .accessibilityHint(hint)
        .accessibilityIdentifier(identifier)
    }

    private var title: String {
        switch command {
        case .newGame: "新局"
        case .undo: "悔棋"
        }
    }

    private var systemImage: String {
        switch command {
        case .newGame: "arrow.counterclockwise"
        case .undo: "arrow.uturn.backward"
        }
    }

    private var hint: String {
        switch command {
        case .newGame: "开始一盘新的斗兽棋"
        case .undo: "退回上一手棋"
        }
    }

    private var identifier: String {
        switch command {
        case .newGame: "toybox.junglechess.newGame"
        case .undo: "toybox.junglechess.undo"
        }
    }

    private var isEnabled: Bool {
        switch command {
        case .newGame: true
        case .undo: viewModel.canUndo
        }
    }

    private func perform() {
        switch command {
        case .newGame: viewModel.newGame()
        case .undo: viewModel.undo()
        }
    }
}
#endif