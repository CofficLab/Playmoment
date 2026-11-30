import LumiUI
import SwiftUI

/// 华容道设置面板：关卡、步数与规则，从设置按钮以 popover 打开；
/// 主界面只保留棋盘、方向键和对局命令。
struct KlotskiSettingsPanel: View {
    @ObservedObject var viewModel: KlotskiViewModel
    @LumiTheme private var theme

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label("设置", systemImage: "gearshape.fill")
                    .font(.title3.weight(.heavy))
                    .foregroundStyle(theme.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                levelCard
                progressCard
                rulesCard
            }
            .padding(16)
        }
        .accessibilityIdentifier("toybox.klotski.settings.panel")
    }

    private var levelCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("关卡", systemImage: "square.grid.3x3.topleft.filled")
                .font(.headline.weight(.bold))
                .foregroundStyle(theme.textSecondary)

            Picker(
                "关卡",
                selection: Binding(
                    get: { viewModel.level.id },
                    set: { id in
                        if let level = KlotskiLevel.levels.first(where: { $0.id == id }) {
                            viewModel.selectLevel(level)
                        }
                    }
                )
            ) {
                ForEach(KlotskiLevel.levels) { level in
                    Text(level.name).tag(level.id)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .accessibilityIdentifier("toybox.klotski.level")

            Text("切换关卡会从初始局面重新开始。")
                .font(.caption)
                .foregroundStyle(theme.textSecondary)
        }
        .padding(14)
        .klotskiPanel(theme)
    }

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Label("步数", systemImage: "number")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(theme.textSecondary)
                Spacer()
                Text("\(viewModel.moveCount)")
                    .font(.system(size: 28, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(viewModel.isSolved ? theme.success : theme.textPrimary)
                    .accessibilityLabel("步数 \(viewModel.moveCount)")
                    .accessibilityIdentifier("toybox.klotski.steps")
            }

            Divider()

            HStack {
                Text("曹操位置")
                Spacer()
                Text(caoPiece?.positionTitle ?? "—")
                    .fontWeight(.semibold)
            }
            HStack {
                Text("出口")
                Spacer()
                Text("底部中央（第4行第2列）")
                    .fontWeight(.semibold)
            }
            if viewModel.isSolved {
                Label("曹操已逃脱", systemImage: "checkmark.seal.fill")
                    .font(.callout.weight(.heavy))
                    .foregroundStyle(theme.success)
            }
        }
        .font(.callout)
        .foregroundStyle(theme.textSecondary)
        .padding(14)
        .klotskiPanel(theme)
    }

    private var rulesCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("规则", systemImage: "book")
                .font(.headline.weight(.bold))
                .foregroundStyle(theme.textSecondary)
            ruleLine("棋子只能沿空格上下左右移动，每次一格，不能跨越或旋转。")
            ruleLine("点选棋子后用方向键移动；按住棋子再拖动也可以移动。")
            ruleLine("把所有棋子挪开，让 2×2 的曹操到达底部中央出口即获胜。")
            ruleLine("悔棋可逐步回退，重开会回到当前关卡的初始局面。")
        }
        .padding(14)
        .klotskiPanel(theme)
    }

    private var caoPiece: KlotskiPiece? {
        viewModel.pieces.first { $0.role == .cao }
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