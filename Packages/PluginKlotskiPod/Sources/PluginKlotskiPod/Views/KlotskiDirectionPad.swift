import LumiUI
import SwiftUI

/// 方向键：点选棋子后用十字键逐格移动。
struct KlotskiDirectionPad: View {
    @ObservedObject var viewModel: KlotskiViewModel
    @LumiTheme private var theme

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Label("移动", systemImage: "dpad.fill")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(theme.textSecondary)
                Spacer()
                Text(viewModel.selectedName.map { "已选 \($0)" } ?? "点选棋子")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.textSecondary)
                    .accessibilityIdentifier("toybox.klotski.selected")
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
        .klotskiPanel(theme)
    }

    private var centerMark: some View {
        Circle()
            .fill(theme.surface)
            .overlay { Circle().stroke(theme.divider) }
            .frame(width: 44, height: 44)
            .overlay {
                Image(systemName: "square.grid.2x2")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(theme.textSecondary.opacity(0.7))
            }
            .accessibilityHidden(true)
    }

    private func directionButton(_ direction: KlotskiDirection) -> some View {
        Button {
            viewModel.moveSelected(direction)
        } label: {
            Image(systemName: direction.systemImage)
                .font(.system(size: 17, weight: .heavy))
                .frame(width: 44, height: 40)
        }
        .buttonStyle(.bordered)
        .controlSize(.large)
        .disabled(!viewModel.canMove(direction))
        .accessibilityLabel(direction.moveTitle)
        .accessibilityIdentifier("toybox.klotski.move.\(direction.rawValue)")
    }
}

extension View {
    func klotskiPanel(_ theme: any LumiUITheme) -> some View {
        background(theme.surface, in: RoundedRectangle(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(theme.divider)
            }
    }
}