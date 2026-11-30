#if os(macOS)
    import SwiftUI

    /// macOS 工具栏里的连连看对局命令：新局、暂停继续、提示。
    ///
    /// 棋盘页不再保留命令栏，这些入口只在窗口工具栏出现。
    struct LinkGameToolbarCommandButton: View {
        enum Command {
            case newGame
            case playPause
            case hint
        }

        @ObservedObject var viewModel: LinkGameViewModel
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
            case .playPause: viewModel.gameState == .paused ? "继续" : "暂停"
            case .hint: "提示"
            }
        }

        private var systemImage: String {
            switch command {
            case .newGame: "arrow.clockwise"
            case .playPause: viewModel.gameState == .paused ? "play.fill" : "pause.fill"
            case .hint: "lightbulb.fill"
            }
        }

        private var hint: String {
            switch command {
            case .newGame: "开始一盘新的连连看"
            case .playPause: "暂停或继续当前对局"
            case .hint: "高亮一对可以连线的方块"
            }
        }

        private var identifier: String {
            switch command {
            case .newGame: "toybox.link.newGame"
            case .playPause: "toybox.link.playPause"
            case .hint: "toybox.link.hint"
            }
        }

        private var isEnabled: Bool {
            switch command {
            case .newGame: true
            case .playPause: viewModel.gameState == .playing || viewModel.gameState == .paused
            case .hint: viewModel.gameState == .playing
            }
        }

        private func perform() {
            switch command {
            case .newGame:
                viewModel.newGame()
            case .playPause:
                switch viewModel.gameState {
                case .playing: viewModel.pauseGame()
                case .paused: viewModel.resumeGame()
                default: break
                }
            case .hint:
                viewModel.useHint()
            }
        }
    }
#endif