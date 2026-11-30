import Foundation
import Testing

@testable import PluginXiangqiPod

/// 合规闸门规格：每个未来能力所需产物齐全
@Suite("XiangqiComplianceGateSpec / 合规闸门")
struct XiangqiComplianceGateSpecTests {
    @Test("四项未来能力全部声明齐全的必需产物")
    func everyGateRequiresAllArtifacts() {
        let gates = XiangqiComplianceGateSpec.futureCapabilities

        #expect(gates.count == XiangqiFutureCapability.allCases.count)
        for gate in gates {
            #expect(gate.mustShipBehindParentGate)
            #expect(gate.prohibitedInFirstRelease)
            #expect(gate.requiredArtifacts.count == XiangqiComplianceGateSpec.requiredArtifacts.count)
            #expect(XiangqiComplianceGateSpec.missingArtifacts(for: gate).isEmpty)
            #expect(!gate.userFacingName.isEmpty)
        }
    }

    @Test("首发版本禁止网络访问，且合并前必须更新文档与测试")
    func releasePolicyBlocksNetworkAndDemandsDocs() {
        let policy = XiangqiComplianceGateSpec.releasePolicy

        #expect(policy.firstReleaseNetworkAccessAllowed == false)
        #expect(policy.requiresParentGateBeforeAdultEntry)
        #expect(policy.requiresDocumentationUpdateBeforeCapabilityMerge)
        #expect(policy.requiresTestUpdateBeforeCapabilityMerge)
    }

    @Test("必需产物包含隐私、家长与儿童安全材料")
    func requiredArtifactsIncludeSafetyDocuments() {
        let artifacts = Set(XiangqiComplianceGateSpec.requiredArtifacts)

        #expect(artifacts.contains(.privacySummary))
        #expect(artifacts.contains(.parentGuide))
        #expect(artifacts.contains(.childSafetyGuide))
        #expect(artifacts.contains(.appStorePrivacyAnswers))
        #expect(artifacts.contains(.offlineReadinessTests))
        #expect(artifacts.contains(.parentGateTests))
        #expect(artifacts.contains(.releaseReviewNotes))
        #expect(artifacts.count == XiangqiComplianceArtifact.allCases.count)
    }
}

/// 多儿童档案方案评估（当前版本明确延后）
@Suite("XiangqiChildProfileAssessment / 档案方案")
struct XiangqiChildProfileAssessmentTests {
    @Test("1.0 版本明确延后多档案并给出理由")
    func releaseDecisionIsDeferredWithRationale() {
        let decision = XiangqiChildProfileAssessment.releaseDecision

        #expect(decision.version == "1.0")
        #expect(decision.recommendation == .deferred)
        #expect(!decision.rationale.isEmpty)
        #expect(!decision.requiredBeforeAdoption.isEmpty)
    }

    @Test("档案上限为 4，允许与禁止的标识符不重叠")
    func profileLimitsAreDisjoint() {
        let limits = XiangqiChildProfileAssessment.proposedLimits

        #expect(limits.maximumLocalProfiles == 4)
        #expect(limits.requiresParentGateForExport)

        let allowed = Set(limits.allowedIdentifiers)
        let forbidden = Set(limits.forbiddenIdentifiers)

        #expect(allowed.isDisjoint(with: forbidden))
        #expect(allowed == [.avatar, .color, .localNickname])
        #expect(forbidden == [.realName, .birthdate, .account, .preciseAge])
    }

    @Test("受影响数据域覆盖全部本地进度类型")
    func affectedScopesCoverLocalProgress() {
        let scopes = Set(XiangqiChildProfileAssessment.affectedDataScopes)

        #expect(scopes == Set(XiangqiChildProfileDataScope.allCases))
        #expect(scopes.contains(.academyProgress))
        #expect(scopes.contains(.localStats))
        #expect(scopes.contains(.badges))
        #expect(scopes.contains(.themeUnlocks))
        #expect(scopes.contains(.currentGame))
    }

    @Test("测试闸门包含隔离、迁移、损坏恢复、离线与文档")
    func requiredTestGatesCoverKeyRisks() {
        let gateIDs = Set(XiangqiChildProfileAssessment.requiredTestGates.map(\.id))

        #expect(gateIDs == ["profile-isolation", "single-profile-migration", "corrupt-profile-recovery", "offline-only", "parent-docs"])
        #expect(XiangqiChildProfileAssessment.requiredTestGates.allSatisfy { !$0.requirement.isEmpty })
    }
}
