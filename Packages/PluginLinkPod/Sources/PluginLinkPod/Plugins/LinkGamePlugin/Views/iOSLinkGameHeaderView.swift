#if os(iOS)
    import SwiftUI

    /// iOS 紧凑头部：游戏名、对局状态与设置入口。
    ///
    /// 难度选择移入设置面板，头部不再内联任何配置控件。
    struct LinkGameHeaderView: View {
        @ObservedObject var viewModel: LinkGameViewModel
        @State private var showingSettings = false

        var body: some View {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("LinkPod")
                        .font(.caption.weight(.heavy))
                        .foregroundStyle(.secondary)
                    Text("经典连连看")
                        .font(.title.weight(.heavy))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }

                Spacer(minLength: 8)

                statusPill

                Button {
                    showingSettings.toggle()
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(width: 36, height: 36)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                        .overlay {
                            RoundedRectangle(cornerRadius: 8).stroke(.black.opacity(0.12))
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("设置")
                .accessibilityHint("打开难度、规则和对局进度设置")
                .accessibilityIdentifier("toybox.link.settings")
                .popover(isPresented: $showingSettings, arrowEdge: .bottom) {
                    LinkGameSettingsPanel(viewModel: viewModel)
                        .frame(
                            minWidth: 320,
                            idealWidth: 360,
                            maxWidth: 400,
                            minHeight: 420,
                            idealHeight: 560,
                            maxHeight: 680
                        )
                        .presentationCompactAdaptation(.sheet)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Color(.systemBackground))
        }

        /// 状态条：得分 + 剩余时间，替代原独立状态栏。
        private var statusPill: some View {
            HStack(spacing: 10) {
                Label("\(viewModel.score) 分", systemImage: "star.fill")
                    .foregroundStyle(.orange)
                Label("\(Int(viewModel.timeRemaining))s", systemImage: "clock")
                    .monospacedDigit()
                    .foregroundStyle(viewModel.timeRemaining < 30 ? .red : .primary)
            }
            .font(.subheadline.weight(.heavy))
            .padding(.horizontal, 12)
            .frame(minHeight: 36)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8).stroke(.black.opacity(0.12))
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("得分 \(viewModel.score)，剩余 \(Int(viewModel.timeRemaining)) 秒，\(viewModel.statusText)")
            .accessibilityIdentifier("toybox.link.status")
        }
    }

    struct LinkGameHeaderView_Previews: PreviewProvider {
        static var previews: some View {
            LinkGameHeaderView(viewModel: LinkGameViewModel.shared)
                .previewLayout(.sizeThatFits)
        }
    }
#endif