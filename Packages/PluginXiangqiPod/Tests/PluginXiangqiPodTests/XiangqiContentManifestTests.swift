import Foundation
import Testing

@testable import PluginXiangqiPod

/// 内容清单与音频目录：离线内容契约。
///
/// 清单是「离线、无广告、儿童安全」承诺的机器可读部分，
/// 音频目录必须与之对齐（命名前缀一致、示例资源真实存在）。
@Suite("XiangqiContentManifest / 内容清单与音频目录")
struct XiangqiContentManifestTests {
    @Test("美术资源命名：示例全部符合前缀且模式包含前缀")
    func artAssetNaming() {
        let rule = XiangqiContentManifest.artAssetNaming

        #expect(!rule.examples.isEmpty)
        #expect(rule.pattern.contains(rule.prefix))
        for example in rule.examples {
            #expect(example.hasPrefix(rule.prefix + "_"), "示例 \(example) 不符合命名前缀")
        }
    }

    @Test("音频资源命名：示例全部符合前缀且模式包含前缀")
    func audioAssetNaming() {
        let rule = XiangqiContentManifest.audioAssetNaming

        #expect(!rule.examples.isEmpty)
        #expect(rule.pattern.contains(rule.prefix))
        for example in rule.examples {
            #expect(example.hasPrefix(rule.prefix + "_"), "示例 \(example) 不符合命名前缀")
        }
    }

    @Test("QA 清单：id 唯一、文案非空")
    func qaChecklistIsWellFormed() {
        let checklist = XiangqiContentManifest.qaChecklist

        #expect(!checklist.isEmpty)
        #expect(Set(checklist.map(\.id)).count == checklist.count)
        #expect(checklist.allSatisfy { !$0.text.isEmpty })
        // 离线安全是首发承诺，必须在清单里
        #expect(checklist.map(\.id).contains("offline-safe"))
    }

    @Test("季节内容模板：QA 门槛与清单一致，必填字段包含离线与版本")
    func seasonalTemplateReferencesChecklist() {
        let template = XiangqiContentManifest.seasonalThemeTemplate

        #expect(template.qaGateIDs == XiangqiContentManifest.qaChecklist.map(\.id))
        #expect(template.requiredFields.contains("offlineOnly"))
        #expect(template.requiredFields.contains("contentVersion"))
        #expect(!XiangqiContentManifest.huluPlanetContentVersion.isEmpty)
    }

    @Test("音频目录：事件与循环资源名唯一且遵循清单命名前缀")
    func audioCatalogAlignsWithManifest() {
        let required = XiangqiAudioCatalog.requiredAssetNames

        #expect(required.count == XiangqiAudioEvent.allCases.count + XiangqiAudioLoop.allCases.count)
        #expect(Set(required).count == required.count)
        let prefix = XiangqiContentManifest.audioAssetNaming.prefix + "_"
        #expect(required.allSatisfy { $0.hasPrefix(prefix) })
        #expect(XiangqiAudioCatalog.fileExtension == "wav")
    }

    @Test("清单里的音频示例都真实存在于目录中")
    func manifestAudioExamplesExistInCatalog() {
        let catalog = Set(XiangqiAudioCatalog.requiredAssetNames)
        for example in XiangqiContentManifest.audioAssetNaming.examples {
            #expect(catalog.contains(example), "清单示例 \(example) 不在音频目录里")
        }
    }

    @Test("每个音频事件与循环都有无障碍用途/标题")
    func audioEntriesHaveReadableNames() {
        #expect(XiangqiAudioEvent.allCases.allSatisfy { !$0.accessibilityPurpose.isEmpty })
        #expect(XiangqiAudioLoop.allCases.allSatisfy { !$0.title.isEmpty })
        #expect(XiangqiAudioLoop.allCases.allSatisfy { $0.defaultVolumeScale > 0 && $0.defaultVolumeScale <= 1 })
    }

    @Test("音量夹取：越界与非有限值都回落到合法区间")
    func audioVolumeClamping() {
        #expect(XiangqiAudioSettings.clampedVolume(-0.5) == 0)
        #expect(XiangqiAudioSettings.clampedVolume(0) == 0)
        #expect(XiangqiAudioSettings.clampedVolume(0.3) == 0.3)
        #expect(XiangqiAudioSettings.clampedVolume(1.5) == 1)
        #expect(XiangqiAudioSettings.clampedVolume(.nan) == 0.65)
        #expect(XiangqiAudioSettings.clampedVolume(.infinity) == 0.65)

        // 构造器同样夹取
        #expect(XiangqiAudioSettings(volume: 2).volume == 1)
        #expect(XiangqiAudioSettings().volume == 0.65)
        #expect(XiangqiAudioSettings().respectsSystemSilence)
        #expect(!XiangqiAudioSettings().isMuted)
    }
}
