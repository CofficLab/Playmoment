import LumiUI
import SwiftUI

/// 推箱子设置面板：关卡、进度统计与规则，从主界面的设置按钮以 popover 打开。
struct SokobanSettingsPanel: View {
    @ObservedObject var viewModel: SokobanViewModel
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
        .accessibilityIdentifier("toybox.sokoban.settings.panel")
    }

    private var levelIndex: Int {
        (SokobanLevel.levels.firstIndex { $0.id == viewModel.level.id } ?? 0) + 1
    }

    private var levelCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("关卡", systemImage: "square.grid.3x3.topleft.filled")
                .font(.headline.weight(.bold))
                .foregroundStyle(theme.textSecondary)

            Menu {
                ForEach(Array(SokobanLevel.levels.enumerated()), id: \.element.id) { index, level in
                    Button {
                        viewModel.selectLevel(level)
                    } label: {
                        if level.id == viewModel.level.id {
                            Label("第\(index + 1)关 \(level.name)", systemImage: "checkmark")
                        } else {
                            Text("第\(index + 1)关 \(level.name)")
                        }
                    }
                    .accessibilityLabel("第\(index + 1)关 \(level.name)")
                }
            } label: {
                HStack(spacing: 8) {
                    Label(
                        "第\(levelIndex)关 · \(viewModel.level.name)",
                        systemImage: "list.number"
                    )
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption.weight(.bold))
                }
                .font(.callout.weight(.semibold))
                .padding(.horizontal, 12)
                .frame(height: 40)
                .background(theme.background, in: RoundedRectangle(cornerRadius: 8))
                .overlay {
                    RoundedRectangle(cornerRadius: 8).stroke(theme.divider)
                }
            }
            .menuIndicator(.hidden)
            .accessibilityLabel("选择关卡，当前第\(levelIndex)关 \(viewModel.level.name)")
            .accessibilityIdentifier("toybox.sokoban.levels")

            Text("切换关卡会从初始局面重新开始。")
                .font(.caption)
                .foregroundStyle(theme.textSecondary)
        }
        .padding(14)
        .sokobanPanel(theme)
    }

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Label("步数", systemImage: "number")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(theme.textSecondary)
                Spacer()
                Text("\(viewModel.steps)")
                    .font(.system(size: 28, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(viewModel.isSolved ? theme.success : theme.textPrimary)
                    .accessibilityLabel("步数 \(viewModel.steps)")
                    .accessibilityIdentifier("toybox.sokoban.steps")
            }

            Divider()

            HStack {
                Text("推动")
                Spacer()
                Text("\(viewModel.pushes)")
                    .fontWeight(.bold)
                    .accessibilityLabel("推动 \(viewModel.pushes)")
                    .accessibilityIdentifier("toybox.sokoban.pushes")
            }

            HStack {
                Text("箱子归位")
                Spacer()
                Text("\(viewModel.boxesOnGoals) / \(viewModel.level.boxCount)")
                    .fontWeight(.bold)
                    .foregroundStyle(viewModel.isSolved ? theme.success : theme.textPrimary)
                    .accessibilityLabel("箱子归位 \(viewModel.boxesOnGoals) / \(viewModel.level.boxCount)")
                    .accessibilityIdentifier("toybox.sokoban.progress")
            }

            ProgressView(
                value: Double(viewModel.boxesOnGoals),
                total: Double(viewModel.level.boxCount)
            )
            .tint(viewModel.isSolved ? theme.success : theme.primary)

            if viewModel.isSolved {
                Label("全部箱子已归位", systemImage: "checkmark.seal.fill")
                    .font(.callout.weight(.heavy))
                    .foregroundStyle(theme.success)
            }
        }
        .font(.callout)
        .foregroundStyle(theme.textSecondary)
        .padding(14)
        .sokobanPanel(theme)
    }

    private var rulesCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("规则", systemImage: "book")
                .font(.headline.weight(.bold))
                .foregroundStyle(theme.textSecondary)
            ruleLine("用方向键移动玩家，一次一格；也可以点击玩家相邻的格子走一步。")
            ruleLine("贴着箱子继续前进即可推动箱子，箱子后面必须是空地面。")
            ruleLine("把所有箱子推到琥珀色目标点即获胜；归位的箱子会变成绿色。")
            ruleLine("悔棋可逐步回退，重开会回到当前关卡的初始局面。")
        }
        .padding(14)
        .sokobanPanel(theme)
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