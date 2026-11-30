import SwiftUI

struct MinesweeperLevelMapView: View {
    let activeLevelID: String?
    let onStart: (MinesweeperLevelPlayPlan) -> Void

    @State private var progress = MinesweeperLevelProgressStore.load()

    private var chapters: [(id: String, levels: [MinesweeperLevelDefinition])] {
        Dictionary(grouping: MinesweeperLevelCatalog.allLevels, by: \.chapterID)
            // id 带主题前缀（grass- / cart- …），按字符串排会把序号打乱；
            // 地图节点必须按关卡数字序号升序。
            .map { (id: $0.key, levels: $0.value.sorted { levelSortKey($0.id) < levelSortKey($1.id) }) }
            .sorted { chapterSortKey($0.id) < chapterSortKey($1.id) }
    }

    private func levelSortKey(_ levelID: String) -> Int {
        Int(levelNumber(levelID)) ?? 0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Label("矿场地图", systemImage: "map.fill")
                    .font(.subheadline.weight(.heavy))
                    .foregroundStyle(MinesweeperStyle.ink)

                Spacer(minLength: 0)

                Label("\(progress.completedLevelCount)/\(MinesweeperLevelCatalog.allLevels.count)", systemImage: "star.fill")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Color(red: 0.56, green: 0.36, blue: 0.05))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(red: 1.0, green: 0.88, blue: 0.42), in: Capsule())
            }

            // 章节横排收成一条横向滚动条：地图只作导航，不抢棋盘的视觉重心。
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 18) {
                    ForEach(chapters, id: \.id) { chapter in
                        chapterStrip(chapter)
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(MinesweeperStyle.panel, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(MinesweeperStyle.panelStroke, lineWidth: 2)
        )
    }

    private func chapterStrip(_ chapter: (id: String, levels: [MinesweeperLevelDefinition])) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(chapterTitle(chapter.id))
                .font(.caption2.weight(.heavy))
                .foregroundStyle(MinesweeperStyle.ink.opacity(0.72))

            HStack(spacing: 8) {
                ForEach(chapter.levels, id: \.id) { level in
                    levelNode(level)
                }
            }
        }
    }

    private func levelNode(_ level: MinesweeperLevelDefinition) -> some View {
        let result = progress.levelResults[level.id]
        let selected = activeLevelID == level.id

        return Menu {
            Button {
                if let plan = MinesweeperLevelCatalog.playPlan(levelID: level.id) {
                    onStart(plan)
                }
            } label: {
                Label("开始", systemImage: "play.fill")
            }

            if level.isSkippable {
                Button {
                    skip(level)
                } label: {
                    Label("跳过", systemImage: "forward.fill")
                }
            }
        } label: {
            VStack(spacing: 3) {
                ZStack {
                    Circle()
                        .fill(nodeColor(level: level, result: result, selected: selected))
                        .frame(width: 34, height: 34)
                        .overlay(Circle().stroke(Color.white.opacity(0.9), lineWidth: selected ? 3 : 2))

                    Image(systemName: nodeSymbol(level: level, result: result))
                        .font(.system(size: 14, weight: .heavy))
                        .foregroundStyle(Color.white)
                }

                Text(levelNumber(level.id))
                    .font(.system(size: 9, weight: .heavy))
                    .foregroundStyle(MinesweeperStyle.ink.opacity(0.72))
                    .lineLimit(1)
            }
            .frame(width: 42, height: 52)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel(level: level, result: result))
    }

    private func skip(_ level: MinesweeperLevelDefinition) {
        progress.record(MinesweeperLevelResult(
            levelID: level.id,
            chapterID: level.chapterID,
            completed: false,
            skipped: true,
            stars: 0,
            bestTime: nil
        ))
        try? MinesweeperLevelProgressStore.save(progress)
    }

    private func nodeColor(
        level: MinesweeperLevelDefinition,
        result: MinesweeperLevelResult?,
        selected: Bool
    ) -> Color {
        if selected { return Color(red: 0.24, green: 0.52, blue: 0.95) }
        if result?.completed == true { return Color(red: 0.95, green: 0.67, blue: 0.16) }
        if result?.skipped == true { return Color(red: 0.58, green: 0.63, blue: 0.68) }
        switch level.kind {
        case .tutorial: return Color(red: 0.33, green: 0.74, blue: 0.48)
        case .parentChallenge: return Color(red: 0.80, green: 0.38, blue: 0.71)
        case .freePractice: return Color(red: 0.21, green: 0.66, blue: 0.72)
        default: return Color(red: 0.45, green: 0.58, blue: 0.91)
        }
    }

    private func nodeSymbol(level: MinesweeperLevelDefinition, result: MinesweeperLevelResult?) -> String {
        if result?.completed == true { return "star.fill" }
        if result?.skipped == true { return "forward.fill" }
        switch level.kind {
        case .tutorial: return "leaf.fill"
        case .flagging: return "flag.fill"
        case .reasoning: return "lightbulb.fill"
        case .parentChallenge: return "person.2.fill"
        case .freePractice: return "sparkles"
        default: return "circle.grid.2x2.fill"
        }
    }

    private func accessibilityLabel(
        level: MinesweeperLevelDefinition,
        result: MinesweeperLevelResult?
    ) -> String {
        let state = result?.completed == true ? "已完成" : (result?.skipped == true ? "已跳过" : "未完成")
        return "\(level.title)，\(state)，\(level.rows) 乘 \(level.cols)，\(level.surprisePoints) 个惊喜点"
    }

    private func chapterTitle(_ chapterID: String) -> String {
        switch chapterID {
        case "chapter-1": return "星星草地"
        case "chapter-2": return "泡泡浅矿"
        case "chapter-3": return "彩虹矿脉"
        case "chapter-4": return "月光洞口"
        case "chapter-5": return "星光矿车站"
        default: return "矿场 \(chapterSortKey(chapterID))"
        }
    }

    private func chapterSortKey(_ chapterID: String) -> Int {
        Int(chapterID.split(separator: "-").last ?? "0") ?? 0
    }

    private func levelNumber(_ levelID: String) -> String {
        levelID.split(separator: "-").first { $0.allSatisfy(\.isNumber) }.map(String.init) ?? "?"
    }
}

extension MinesweeperLevelPlayPlan {
    var nearestDifficulty: Difficulty {
        switch (rows, cols, surprisePoints) {
        case (...5, ...5, ...3): return .littleSprout
        case (...6, ...6, ...5): return .littleSprout
        case (...8, ...8, ...8): return .sprout
        case (...9, ...9, ...12): return .rainbow
        case (...10, ...10, ...18): return .star
        default: return .trailblazer
        }
    }

    var ambientCue: MinesweeperAmbientCue {
        if levelID.contains("shallow") { return .bubbleMine }
        if levelID.contains("rainbow") { return .rainbowVein }
        if levelID.contains("moon") { return .moonCave }
        if levelID.contains("cart") { return .cartStation }
        if levelID.contains("grass") { return .starGrass }
        return .gentleMeadow
    }
}
