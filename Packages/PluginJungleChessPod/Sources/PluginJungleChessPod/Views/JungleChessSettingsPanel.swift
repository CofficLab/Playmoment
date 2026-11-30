import LumiUI
import SwiftUI

/// 斗兽棋设置面板：双方子力、棋谱与规则速览，
/// 从设置按钮以 popover 打开，主界面只保留棋盘和对局命令。
struct JungleChessSettingsPanel: View {
    @ObservedObject var viewModel: JungleChessViewModel
    @LumiTheme private var theme

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label("设置", systemImage: "gearshape.fill")
                    .font(.title3.weight(.heavy))
                    .foregroundStyle(theme.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                scoreCard
                moveList
                rulesCard
            }
            .padding(16)
        }
        .accessibilityIdentifier("toybox.junglechess.settings.panel")
    }

    private var scoreCard: some View {
        HStack(spacing: 0) {
            SideScoreTile(
                side: .red,
                isActive: isActive(.red),
                count: viewModel.pieceCount(for: .red)
            )
            Divider()
            SideScoreTile(
                side: .blue,
                isActive: isActive(.blue),
                count: viewModel.pieceCount(for: .blue)
            )
        }
        .frame(height: 84)
        .junglePanel(theme)
    }

    private var moveList: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("棋谱", systemImage: "list.bullet")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(theme.textSecondary)
                Spacer()
                Text("\(viewModel.history.count)")
                    .font(.caption.weight(.heavy))
                    .foregroundStyle(theme.textSecondary)
            }

            if viewModel.history.isEmpty {
                Text("红方先行，点选棋子开始对局。")
                    .font(.footnote)
                    .foregroundStyle(theme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 8) {
                        ForEach(
                            Array(viewModel.history.reversed().enumerated()),
                            id: \.element.id
                        ) { index, move in
                            HStack {
                                Text("\(viewModel.history.count - index).")
                                    .monospacedDigit()
                                    .foregroundStyle(theme.textSecondary)
                                    .frame(width: 28, alignment: .trailing)
                                Text(move.notation)
                                    .fontWeight(.semibold)
                                Spacer()
                            }
                            .font(.callout)
                        }
                    }
                }
            }
        }
        .padding(14)
        .frame(minHeight: 240)
        .junglePanel(theme)
    }

    private var rulesCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("规则", systemImage: "book")
                .font(.headline.weight(.bold))
                .foregroundStyle(theme.textSecondary)
            ruleLine("象>狮>虎>豹>狼>狗>猫>鼠，鼠可吃象，同级不能互吃。")
            ruleLine("只有鼠能下水，水陆之间不能互吃。")
            ruleLine("狮、虎可跳河；水路中有鼠时不能跳。")
            ruleLine("敌子进我方陷阱可被任意棋子吃掉；进入对方兽穴即获胜。")
        }
        .padding(14)
        .junglePanel(theme)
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

    private func isActive(_ side: JungleSide) -> Bool {
        switch viewModel.status {
        case .playing: viewModel.sideToMove == side
        case .win(let winner): winner == side
        }
    }
}

private struct SideScoreTile: View {
    let side: JungleSide
    let isActive: Bool
    let count: Int
    @LumiTheme private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Circle()
                    .fill(sideColor)
                    .frame(width: 10, height: 10)
                Text(side.title)
                    .font(.headline.weight(.heavy))
            }
            Text("剩余 \(count) 子")
                .font(.caption.weight(.semibold))
                .foregroundStyle(theme.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(14)
        .background(isActive ? sideColor.opacity(0.12) : Color.clear)
    }

    private var sideColor: Color {
        side == .red ? JunglePalette.redSide : JunglePalette.blueSide
    }
}

private extension View {
    func junglePanel(_ theme: any LumiUITheme) -> some View {
        background(theme.surface, in: RoundedRectangle(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(theme.divider)
            }
    }
}