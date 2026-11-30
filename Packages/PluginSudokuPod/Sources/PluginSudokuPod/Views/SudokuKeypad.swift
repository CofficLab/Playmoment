import LumiUI
import SwiftUI

/// 数字键盘：1–9 填数与擦除，未选中可编辑格时禁用。
struct SudokuKeypad: View {
    @ObservedObject var viewModel: SudokuViewModel
    @LumiTheme private var theme

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 5)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(1...9, id: \.self) { digit in
                key {
                    viewModel.input(digit)
                } label: {
                    Text("\(digit)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                }
                .disabled(!viewModel.selectedCanInput)
                .accessibilityLabel("填入 \(digit)")
                .accessibilityIdentifier("toybox.sudoku.key.\(digit)")
            }

            key {
                viewModel.erase()
            } label: {
                Image(systemName: "delete.left")
                    .font(.system(size: 20, weight: .bold))
            }
            .disabled(!viewModel.selectedCanInput || viewModel.selectedValue == 0)
            .accessibilityLabel("擦除")
            .accessibilityIdentifier("toybox.sudoku.erase")
        }
    }

    private func key(
        action: @escaping () -> Void,
        @ViewBuilder label: () -> some View
    ) -> some View {
        Button(action: action) {
            label()
                .foregroundStyle(theme.textPrimary)
                .frame(maxWidth: .infinity, minHeight: 46)
                .background(theme.surface, in: RoundedRectangle(cornerRadius: 9))
                .overlay { RoundedRectangle(cornerRadius: 9).stroke(theme.divider) }
                .contentShape(RoundedRectangle(cornerRadius: 9))
        }
        .buttonStyle(.plain)
    }
}