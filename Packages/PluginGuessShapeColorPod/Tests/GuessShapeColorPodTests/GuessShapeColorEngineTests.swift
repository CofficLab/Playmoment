import Foundation
import Testing

@testable import PluginGuessShapeColorPod

/// 题库数据完整性与选题策略
@Suite("GuessShapeColorEngine / 题库与选题")
struct GuessShapeColorEngineTests {
    @Test("题库非空且条目 id 唯一")
    func itemIDsAreUnique() {
        #expect(!GuessShapeColorEngine.items.isEmpty)
        let ids = GuessShapeColorEngine.items.map(\.id)
        #expect(Set(ids).count == ids.count, "题库存在重复 id")
    }

    @Test("每条题目都有名称、分类、颜色、形状与提示")
    func everyItemIsFullyDescribed() {
        for item in GuessShapeColorEngine.items {
            #expect(!item.name.isEmpty, "\(item.id) 缺少名称")
            #expect(!item.icon.isEmpty, "\(item.id) 缺少图标")
            #expect(!item.category.isEmpty, "\(item.id) 缺少分类")
            #expect(!item.colorName.isEmpty, "\(item.id) 缺少颜色描述")
            #expect(!item.shapeName.isEmpty, "\(item.id) 缺少形状描述")
            #expect(!item.useHint.isEmpty, "\(item.id) 缺少使用提示")
            #expect(!item.keywords.isEmpty, "\(item.id) 缺少关键词")
            #expect(!item.focus.isEmpty, "\(item.id) 缺少学习目标")
        }
    }

    @Test("关键词不重复且均非空")
    func keywordsAreNonEmptyAndUnique() {
        for item in GuessShapeColorEngine.items {
            for keyword in item.keywords {
                #expect(!keyword.isEmpty, "\(item.id) 存在空关键词")
            }
            #expect(
                Set(item.keywords).count == item.keywords.count,
                "\(item.id) 的关键词存在重复：\(item.keywords)"
            )
        }
    }

    @Test("主题色为 6 位十六进制")
    func hexColorsAreWellFormed() {
        let hex = CharacterSet(charactersIn: "0123456789ABCDEF")
        for item in GuessShapeColorEngine.items {
            #expect(item.bodyHex.count == 6, "\(item.id) 的 bodyHex 长度异常")
            #expect(item.accentHex.count == 6, "\(item.id) 的 accentHex 长度异常")
            #expect(
                item.bodyHex.unicodeScalars.allSatisfy { hex.contains($0) },
                "\(item.id) 的 bodyHex 含非十六进制字符：\(item.bodyHex)"
            )
            #expect(
                item.accentHex.unicodeScalars.allSatisfy { hex.contains($0) },
                "\(item.id) 的 accentHex 含非十六进制字符：\(item.accentHex)"
            )
        }
    }

    @Test("排除最近题目后不会重复选中")
    func nextItemAvoidsExcludedIDs() {
        let excluded = GuessShapeColorEngine.items.prefix(5).map(\.id)
        let next = GuessShapeColorEngine.nextItem(excluding: excluded)
        #expect(!excluded.contains(next.id))
        #expect(GuessShapeColorEngine.items.contains { $0.id == next.id })
    }

    @Test("全部题目都被排除时回退到完整题库")
    func nextItemFallsBackWhenEverythingExcluded() {
        let allIDs = GuessShapeColorEngine.items.map(\.id)
        let next = GuessShapeColorEngine.nextItem(excluding: allIDs)
        #expect(GuessShapeColorEngine.items.contains { $0.id == next.id })
    }

    @Test("没有排除项时仍返回题库中的条目")
    func nextItemWithoutExclusionsStaysInLibrary() {
        let next = GuessShapeColorEngine.nextItem(excluding: [])
        #expect(GuessShapeColorEngine.items.contains { $0.id == next.id })
    }

    @Test("题目覆盖多个分类，便于切换玩法")
    func itemsCoverMultipleCategories() {
        let categories = Set(GuessShapeColorEngine.items.map(\.category))
        #expect(categories.count >= 4, "分类过少：\(categories.sorted())")
    }
}
