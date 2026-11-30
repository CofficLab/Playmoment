import Foundation
import Testing

@testable import PluginXiangqiPod

/// 无障碍规格：触控目标、主控件标签与低阅读文案映射。
///
/// 低阅读模式把状态/提示长文案映射成儿童短句，映射表一旦漏分支，
/// 儿童端就会直接看到成人文案。
@Suite("XiangqiAccessibilitySpec / 无障碍规格")
struct XiangqiAccessibilitySpecTests {
    @Test("最小触控目标不低于 44pt（Apple HIG）")
    func minimumTouchTarget() {
        #expect(XiangqiAccessibilitySpec.minimumTouchTarget >= 44)
    }

    @Test("主控件标签非空且无重复")
    func mainControlLabelsAreUnique() {
        let labels = XiangqiAccessibilitySpec.mainControlLabels

        #expect(!labels.isEmpty)
        #expect(labels.allSatisfy { !$0.isEmpty })
        #expect(Set(labels).count == labels.count)
        #expect(XiangqiAccessibilitySpec.hasMainControlLabel("新局"))
        #expect(!XiangqiAccessibilitySpec.hasMainControlLabel("不存在的控件"))
    }

    @Test("低阅读状态文案：每个关键词分支都有对应短句")
    func lowReadingStatusMapping() {
        #expect(XiangqiAccessibilitySpec.lowReadingStatus(from: "电脑正在思考") == "电脑想想")
        #expect(XiangqiAccessibilitySpec.lowReadingStatus(from: "观察一下棋盘") == "看一看")
        #expect(XiangqiAccessibilitySpec.lowReadingStatus(from: "双方平局") == "一起看看")
        #expect(XiangqiAccessibilitySpec.lowReadingStatus(from: "完成这一局") == "完成啦")
        #expect(XiangqiAccessibilitySpec.lowReadingStatus(from: "轮到小黑走棋") == "黑方走")
        #expect(XiangqiAccessibilitySpec.lowReadingStatus(from: "轮到小红走棋") == "红方走")
        // 无关键词时兜底为红方走
        #expect(XiangqiAccessibilitySpec.lowReadingStatus(from: "任意其他文案") == "红方走")
    }

    @Test("低阅读提示文案：危险、点亮、复盘、徽章、轮次与将军分支")
    func lowReadingGuidanceMapping() {
        #expect(XiangqiAccessibilitySpec.lowReadingGuidance(from: "这颗棋不安全") == "先保护小将军")
        #expect(XiangqiAccessibilitySpec.lowReadingGuidance(from: "这里有危险") == "先保护小将军")
        #expect(XiangqiAccessibilitySpec.lowReadingGuidance(from: "点一颗棋子") == "点棋子，看星星")
        #expect(XiangqiAccessibilitySpec.lowReadingGuidance(from: "点亮可走位置") == "点棋子，看星星")
        #expect(XiangqiAccessibilitySpec.lowReadingGuidance(from: "复盘看看") == "看刚才一步")
        #expect(XiangqiAccessibilitySpec.lowReadingGuidance(from: "小脚印") == "看刚才一步")
        #expect(XiangqiAccessibilitySpec.lowReadingGuidance(from: "获得徽章") == "星星亮啦")
        #expect(XiangqiAccessibilitySpec.lowReadingGuidance(from: "星星奖励") == "星星亮啦")
        #expect(XiangqiAccessibilitySpec.lowReadingGuidance(from: "轮到小黑") == "黑方走")
        #expect(XiangqiAccessibilitySpec.lowReadingGuidance(from: "轮到小红") == "红方走")
        #expect(XiangqiAccessibilitySpec.lowReadingGuidance(from: "将军！") == "小将军危险")
        // 无关键词时给出温和兜底
        #expect(XiangqiAccessibilitySpec.lowReadingGuidance(from: "随便一句") == "慢慢看，再走棋")
    }
}
