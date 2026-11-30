#if os(macOS)
import SwiftUI

/// macOS 工具栏里的华容道对局命令：重开、悔棋。
///
/// 棋盘页不再保留命令栏，这两个入口只在窗口工具栏出现。
struct KlotskiToolbarCommandButton: View {
    enum Command {
        case restart
        case undo
    }

    @ObservedObject var viewModel: KlotskiViewModel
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
        case .restart: "重开"
        case .undo: "悔棋"
        }
    }

    private var systemImage: String {
        switch command {
        case .restart: "arrow.counterclockwise"
        case .undo: "arrow.uturn.backward"
        }
    }

    private var hint: String {
        switch command {
        case .restart: "回到当前关卡的初始局面"
        case .undo: "退回上一步"
        }
    }

    private var identifier: String {
        switch command {
        case .restart: "toybox.klotski.restart"
        case .undo: "toybox.klotski.undo"
        }
    }

    private var isEnabled: Bool {
        switch command {
        case .restart: true
        case .undo: viewModel.canUndo
        }
    }

    private func perform() {
        switch command {
        case .restart: viewModel.restart()
        case .undo: viewModel.undo()
        }
    }
}
#endif