import SwiftUI

/// 游戏说明组件：展示游戏玩法说明（支持 macOS 和 iOS）
struct InstructionsView: View {
    @AppStorage("dotmine.lowReadingMode") private var lowReadingMode = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            title
            instructionsContent
            tutorialFlow
        }
        .padding(14)
        .background(MinesweeperStyle.panel, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(MinesweeperStyle.panelStroke, lineWidth: 1.5)
        )
    }

    // MARK: - Title

    private var title: some View {
        Text(lowReadingMode ? "玩法" : "游戏玩法说明")
            .font(.headline.weight(.heavy))
            .foregroundStyle(MinesweeperStyle.ink)
    }

    // MARK: - Instructions Content

    private var instructionsContent: some View {
        #if os(macOS)
        return macInstructions
        #else
        return iosInstructions
        #endif
    }

    // MARK: - macOS Instructions

    #if os(macOS)
    private var macInstructions: some View {
        HStack(alignment: .top, spacing: 20) {
            VStack(alignment: .leading, spacing: 4) {
                instructionRow(icon: "computermouse", text: lowReadingMode ? "打开" : "点击：打开草地")
                instructionRow(icon: "keyboard", text: lowReadingMode ? "插旗" : "Shift + 点击：插旗")
            }

            VStack(alignment: .leading, spacing: 4) {
                instructionRow(icon: "cursorarrow.click", text: lowReadingMode ? "取消旗" : "右键菜单：插旗/取消")
                instructionRow(icon: "star.fill", text: lowReadingMode ? "找安全" : "目标：找出安全草地")
            }
        }
        .font(.subheadline)
        .foregroundColor(.secondary)
    }
    #endif

    // MARK: - iOS Instructions

    #if os(iOS)
    private var iosInstructions: some View {
        VStack(alignment: .leading, spacing: 4) {
            instructionRow(icon: "hand.tap", text: lowReadingMode ? "打开" : "点击：打开草地")
            instructionRow(icon: "flag.fill", text: lowReadingMode ? "插旗" : "长按：插旗/取消")
            instructionRow(icon: "star.fill", text: lowReadingMode ? "找安全" : "目标：找出安全草地")
        }
        .font(.subheadline)
        .foregroundColor(.secondary)
    }
    #endif

    // MARK: - Helpers

    /// 生成一行带有图标的说明文字
    /// - Parameters:
    ///   - icon: SF Symbol 名称
    ///   - text: 说明文字内容
    private func instructionRow(icon: String, text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .frame(width: 20)
                .foregroundStyle(Color(red: 0.98, green: 0.62, blue: 0.20))
            Text(text)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var tutorialFlow: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(lowReadingMode ? "新手" : "新手教学")
                .font(.caption.weight(.heavy))
                .foregroundStyle(MinesweeperStyle.ink)

            ForEach(MinesweeperTutorialFlow.steps.prefix(3), id: \.id) { step in
                instructionRow(
                    icon: "sparkles",
                    text: lowReadingMode ? step.title : "\(step.title)：\(step.shortInstruction)"
                )
            }
        }
        .font(.caption)
        .foregroundColor(.secondary)
    }
}

// MARK: - Preview

#if os(macOS)
#Preview("Instructions macOS") {
    InstructionsView()
        .frame(width: 500)
        .padding()
}
#else
#Preview("Instructions iOS") {
    InstructionsView()
}
#endif
