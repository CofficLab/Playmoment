#if os(macOS)
import SwiftUI

/// macOS 工具栏里的中国象棋对局命令：新局、提示、复盘、悔棋。
///
/// 棋盘页不再保留命令栏，这些入口只在窗口工具栏出现。
struct XiangqiToolbarCommandButton: View {
    enum Command {
        case newGame
        case hint
        case review
        case undo
    }

    @ObservedObject var viewModel: XiangqiViewModel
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
        case .hint: "提示"
        case .review: "复盘"
        case .undo: "悔棋"
        }
    }

    private var systemImage: String {
        switch command {
        case .newGame: "play"
        case .hint: "lightbulb.fill"
        case .review: "arrow.counterclockwise.circle.fill"
        case .undo: "arrow.uturn.backward"
        }
    }

    private var hint: String {
        switch command {
        case .newGame: "开始一盘新的象棋"
        case .hint: "给当前走棋方一个温和提示"
        case .review: "高亮并讲解最后一步"
        case .undo: "退回上一手棋"
        }
    }

    private var identifier: String {
        switch command {
        case .newGame: "toybox.xiangqi.newGame"
        case .hint: "toybox.xiangqi.hint"
        case .review: "toybox.xiangqi.review"
        case .undo: "toybox.xiangqi.undo"
        }
    }

    private var isEnabled: Bool {
        switch command {
        case .newGame: true
        case .hint: viewModel.canShowHint
        case .review: viewModel.canReview
        case .undo: viewModel.canUndo
        }
    }

    private func perform() {
        switch command {
        case .newGame: viewModel.requestNewGame()
        case .hint: viewModel.showHint()
        case .review: viewModel.reviewLastMove()
        case .undo: viewModel.undo()
        }
    }
}
#endif