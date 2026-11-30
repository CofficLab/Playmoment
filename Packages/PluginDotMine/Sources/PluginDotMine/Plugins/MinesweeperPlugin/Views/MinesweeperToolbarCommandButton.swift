#if os(macOS)
import SwiftUI

/// macOS 工具栏里的泡泡矿场对局命令：重新开始、提示一下、再看一次数字朋友。
///
/// 棋盘页不再保留命令栏，这些入口只在窗口工具栏出现；重新开始前仍会确认。
struct MinesweeperToolbarCommandButton: View {
    enum Command {
        case restart
        case hint
        case review
    }

    @ObservedObject var viewModel: MinesweeperViewModel
    let command: Command
    @State private var isShowingResetConfirmation = false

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
        .alert("重新开始这片草地？", isPresented: $isShowingResetConfirmation) {
            Button("继续这一局", role: .cancel) {}
            Button("重新开始") {
                viewModel.resetGame()
            }
        } message: {
            Text("现在的草地会清空，孩子可以从第一步重新寻宝。")
        }
    }

    private var title: String {
        switch command {
        case .restart: "重新开始"
        case .hint: "提示一下"
        case .review: "再看一次数字朋友"
        }
    }

    private var systemImage: String {
        switch command {
        case .restart:
            switch viewModel.gameState {
            case .playing: "arrow.clockwise"
            case .won: "party.popper.fill"
            case .lost: "heart.fill"
            case .notStarted: "play.fill"
            }
        case .hint: "lightbulb.fill"
        case .review: "eye.fill"
        }
    }

    private var hint: String {
        switch command {
        case .restart: "会先确认，再清空当前草地"
        case .hint: "给出一个可以确定的观察线索"
        case .review: "复盘已经打开的数字和小旗"
        }
    }

    private var identifier: String {
        switch command {
        case .restart: "toybox.dotmine.restart"
        case .hint: "toybox.dotmine.hint"
        case .review: "toybox.dotmine.review"
        }
    }

    private func perform() {
        switch command {
        case .restart:
            if viewModel.gameState == .notStarted {
                viewModel.resetGame()
            } else {
                isShowingResetConfirmation = true
            }
        case .hint:
            viewModel.requestHint()
        case .review:
            viewModel.reviewNumberFriends()
        }
    }
}
#endif