import LumiUI
import SwiftUI

/// 数独设置面板：难度、进度与规则，从主界面的设置按钮以 popover 打开。
struct SudokuSettingsPanel: View {
    @ObservedObject var viewModel: SudokuViewModel
    @LumiTheme private var theme

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label("设置", systemImage: "gearshape.fill")
                    .font(.title3.weight(.heavy))
                    .foregroundStyle(theme.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                difficultyCard
                progressCard
                rulesCard
            }
            .padding(16)
        }
        .accessibilityIdentifier("toybox.sudoku.settings.panel")
    }

    private var difficultyCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("难度", systemImage: "dial.high")
                .font(.headline.weight(.bold))
                .foregroundStyle(theme.textSecondary)

            Picker(
                "难度",
                selection: Binding(
                    get: { viewModel.difficulty },
                    set: { viewModel.newGame(difficulty: $0) }
                )
            ) {
                ForEach(SudokuDifficulty.allCases) { difficulty in
                    Text(difficulty.title).tag(difficulty)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .accessibilityIdentifier("toybox.sudoku.difficulty")

            Text("切换难度会开始新的一局。")
                .font(.caption)
                .foregroundStyle(theme.textSecondary)
        }
        .padding(14)
        .sudokuPanel(theme)
    }

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("进度", systemImage: "chart.bar.fill")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(theme.textSecondary)
                Spacer()
                Text("\(viewModel.filledCount) / 81")
                    .font(.callout.weight(.heavy))
                    .monospacedDigit()
            }

            ProgressView(value: Double(viewModel.filledCount), total: 81)
                .tint(viewModel.isSolved ? theme.success : theme.primary)

            HStack {
                Text("空格 \(81 - viewModel.filledCount) 个")
                Spacer()
                if !viewModel.conflictIndices.isEmpty {
                    Label(
                        "待修正 \(viewModel.conflictIndices.count) 格",
                        systemImage: "exclamationmark.triangle.fill"
                    )
                    .foregroundStyle(theme.error)
                }
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(theme.textSecondary)
        }
        .padding(14)
        .sudokuPanel(theme)
    }

    private var rulesCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("规则", systemImage: "book")
                .font(.headline.weight(.bold))
                .foregroundStyle(theme.textSecondary)
            ruleLine("每行、每列和每个 3×3 宫都要填入 1–9，且不能重复。")
            ruleLine("点选空白格，再用数字键填数；可擦除或悔棋。")
            ruleLine("红色数字表示与同行、同列或同宫的数字冲突。")
            ruleLine("填满全部空格且没有冲突即完成。")
        }
        .padding(14)
        .sudokuPanel(theme)
    }

    private func ruleLine(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Text("•")
            Text(text)
        }
        .font(.footnote)
        .foregroundStyle(theme.textSecondary)
        .fixedSize(horizontal: false, vertical: true)
    }
}

private extension View {
    func sudokuPanel(_ theme: any LumiUITheme) -> some View {
        background(theme.surface, in: RoundedRectangle(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(theme.divider)
            }
    }
}