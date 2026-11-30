import SwiftUI

struct SpotDifferenceView: View {
    @ObservedObject var viewModel: SpotDifferenceViewModel
    #if os(iOS)
    @State private var showingSettings = false
    #endif

    var body: some View {
        #if os(iOS)
        VStack(spacing: 14) {
            header
            PlayAreaView(viewModel: viewModel)
            commandBar
        }
        .frame(maxWidth: 900)
        .padding(.horizontal, 12)
        .padding(.vertical, 16)
        #else
        // macOS 无头部与命令栏：画面占满剩余空间，提示/暂停/新关卡与设置在窗口工具栏。
        VStack(spacing: 14) {
            PlayAreaView(viewModel: viewModel)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: 1280, maxHeight: .infinity)
        .padding(24)
        #endif
    }

    #if os(iOS)
    /// iOS 的提示/暂停/新关卡：留在画面下方；macOS 已移入窗口工具栏。
    private var commandBar: some View {
        HStack(spacing: 8) {
            Button {
                viewModel.useHint()
            } label: {
                Label("提示一下", systemImage: "lightbulb.fill")
                    .frame(maxWidth: .infinity)
            }
            .accessibilityIdentifier("toybox.spotdifference.hint")
            .accessibilityLabel("提示一下")
            .accessibilityHint("圈出下一处还没找到的差异")

            Button {
                viewModel.pauseOrResume()
            } label: {
                Label(viewModel.isRunning ? "暂停" : "继续", systemImage: viewModel.isRunning ? "pause.fill" : "play.fill")
                    .frame(maxWidth: .infinity)
            }
            .accessibilityIdentifier("toybox.spotdifference.pause")
            .accessibilityLabel(viewModel.isRunning ? "暂停" : "继续")

            Button {
                viewModel.startLevel()
            } label: {
                Label("新关卡", systemImage: "arrow.clockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("toybox.spotdifference.newLevel")
            .accessibilityLabel("新关卡")
            .accessibilityHint("开始一关新的找不同")
        }
        .controlSize(.large)
    }
    #endif

    #if os(iOS)
    /// iOS 头部：游戏名、进度与提示、设置入口；macOS 全部收进工具栏。
    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("SpotDifferencePod")
                        .font(.caption.weight(.heavy))
                        .foregroundStyle(Color.spotDifferenceAccent)
                    Text("找不同")
                        .font(.system(size: 34, weight: .heavy))
                }

                Spacer()

                settingsButton
            }

            VStack(alignment: .leading, spacing: 4) {
                Label(viewModel.progressText, systemImage: viewModel.isRunning ? "scope" : "pause.circle")
                    .font(.headline.weight(.heavy))
                    .fixedSize(horizontal: false, vertical: true)
                Text(viewModel.message)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(.black.opacity(0.12))
            }
            .accessibilityIdentifier("toybox.spotdifference.status")
        }
    }

    private var settingsButton: some View {
        Button {
            showingSettings.toggle()
        } label: {
            Image(systemName: "slider.horizontal.3")
                .font(.system(size: 16, weight: .semibold))
                .frame(width: 44, height: 44)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(.black.opacity(0.12))
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("toybox.spotdifference.settings")
        .accessibilityLabel("设置")
        .accessibilityHint("打开难度、成绩和规则设置")
        .popover(isPresented: $showingSettings, arrowEdge: .bottom) {
            SpotDifferenceSettingsPanel(viewModel: viewModel)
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
    #endif
}

private struct PlayAreaView: View {
    @ObservedObject var viewModel: SpotDifferenceViewModel
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var compactContentWidth: CGFloat = 0
    #endif

    var body: some View {
        #if os(iOS)
        VStack(spacing: 12) {
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.currentLevel.title)
                        .font(.title3.weight(.heavy))
                    Text("\(viewModel.currentLevel.theme) · \(viewModel.currentLevel.difficulty.title)")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                Text(timeText)
                    .font(.headline.weight(.heavy))
                    .monospacedDigit()
                    .foregroundStyle(Color.spotDifferenceAccentDark)
                    .fixedSize()
            }

            if horizontalSizeClass == .compact {
                compactCanvases
            } else {
                HStack(spacing: 12) {
                    SceneCanvas(
                        title: "左图",
                        side: .left,
                        elements: viewModel.currentLevel.leftElements,
                        differences: viewModel.currentLevel.differences,
                        foundIDs: Set(viewModel.found.map(\.id)),
                        highlightedID: viewModel.highlightedDifferenceID,
                        onTap: viewModel.handleTap
                    )

                    SceneCanvas(
                        title: "右图",
                        side: .right,
                        elements: viewModel.currentLevel.rightElements,
                        differences: viewModel.currentLevel.differences,
                        foundIDs: Set(viewModel.found.map(\.id)),
                        highlightedID: viewModel.highlightedDifferenceID,
                        onTap: viewModel.handleTap
                    )
                }
            }

            DifferenceChecklist(level: viewModel.currentLevel, foundIDs: Set(viewModel.found.map(\.id)))
        }
        .padding(12)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.black.opacity(0.10), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.10), radius: 24, y: 14)
        .background {
            // 用背景 GeometryReader 实测卡片宽度（外壳保证内容宽度 = 视口宽度，
            // 该测量稳定可靠），供紧凑布局按比例推导画布高度。
            GeometryReader { proxy in
                Color.clear
                    .onAppear { compactContentWidth = proxy.size.width }
                    .onChange(of: proxy.size.width) { _, newWidth in
                        compactContentWidth = newWidth
                    }
            }
        }
        #else
        VStack(spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.currentLevel.title)
                        .font(.title2.weight(.heavy))
                    Text("\(viewModel.currentLevel.theme) · \(viewModel.currentLevel.difficulty.title)")
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(timeText)
                    .font(.title3.weight(.heavy))
                    .monospacedDigit()
                    .foregroundStyle(Color.spotDifferenceAccentDark)
            }

            HStack(spacing: 14) {
                SceneCanvas(
                    title: "左图",
                    side: .left,
                    elements: viewModel.currentLevel.leftElements,
                    differences: viewModel.currentLevel.differences,
                    foundIDs: Set(viewModel.found.map(\.id)),
                    highlightedID: viewModel.highlightedDifferenceID,
                    onTap: viewModel.handleTap
                )

                SceneCanvas(
                    title: "右图",
                    side: .right,
                    elements: viewModel.currentLevel.rightElements,
                    differences: viewModel.currentLevel.differences,
                    foundIDs: Set(viewModel.found.map(\.id)),
                    highlightedID: viewModel.highlightedDifferenceID,
                    onTap: viewModel.handleTap
                )
            }

            DifferenceChecklist(level: viewModel.currentLevel, foundIDs: Set(viewModel.found.map(\.id)))
        }
        .padding(18)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.black.opacity(0.10), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.10), radius: 24, y: 14)
        #endif
    }

    #if os(iOS)
    /// 紧凑宽度：两张图必须同屏对比，各占约一半画布高度，内部 aspect-fit。
    ///
    /// 外壳（GameContentShell）是纵向 ScrollView，无法把视口高度分摊给画布
    /// ——下方侧栏里的弹性“成绩”面板会参与剩余空间竞争，画布会被压到 0。
    /// 因此改用实测卡片宽度按比例推导每张画布高度（约 0.45 * 可用宽度），
    /// 保证两张图 + 标题 + 差异清单在常见 iPhone 竖屏一屏内同时可见。
    private var compactCanvases: some View {
        VStack(spacing: 12) {
            SceneCanvas(
                title: "左图",
                side: .left,
                elements: viewModel.currentLevel.leftElements,
                differences: viewModel.currentLevel.differences,
                foundIDs: Set(viewModel.found.map(\.id)),
                highlightedID: viewModel.highlightedDifferenceID,
                onTap: viewModel.handleTap
            )
            .frame(maxWidth: .infinity)
            .frame(height: compactCanvasHeight)

            SceneCanvas(
                title: "右图",
                side: .right,
                elements: viewModel.currentLevel.rightElements,
                differences: viewModel.currentLevel.differences,
                foundIDs: Set(viewModel.found.map(\.id)),
                highlightedID: viewModel.highlightedDifferenceID,
                onTap: viewModel.handleTap
            )
            .frame(maxWidth: .infinity)
            .frame(height: compactCanvasHeight)
        }
    }

    private var compactCanvasHeight: CGFloat {
        max(120, (compactContentWidth - 24) * 0.45)
    }
    #endif

    private var timeText: String {
        let seconds = Int(viewModel.elapsed)
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

private struct SceneCanvas: View {
    let title: String
    let side: SceneSide
    let elements: [SceneElement]
    let differences: [DifferencePoint]
    let foundIDs: Set<String>
    let highlightedID: String?
    let onTap: (SceneSide, Double, Double) -> Void

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.84, green: 0.93, blue: 0.96),
                                Color(red: 0.90, green: 0.94, blue: 0.84)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                Rectangle()
                    .fill(Color(red: 0.48, green: 0.68, blue: 0.38).opacity(0.35))
                    .frame(height: proxy.size.height * 0.28)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .position(x: proxy.size.width / 2, y: proxy.size.height * 0.86)

                ForEach(elements) { element in
                    SceneElementView(element: element)
                        .frame(width: proxy.size.width * element.width, height: proxy.size.height * element.height)
                        .position(x: proxy.size.width * element.x, y: proxy.size.height * element.y)
                }

                ForEach(differences.filter { foundIDs.contains($0.id) || highlightedID == $0.id }) { difference in
                    if difference.side == side || difference.kind != .missing {
                        DifferenceMarker(isFound: foundIDs.contains(difference.id))
                            .frame(width: proxy.size.width * difference.radius * 2, height: proxy.size.width * difference.radius * 2)
                            .position(x: proxy.size.width * difference.x, y: proxy.size.height * difference.y)
                    }
                }

                VStack {
                    HStack {
                        Text(title)
                            .font(.headline.weight(.heavy))
                            .padding(.horizontal, 10)
                            .frame(height: 30)
                            .background(.regularMaterial, in: Capsule())
                        Spacer()
                    }
                    Spacer()
                }
                .padding(10)
            }
            .contentShape(Rectangle())
            .onTapGesture { location in
                onTap(side, location.x / proxy.size.width, location.y / proxy.size.height)
            }
        }
        .aspectRatio(1.05, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.black.opacity(0.10), lineWidth: 1)
        }
    }
}

private struct SceneElementView: View {
    let element: SceneElement

    var body: some View {
        ZStack {
            ElementShape(kind: element.shape)
                .fill(Color(hex: element.colorHex).opacity(element.opacity))
                .shadow(color: Color.black.opacity(0.12), radius: 6, y: 4)

            if !element.label.isEmpty {
                Text(element.label)
                    .font(.headline.weight(.heavy))
                    .foregroundStyle(.white)
                    .minimumScaleFactor(0.7)
            }
        }
    }

}

private struct DifferenceMarker: View {
    let isFound: Bool

    var body: some View {
        Circle()
            .stroke(isFound ? Color.green : Color.orange, style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: isFound ? [] : [7, 5]))
            .background(Circle().fill((isFound ? Color.green : Color.orange).opacity(0.12)))
            .shadow(color: (isFound ? Color.green : Color.orange).opacity(0.35), radius: 10)
    }
}

private struct DifferenceChecklist: View {
    let level: SpotLevel
    let foundIDs: Set<String>

    var body: some View {
        #if os(iOS)
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 88), spacing: 8, alignment: .leading)],
            alignment: .leading,
            spacing: 8
        ) {
            ForEach(level.differences) { difference in
                Label(difference.kind.title, systemImage: foundIDs.contains(difference.id) ? "checkmark.circle.fill" : "circle")
                    .font(.caption.weight(.heavy))
                    .foregroundStyle(foundIDs.contains(difference.id) ? Color.green : Color.secondary)
                    .padding(.horizontal, 10)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .background(Color.white.opacity(0.32), in: Capsule())
            }
        }
        #else
        HStack(spacing: 8) {
            ForEach(level.differences) { difference in
                Label(difference.kind.title, systemImage: foundIDs.contains(difference.id) ? "checkmark.circle.fill" : "circle")
                    .font(.caption.weight(.heavy))
                    .foregroundStyle(foundIDs.contains(difference.id) ? Color.green : Color.secondary)
                    .padding(.horizontal, 10)
                    .frame(height: 30)
                    .background(Color.white.opacity(0.32), in: Capsule())
            }
            Spacer()
        }
        #endif
    }
}

private struct ElementShape: Shape {
    let kind: SceneElementShape

    func path(in rect: CGRect) -> Path {
        switch kind {
        case .circle:
            return Circle().path(in: rect)
        case .rectangle:
            return RoundedRectangle(cornerRadius: 8).path(in: rect)
        case .triangle:
            var path = Path()
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
            return path
        case .star:
            return Star().path(in: rect)
        case .capsule:
            return Capsule().path(in: rect)
        }
    }
}

private struct Star: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outer = min(rect.width, rect.height) / 2
        let inner = outer * 0.42
        var path = Path()
        for index in 0..<10 {
            let angle = -CGFloat.pi / 2 + CGFloat(index) * CGFloat.pi / 5
            let radius = index.isMultiple(of: 2) ? outer : inner
            let point = CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var value: UInt64 = 0
        scanner.scanHexInt64(&value)
        self.init(
            red: Double((value >> 16) & 0xff) / 255,
            green: Double((value >> 8) & 0xff) / 255,
            blue: Double(value & 0xff) / 255
        )
    }
}
