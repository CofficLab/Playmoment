#if os(macOS)
import SwiftUI

/// macOS 工具栏里的找不同对局命令：提示、暂停/继续、新关卡。
///
/// 画面下方不再保留命令栏，这三个入口只在窗口工具栏出现。
struct SpotDifferenceToolbarCommandButton: View {
    enum Command {
        case hint
        case pause
        case newLevel
    }

    @ObservedObject var viewModel: SpotDifferenceViewModel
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
        case .hint: "提示一下"
        case .pause: viewModel.isRunning ? "暂停" : "继续"
        case .newLevel: "新关卡"
        }
    }

    private var systemImage: String {
        switch command {
        case .hint: "lightbulb.fill"
        case .pause: viewModel.isRunning ? "pause.fill" : "play.fill"
        case .newLevel: "arrow.clockwise"
        }
    }

    private var hint: String {
        switch command {
        case .hint: "圈出下一处还没找到的差异"
        case .pause: "控制对局计时与操作"
        case .newLevel: "开始一关新的找不同"
        }
    }

    private var identifier: String {
        switch command {
        case .hint: "toybox.spotdifference.hint"
        case .pause: "toybox.spotdifference.pause"
        case .newLevel: "toybox.spotdifference.newLevel"
        }
    }

    private func perform() {
        switch command {
        case .hint: viewModel.useHint()
        case .pause: viewModel.pauseOrResume()
        case .newLevel: viewModel.startLevel()
        }
    }
}
#endif