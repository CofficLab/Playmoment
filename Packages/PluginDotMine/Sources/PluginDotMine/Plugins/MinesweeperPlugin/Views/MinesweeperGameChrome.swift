import SwiftUI

/// 对局状态条：剩余小旗、安全泡泡与用时，棋盘上方的一条紧凑信息。
struct MinesweeperStatusStrip: View {
    @ObservedObject var viewModel: MinesweeperViewModel
    @AppStorage("dotmine.lowReadingMode") private var lowReadingMode = false

    var body: some View {
        HStack(spacing: 16) {
            counter(
                icon: "flag.fill",
                value: "\(viewModel.minesRemaining)",
                color: MinesweeperStyle.flag,
                label: "还可以插 \(viewModel.minesRemaining) 面小旗"
            )
            counter(
                icon: "shield.lefthalf.filled",
                value: "\(viewModel.safetyBubblesRemaining)",
                color: Color(red: 0.24, green: 0.48, blue: 0.95),
                label: "还剩 \(viewModel.safetyBubblesRemaining) 个安全泡泡"
            )
            counter(
                icon: "clock",
                value: String(format: "%03d", viewModel.timeElapsed),
                color: MinesweeperStyle.ink,
                label: "已用 \(viewModel.timeElapsed) 秒"
            )

            Spacer(minLength: 0)

            Text(lowReadingMode ? viewModel.gameState.shortChildMessage : viewModel.gameState.childMessage)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .font(.subheadline.weight(.bold))
        .padding(.horizontal, 14)
        .frame(minHeight: 38)
        .background(Color.white.opacity(0.62), in: Capsule())
        .overlay {
            Capsule().stroke(MinesweeperStyle.panelStroke, lineWidth: 1.5)
        }
    }

    private func counter(icon: String, value: String, color: Color, label: String) -> some View {
        Label(value, systemImage: icon)
            .foregroundStyle(color)
            .monospacedDigit()
            .accessibilityLabel(label)
    }
}

#if os(iOS)
/// 对局命令条（iOS）：重新开始 / 插旗 / 提示 / 复盘留在棋盘下方；
/// macOS 已把这些命令移入窗口工具栏。
struct MinesweeperCommandBar: View {
    @ObservedObject var viewModel: MinesweeperViewModel
    @State private var isShowingResetConfirmation = false

    var body: some View {
        iosBar
            .alert("重新开始这片草地？", isPresented: $isShowingResetConfirmation) {
                Button("继续这一局", role: .cancel) {}
                Button("重新开始") {
                    viewModel.resetGame()
                }
            } message: {
                Text("现在的草地会清空，孩子可以从第一步重新寻宝。")
            }
    }

    private var iosBar: some View {
        HStack(spacing: 14) {
            circularButton(
                icon: gameStateIcon,
                color: Color(red: 0.98, green: 0.62, blue: 0.20),
                label: "重新开始",
                hint: "会先确认，再清空当前草地",
                action: requestReset
            )

            circularButton(
                icon: viewModel.isFlagModeEnabled ? "flag.fill" : "flag",
                color: viewModel.isFlagModeEnabled
                    ? MinesweeperStyle.flag
                    : Color(red: 0.55, green: 0.60, blue: 0.68),
                label: viewModel.isFlagModeEnabled ? "关闭插旗模式" : "打开插旗模式",
                hint: "打开后轻点方块直接插旗或取消小旗，不用长按"
            ) {
                viewModel.isFlagModeEnabled.toggle()
            }

            circularButton(
                icon: "lightbulb.fill",
                color: Color(red: 0.32, green: 0.62, blue: 0.95),
                label: "提示一下",
                hint: "给出一个可以确定的观察线索",
                action: viewModel.requestHint
            )

            circularButton(
                icon: "eye.fill",
                color: Color(red: 0.24, green: 0.62, blue: 0.48),
                label: "再看一次数字朋友",
                hint: "复盘已经打开的数字和小旗",
                action: viewModel.reviewNumberFriends
            )
        }
        .frame(maxWidth: .infinity)
    }

    private func circularButton(
        icon: String,
        color: Color,
        label: String,
        hint: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.title3.weight(.bold))
                .foregroundStyle(.white)
                .frame(
                    width: MinesweeperStyle.minimumTouchTarget,
                    height: MinesweeperStyle.minimumTouchTarget
                )
                .background(color, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityHint(hint)
    }

    // MARK: - Helpers

    private func requestReset() {
        if viewModel.gameState == .notStarted {
            viewModel.resetGame()
        } else {
            isShowingResetConfirmation = true
        }
    }

    private var gameStateIcon: String {
        switch viewModel.gameState {
        case .playing: return "arrow.clockwise"
        case .won: return "party.popper.fill"
        case .lost: return "heart.fill"
        case .notStarted: return "play.fill"
        }
    }
}
#endif

/// 提示卡片：展示「提示一下」给出的观察线索与原因。
struct MinesweeperHintCard: View {
    let hint: MinesweeperHint

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(hint.message, systemImage: hintIcon)
                .font(.footnote.weight(.semibold))

            if !hint.explanationSteps.isEmpty {
                VStack(alignment: .leading, spacing: 3) {
                    Text("为什么这里安全")
                        .font(.caption.weight(.heavy))
                    ForEach(hint.explanationSteps, id: \.self) { step in
                        Text("• \(step)")
                            .font(.caption)
                    }
                }
                .foregroundStyle(.secondary)
            }
        }
        .foregroundStyle(MinesweeperStyle.ink)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.88), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: Color.black.opacity(0.08), radius: 8, y: 4)
        .accessibilityLabel("提示：\(hint.message)。原因：\(hint.explanationSteps.joined(separator: "。"))")
    }

    private var hintIcon: String {
        switch hint.action {
        case .openSafeTile: return "hand.tap.fill"
        case .placeFlag: return "flag.fill"
        case .observeMore: return "eye.fill"
        case .startGame: return "play.fill"
        }
    }
}