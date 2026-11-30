import LumiUI
import SwiftUI

/// 方向键：逐格移动玩家，贴近箱子时顺势推动。
struct SokobanDirectionPad: View {
    @ObservedObject var viewModel: SokobanViewModel
    @LumiTheme private var theme

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Label("移动", systemImage: "dpad.fill")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(theme.textSecondary)
                Spacer()
                Text(viewModel.player.positionTitle)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.textSecondary)
                    .accessibilityLabel("玩家位置 \(viewModel.player.positionTitle)")
                    .accessibilityIdentifier("toybox.sokoban.player")
            }

            VStack(spacing: 6) {
                directionButton(.up)
                HStack(spacing: 6) {
                    directionButton(.left)
                    centerMark
                    directionButton(.right)
                }
                directionButton(.down)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(14)
        .sokobanPanel(theme)
    }

    private var centerMark: some View {
        Circle()
            .fill(theme.surface)
            .overlay { Circle().stroke(theme.divider) }
            .frame(width: 44, height: 44)
            .overlay {
                Image(systemName: "figure.stand")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(theme.textSecondary.opacity(0.7))
            }
            .accessibilityHidden(true)
    }

    private func directionButton(_ direction: SokobanDirection) -> some View {
        Button {
            viewModel.move(direction)
        } label: {
            Image(systemName: direction.systemImage)
                .font(.system(size: 17, weight: .heavy))
                .frame(width: 44, height: 40)
        }
        .buttonStyle(.bordered)
        .controlSize(.large)
        .disabled(!viewModel.canMove(direction))
        .accessibilityLabel(direction.moveTitle)
        .accessibilityIdentifier("toybox.sokoban.move.\(direction.rawValue)")
    }
}

extension View {
    func sokobanPanel(_ theme: any LumiUITheme) -> some View {
        background(theme.surface, in: RoundedRectangle(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(theme.divider)
            }
    }
}