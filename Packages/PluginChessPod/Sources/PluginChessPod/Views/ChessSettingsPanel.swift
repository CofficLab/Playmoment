import SwiftUI

/// 国际象棋设置面板：模式、电脑难度、比分、棋谱与规则。
///
/// 从主界面的设置按钮以 popover 打开，主界面只保留棋盘与对局命令。
struct ChessSettingsPanel: View {
    @ObservedObject var viewModel: ChessViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label("设置", systemImage: "slider.horizontal.3")
                    .font(.title3.weight(.heavy))
                    .accessibilityAddTraits(.isHeader)

                scoreCard
                modeCard
                levelCard
                moveListCard
                rulesCard
            }
            .padding(16)
        }
        .accessibilityIdentifier("toybox.chess.settings.panel")
    }

    private var scoreCard: some View {
        HStack(spacing: 0) {
            ScoreTile(
                title: "白方",
                isActive: viewModel.sideToMove == .white,
                count: viewModel.history.filter { $0.piece.side == .white }.count
            )
            Divider()
            ScoreTile(
                title: "黑方",
                isActive: viewModel.sideToMove == .black,
                count: viewModel.history.filter { $0.piece.side == .black }.count
            )
        }
        .frame(height: 94)
        .panelStyle()
        .accessibilityLabel("当前比分")
    }

    private var modeCard: some View {
        ControlSection(title: "模式", systemImage: "shield") {
            Picker("", selection: $viewModel.mode) {
                ForEach(ChessMode.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            .accessibilityLabel("对局模式")
            .accessibilityHint("切换人机、双人或电脑对电脑模式")
        }
    }

    private var levelCard: some View {
        ControlSection(title: "电脑", systemImage: "brain") {
            Picker("", selection: $viewModel.aiLevel) {
                ForEach(ChessAILevel.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            .accessibilityLabel("电脑难度")
            .accessibilityHint("选择电脑走棋的强度")
        }
    }

    private var moveListCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("棋谱", systemImage: "clock.arrow.circlepath")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(viewModel.history.count)")
                    .font(.caption.weight(.heavy))
                    .foregroundStyle(.secondary)
            }
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 8) {
                    if viewModel.history.isEmpty {
                        Label("还没有走棋，点一颗棋子开始。", systemImage: "hand.tap.fill")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 6)
                    }
                    ForEach(Array(viewModel.history.reversed().enumerated()), id: \.element.id) { index, move in
                        HStack {
                            Text("\(viewModel.history.count - index).")
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                                .frame(width: 30, alignment: .trailing)
                            Text(move.notation).fontWeight(.semibold)
                            Spacer()
                        }
                    }
                }
            }
        }
        .padding(14)
        .frame(minHeight: 220)
        .panelStyle()
        .accessibilityLabel("棋谱记录")
        .accessibilityHint("显示最近走过的棋步")
    }

    private var rulesCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("规则", systemImage: "book")
                .font(.headline.weight(.bold))
                .foregroundStyle(.secondary)
            ruleLine("点自己的棋子选中它，再点高亮的格子落子。")
            ruleLine("支持王车易位、吃过路兵，兵走到底线可以升变。")
            ruleLine("一方王被将死或无子可动即对局结束。")
            ruleLine("悔棋可退回上一步；人机模式下会同时退回电脑的一步。")
        }
        .padding(14)
        .panelStyle()
    }

    private func ruleLine(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Text("•")
            Text(text)
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
    }
}

private struct ScoreTile: View {
    let title: String
    let isActive: Bool
    let count: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.headline.weight(.heavy))
            Text("\(count)").font(.caption.weight(.heavy)).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(16)
        .background(isActive ? Color.chessAccent.opacity(0.12) : Color.clear)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title)，已走 \(count) 步")
    }
}

private struct ControlSection<Content: View>: View {
    let title: String
    let systemImage: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: systemImage)
                .font(.headline.weight(.bold))
                .foregroundStyle(.secondary)
            content
        }
        .padding(14)
        .panelStyle()
    }
}

private struct PanelModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
            .overlay { RoundedRectangle(cornerRadius: 8).stroke(.black.opacity(0.10)) }
            .shadow(color: .black.opacity(0.07), radius: 20, y: 10)
    }
}

private extension View {
    func panelStyle() -> some View { modifier(PanelModifier()) }
}