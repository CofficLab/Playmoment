import SwiftUI

struct PlantDefenseView: View {
    @ObservedObject var viewModel: PlantDefenseViewModel
    #if os(iOS)
    @State private var showingSettings = false
    #endif

    var body: some View {
        #if os(iOS)
        // 内容壳不代管滚动；矮屏 / 横屏时自行滚动，避免草坪被压缩。
        GeometryReader { proxy in
            ScrollView(.vertical) {
                compactContent(width: proxy.size.width)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .popover(isPresented: $showingSettings, arrowEdge: .bottom) {
            PlantDefenseSettingsPanel(viewModel: viewModel)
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
        #else
        GeometryReader { proxy in
            desktopContent(width: proxy.size.width)
                .frame(minHeight: proxy.size.height, alignment: .top)
        }
        #endif
    }

    /// macOS 无头部：草坪占满剩余空间，植物栏留在下方；
    /// 开始/重开与暂停/继续在窗口工具栏。
    private func desktopContent(width: CGFloat) -> some View {
        let isWide = width >= 980
        let horizontalPadding: CGFloat = isWide ? 28 : 16
        let contentWidth = max(0, width - horizontalPadding * 2)
        let verticalPadding: CGFloat = isWide ? 26 : 14
        let spacing: CGFloat = isWide ? 18 : 14
        let boardMaxWidth: CGFloat = min(900, contentWidth)
        let controlWidth: CGFloat = min(560, contentWidth)

        return VStack(spacing: spacing) {
            LawnBoardView(viewModel: viewModel)
                .aspectRatio(
                    CGFloat(PlantDefenseEngine.columns) / CGFloat(PlantDefenseEngine.rows),
                    contentMode: .fit
                )
                .frame(maxWidth: boardMaxWidth, maxHeight: .infinity)
                .frame(maxWidth: .infinity)

            plantDeck
                .frame(maxWidth: controlWidth)

            #if os(iOS)
            commandBar
                .frame(maxWidth: controlWidth)
            #endif
        }
        .frame(width: min(1200, contentWidth))
        .frame(maxWidth: .infinity)
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, verticalPadding)
    }

    #if os(iOS)
    private func compactContent(width: CGFloat) -> some View {
        let contentWidth = max(0, width - 24)
        let controlWidth = min(560, contentWidth)

        return VStack(spacing: 12) {
            compactHeader
            compactBoard(width: contentWidth)
            plantDeck
                .frame(maxWidth: controlWidth)
            commandBar
                .frame(maxWidth: controlWidth)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
    }

    private var compactHeader: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("植物防线")
                    .font(.system(size: 34, weight: .heavy))
                Text(viewModel.message)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            Label(statusTitle, systemImage: statusIcon)
                .font(.subheadline.weight(.heavy))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, 12)
                .frame(height: 36)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                .overlay {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(.black.opacity(0.12))
                }
                .accessibilityLabel("当前状态，\(statusTitle)")

            Button {
                showingSettings.toggle()
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 16, weight: .semibold))
                    .frame(width: 36, height: 36)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 9))
                    .overlay {
                        RoundedRectangle(cornerRadius: 9).stroke(.black.opacity(0.12))
                    }
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("设置")
            .accessibilityHint("打开难度、战场信息和规则设置")
        }
        .frame(maxWidth: .infinity)
    }

    private func compactBoard(width: CGFloat) -> some View {
        let minimumCellSize: CGFloat = 44
        let minimumBoardWidth = minimumCellSize * CGFloat(PlantDefenseEngine.columns)
        let boardWidth = max(width, minimumBoardWidth)
        let boardHeight = boardWidth / CGFloat(PlantDefenseEngine.columns) * CGFloat(PlantDefenseEngine.rows)

        return Group {
            if width > 0 && boardWidth > width {
                ScrollView(.horizontal) {
                    LawnBoardView(viewModel: viewModel, overlayWidth: width)
                        .frame(width: boardWidth, height: boardHeight)
                }
            } else {
                LawnBoardView(viewModel: viewModel, overlayWidth: width)
                    .frame(width: boardWidth, height: boardHeight)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: boardHeight)
        .clipped()
    }

    private var statusTitle: String {
        switch viewModel.status {
        case .ready: "待命"
        case .playing: viewModel.progressText
        case .won: "防守成功"
        case .lost: "防线失守"
        }
    }

    private var statusIcon: String {
        switch viewModel.status {
        case .ready: "leaf"
        case .playing: "scope"
        case .won: "sparkles"
        case .lost: "exclamationmark.triangle"
        }
    }
    #endif

    /// 植物栏：种植物是核心玩法，常驻在草坪下方，横向排布、居中对齐。
    private var plantDeck: some View {
        HStack(spacing: 8) {
            sunPill

            ForEach(PlantKind.allCases) { kind in
                PlantDeckCard(
                    kind: kind,
                    isSelected: viewModel.selectedPlant == kind,
                    cooldownRatio: viewModel.cooldownRatio(for: kind),
                    canAfford: viewModel.sun >= kind.cost
                ) {
                    viewModel.selectPlant(kind)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(10)
        .panelStyle()
    }

    private var sunPill: some View {
        VStack(spacing: 2) {
            Text("\(viewModel.sun)")
                .font(.headline.monospacedDigit().weight(.heavy))
            Text("阳光")
                .font(.caption2.weight(.bold))
                .foregroundStyle(.secondary)
        }
        .frame(width: 46)
        .frame(maxHeight: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("阳光 \(viewModel.sun)")
    }

    #if os(iOS)
    /// iOS 的开始/重开与暂停/继续：留在植物栏下方；macOS 已移入窗口工具栏。
    private var commandBar: some View {
        HStack(spacing: 8) {
            Button {
                viewModel.newGame()
            } label: {
                Label(viewModel.canStart ? "开始" : "重开", systemImage: "play.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("toybox.plantdefense.newGame")
            .accessibilityLabel(viewModel.canStart ? "开始" : "重开")
            .accessibilityHint("开始或重新开始一局植物防线")

            Button {
                viewModel.pauseOrResume()
            } label: {
                Label(
                    viewModel.status == .playing ? "暂停" : "继续",
                    systemImage: viewModel.status == .playing ? "pause.fill" : "playpause.fill"
                )
                .frame(maxWidth: .infinity)
            }
            .accessibilityIdentifier("toybox.plantdefense.pause")
            .accessibilityLabel(viewModel.status == .playing ? "暂停" : "继续")
            .accessibilityHint("暂停或继续当前对局")
        }
        .controlSize(.large)
    }
    #endif
}

private struct PlantDeckCard: View {
    let kind: PlantKind
    let isSelected: Bool
    let cooldownRatio: Double
    let canAfford: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .fill(iconFill)
                    Text(kind.icon)
                        .font(.system(size: 18, weight: .heavy))
                        .foregroundStyle(.white)
                }
                .frame(width: 34, height: 34)
                .overlay(alignment: .topTrailing) {
                    if cooldownRatio > 0 {
                        CircularCooldown(progress: cooldownRatio)
                            .frame(width: 18, height: 18)
                    }
                }

                Text(kind.title)
                    .font(.caption.weight(.heavy))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Text("\(kind.cost) 阳光")
                    .font(.caption2.monospacedDigit().weight(.bold))
                    .foregroundStyle(canAfford ? Color.secondary : Color.red)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .padding(.horizontal, 6)
            .background(cardBackground, in: RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(
                        isSelected ? Color.plantDefenseAccent : Color.black.opacity(0.10),
                        lineWidth: isSelected ? 2 : 1
                    )
            }
            .contentShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("种植\(kind.title)，花费 \(kind.cost) 阳光")
        .accessibilityHint("双击选中这种植物")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : [.isButton])
    }

    private var cardBackground: Color {
        if isSelected { return Color.plantDefenseAccent.opacity(0.12) }
        return canAfford ? Color.white.opacity(0.22) : Color.red.opacity(0.07)
    }

    private var iconFill: Color {
        switch kind {
        case .sunflower: Color(red: 0.96, green: 0.68, blue: 0.20)
        case .peaShooter: Color(red: 0.18, green: 0.55, blue: 0.25)
        case .wallNut: Color(red: 0.55, green: 0.38, blue: 0.22)
        case .cherryBomb: Color(red: 0.73, green: 0.08, blue: 0.12)
        }
    }
}

private struct CircularCooldown: View {
    let progress: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.black.opacity(0.12), lineWidth: 4)
            Circle()
                .trim(from: 0, to: CGFloat(max(0, min(1, progress))))
                .stroke(Color.orange, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
    }
}

private struct LawnBoardView: View {
    @ObservedObject var viewModel: PlantDefenseViewModel
    var overlayWidth: CGFloat? = nil

    var body: some View {
        GeometryReader { proxy in
            let cellWidth = proxy.size.width / CGFloat(PlantDefenseEngine.columns)
            let cellHeight = proxy.size.height / CGFloat(PlantDefenseEngine.rows)

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(red: 0.41, green: 0.64, blue: 0.34))
                    .shadow(color: .black.opacity(0.16), radius: 28, y: 18)

                ForEach(0..<PlantDefenseEngine.rows, id: \.self) { row in
                    LawnRowBackground(row: row)
                        .frame(height: cellHeight)
                        .offset(y: CGFloat(row) * cellHeight)
                }

                gridOverlay(cellWidth: cellWidth, cellHeight: cellHeight)

                ForEach(0..<PlantDefenseEngine.rows, id: \.self) { row in
                    ForEach(0..<PlantDefenseEngine.columns, id: \.self) { col in
                        LawnCellView(
                            plant: viewModel.plantAt(row: row, col: col),
                            suns: viewModel.suns(at: row, col: col),
                            tokenScale: tokenScale(cellWidth: cellWidth, cellHeight: cellHeight),
                            onPlant: { viewModel.plant(at: LawnPoint(row: row, col: col)) },
                            onCollectSun: { viewModel.collectSun($0) }
                        )
                        .frame(width: cellWidth, height: cellHeight)
                        .offset(x: CGFloat(col) * cellWidth, y: CGFloat(row) * cellHeight)
                    }
                }

                ForEach(0..<PlantDefenseEngine.rows, id: \.self) { row in
                    ForEach(viewModel.projectiles(in: row)) { projectile in
                        ProjectileView()
                            .frame(width: 16, height: 16)
                            .position(
                                x: CGFloat(projectile.x + 0.5) * cellWidth,
                                y: CGFloat(row) * cellHeight + cellHeight * 0.45
                            )
                    }

                    ForEach(viewModel.zombies(in: row)) { zombie in
                        ZombieView(
                            zombie: zombie,
                            scale: tokenScale(cellWidth: cellWidth, cellHeight: cellHeight)
                        )
                            .frame(width: cellWidth * 0.72, height: cellHeight * 0.78)
                            .position(
                                x: CGFloat(zombie.x + 0.5) * cellWidth,
                                y: CGFloat(row) * cellHeight + cellHeight * 0.52
                            )
                    }
                }

                if viewModel.status != .playing {
                    overlayMessage
                        .frame(width: overlayWidth ?? proxy.size.width, height: proxy.size.height)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.black.opacity(0.14), lineWidth: 1)
            }
        }
    }

    private func tokenScale(cellWidth: CGFloat, cellHeight: CGFloat) -> CGFloat {
        #if os(iOS)
        min(1, min(cellWidth / 82, cellHeight / 100))
        #else
        1
        #endif
    }

    private func gridOverlay(cellWidth: CGFloat, cellHeight: CGFloat) -> some View {
        Path { path in
            for col in 1..<PlantDefenseEngine.columns {
                let x = CGFloat(col) * cellWidth
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: cellHeight * CGFloat(PlantDefenseEngine.rows)))
            }
            for row in 1..<PlantDefenseEngine.rows {
                let y = CGFloat(row) * cellHeight
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: cellWidth * CGFloat(PlantDefenseEngine.columns), y: y))
            }
        }
        .stroke(Color.white.opacity(0.18), lineWidth: 1)
    }

    private var overlayMessage: some View {
        ZStack {
            Color.black.opacity(0.16)
            VStack(spacing: 10) {
                Text(overlayTitle)
                    .font(.title.weight(.heavy))
                Text(viewModel.status == .ready ? "点击开始后种植植物，收集阳光，挡住所有波次。" : viewModel.message)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(18)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
        }
    }

    private var overlayTitle: String {
        switch viewModel.status {
        case .ready: "准备防守"
        case .playing: ""
        case .won: "防守成功"
        case .lost: "防线失守"
        }
    }
}

private struct LawnRowBackground: View {
    let row: Int

    var body: some View {
        Rectangle()
            .fill(row.isMultiple(of: 2) ? Color(red: 0.35, green: 0.60, blue: 0.30) : Color(red: 0.43, green: 0.68, blue: 0.36))
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Color.black.opacity(0.10))
                    .frame(height: 1)
            }
    }
}

private struct LawnCellView: View {
    let plant: PlantUnit?
    let suns: [FloatingSun]
    let tokenScale: CGFloat
    let onPlant: () -> Void
    let onCollectSun: (UUID) -> Void

    var body: some View {
        ZStack {
            Button(action: onPlant) {
                Rectangle()
                    .fill(Color.clear)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if let plant {
                PlantTokenView(plant: plant, scale: tokenScale)
                    .padding(10 * tokenScale)
            }

            ForEach(suns) { sun in
                Button {
                    onCollectSun(sun.id)
                } label: {
                    // 视觉保持 38 * scale 的小太阳，但点击热区固定 >= 44x44pt，
                    // 不随棋盘缩水。热区中心与视觉太阳同心，只比原先的
                    // 38 * scale 方形多覆盖几 pt 植物按钮区域（该按钮本就覆盖
                    // 整个格子，其余区域仍可点）。
                    SunToken(value: sun.value, scale: tokenScale)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .offset(x: 20 * tokenScale, y: -18 * tokenScale)
            }
        }
    }
}

private struct PlantTokenView: View {
    let plant: PlantUnit
    let scale: CGFloat

    var body: some View {
        VStack(spacing: 4 * scale) {
            ZStack {
                Circle()
                    .fill(fill)
                    .shadow(color: .black.opacity(0.18), radius: 6 * scale, y: 4 * scale)
                Text(plant.kind.icon)
                    .font(.system(size: 28 * scale, weight: .heavy))
                    .foregroundStyle(.white)
            }
            .frame(width: 54 * scale, height: 54 * scale)

            HealthBar(value: plant.health / plant.kind.maxHealth, tint: .plantDefenseAccent)
                .frame(width: 58 * scale, height: 6 * scale)
        }
    }

    private var fill: Color {
        switch plant.kind {
        case .sunflower: Color(red: 0.96, green: 0.68, blue: 0.20)
        case .peaShooter: Color(red: 0.18, green: 0.55, blue: 0.25)
        case .wallNut: Color(red: 0.55, green: 0.38, blue: 0.22)
        case .cherryBomb: Color(red: 0.73, green: 0.08, blue: 0.12)
        }
    }
}

private struct ZombieView: View {
    let zombie: ZombieUnit
    let scale: CGFloat

    var body: some View {
        VStack(spacing: 4 * scale) {
            ZStack {
                Capsule()
                    .fill(bodyColor)
                    .shadow(color: .black.opacity(0.20), radius: 8 * scale, y: 5 * scale)
                Text(icon)
                    .font(.system(size: 28 * scale, weight: .heavy))
                    .foregroundStyle(.white)
            }
            .frame(width: 58 * scale, height: 68 * scale)

            HealthBar(value: zombie.health / zombie.kind.maxHealth, tint: .red)
                .frame(width: 64 * scale, height: 6 * scale)
        }
    }

    private var icon: String {
        switch zombie.kind {
        case .basic: "Z"
        case .cone: "△"
        case .bucket: "▣"
        }
    }

    private var bodyColor: Color {
        switch zombie.kind {
        case .basic: Color(red: 0.35, green: 0.44, blue: 0.36)
        case .cone: Color(red: 0.71, green: 0.35, blue: 0.16)
        case .bucket: Color(red: 0.37, green: 0.40, blue: 0.45)
        }
    }
}

private struct ProjectileView: View {
    var body: some View {
        Circle()
            .fill(Color(red: 0.72, green: 0.95, blue: 0.33))
            .overlay {
                Circle().stroke(Color.black.opacity(0.16), lineWidth: 1)
            }
            .shadow(color: Color.green.opacity(0.45), radius: 8)
    }
}

private struct SunToken: View {
    let value: Int
    let scale: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(red: 1.0, green: 0.78, blue: 0.18))
                .shadow(color: Color.yellow.opacity(0.45), radius: 10 * scale)
            Text("\(value)")
                #if os(iOS)
                .font(.system(size: 11 * scale, weight: .heavy))
                #else
                .font(.caption2.weight(.heavy))
                #endif
                .foregroundStyle(.brown)
        }
        .frame(width: 38 * scale, height: 38 * scale)
    }
}

private struct HealthBar: View {
    let value: Double
    let tint: Color

    var body: some View {
        GeometryReader { proxy in
            Capsule()
                .fill(Color.black.opacity(0.18))
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(tint)
                        .frame(width: proxy.size.width * CGFloat(max(0, min(1, value))))
                }
        }
        .clipShape(Capsule())
    }
}