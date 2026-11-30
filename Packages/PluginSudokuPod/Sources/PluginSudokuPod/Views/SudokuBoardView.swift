import LumiUI
import SwiftUI

/// 9×9 数独棋盘：格子、选中/关联高亮、冲突提示与宫格线。
struct SudokuBoardView: View {
    @ObservedObject var viewModel: SudokuViewModel
    @LumiTheme private var theme

    var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            let cell = size / 9
            let conflicts = viewModel.conflictIndices

            ZStack(alignment: .topLeading) {
                ForEach(0..<SudokuPuzzle.cellCount, id: \.self) { index in
                    cellView(index: index, cell: cell, isConflict: conflicts.contains(index))
                        .frame(width: cell, height: cell)
                        .offset(
                            x: cell * CGFloat(SudokuEngine.column(of: index)),
                            y: cell * CGFloat(SudokuEngine.row(of: index))
                        )
                }
                gridLines(size: size)
            }
            .frame(width: size, height: size, alignment: .topLeading)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.black.opacity(0.22), lineWidth: 2)
            }
            .shadow(color: .black.opacity(0.16), radius: 20, y: 12)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityIdentifier("toybox.sudoku.board")
        .accessibilityElement(children: .contain)
    }

    private func cellView(index: Int, cell: CGFloat, isConflict: Bool) -> some View {
        let value = viewModel.value(at: index)
        let isGiven = viewModel.isGiven(index)

        return ZStack {
            Rectangle().fill(theme.surface)
            if isShadedBox(index) {
                Rectangle().fill(theme.primary.opacity(0.045))
            }
            if let highlight = highlightColor(index: index, isConflict: isConflict) {
                Rectangle().fill(highlight)
            }
            if value != 0 {
                Text("\(value)")
                    .font(
                        .system(
                            size: cell * 0.48,
                            weight: isGiven ? .heavy : .semibold,
                            design: .rounded
                        )
                    )
                    .foregroundStyle(numberColor(isGiven: isGiven, isConflict: isConflict))
                    .minimumScaleFactor(0.6)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { viewModel.select(index) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            accessibilityLabel(index: index, value: value, isGiven: isGiven, isConflict: isConflict)
        )
        .accessibilityIdentifier("toybox.sudoku.cell.\(index)")
        .accessibilityAddTraits(.isButton)
    }

    private func isShadedBox(_ index: Int) -> Bool {
        let boxRow = SudokuEngine.row(of: index) / 3
        let boxColumn = SudokuEngine.column(of: index) / 3
        return !(boxRow + boxColumn).isMultiple(of: 2)
    }

    private func highlightColor(index: Int, isConflict: Bool) -> Color? {
        if viewModel.isSelected(index) {
            return theme.primary.opacity(0.28)
        }
        if isConflict {
            return theme.error.opacity(0.16)
        }
        if viewModel.sharesSelectedValue(index) {
            return theme.primary.opacity(0.12)
        }
        if viewModel.sharesSelectionUnit(index) {
            return theme.primary.opacity(0.055)
        }
        return nil
    }

    private func numberColor(isGiven: Bool, isConflict: Bool) -> Color {
        if isConflict { return theme.error }
        return isGiven ? theme.textPrimary : theme.primary
    }

    private func accessibilityLabel(index: Int, value: Int, isGiven: Bool, isConflict: Bool) -> String {
        var parts = [
            "第\(SudokuEngine.row(of: index) + 1)行第\(SudokuEngine.column(of: index) + 1)列"
        ]
        if value == 0 {
            parts.append("空白")
        } else {
            parts.append("\(value)")
            if isGiven { parts.append("题目") }
        }
        if isConflict { parts.append("冲突") }
        return parts.joined(separator: "，")
    }

    private func gridLines(size: CGFloat) -> some View {
        let step = size / 9
        return ZStack {
            Path { path in
                for line in 0...9 {
                    let offset = step * CGFloat(line)
                    path.move(to: CGPoint(x: offset, y: 0))
                    path.addLine(to: CGPoint(x: offset, y: size))
                    path.move(to: CGPoint(x: 0, y: offset))
                    path.addLine(to: CGPoint(x: size, y: offset))
                }
            }
            .stroke(theme.divider, lineWidth: 0.6)

            Path { path in
                for line in stride(from: 0, through: 9, by: 3) {
                    let offset = step * CGFloat(line)
                    path.move(to: CGPoint(x: offset, y: 0))
                    path.addLine(to: CGPoint(x: offset, y: size))
                    path.move(to: CGPoint(x: 0, y: offset))
                    path.addLine(to: CGPoint(x: size, y: offset))
                }
            }
            .stroke(theme.textPrimary.opacity(0.5), lineWidth: max(1.4, size * 0.004))
        }
        .allowsHitTesting(false)
    }
}