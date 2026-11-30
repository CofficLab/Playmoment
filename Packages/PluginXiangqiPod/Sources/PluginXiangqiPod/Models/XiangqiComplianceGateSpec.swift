import Foundation

enum XiangqiComplianceGateSpec {
    static let futureCapabilities: [XiangqiFutureCapabilityGate] = [
        gate(.purchase, "购买或订阅"),
        gate(.iCloud, "iCloud 或跨设备同步"),
        gate(.remoteConfig, "远程配置或在线内容开关"),
        gate(.externalLink, "外部链接、网页或跳转到其他 App")
    ]

    static let requiredArtifacts: [XiangqiComplianceArtifact] = [
        .privacySummary,
        .parentGuide,
        .childSafetyGuide,
        .appStorePrivacyAnswers,
        .offlineReadinessTests,
        .parentGateTests,
        .releaseReviewNotes
    ]

    static let releasePolicy = XiangqiComplianceReleasePolicy(
        firstReleaseNetworkAccessAllowed: false,
        requiresParentGateBeforeAdultEntry: true,
        requiresDocumentationUpdateBeforeCapabilityMerge: true,
        requiresTestUpdateBeforeCapabilityMerge: true
    )

    static func missingArtifacts(for gate: XiangqiFutureCapabilityGate) -> [XiangqiComplianceArtifact] {
        requiredArtifacts.filter { !gate.requiredArtifacts.contains($0) }
    }

    private static func gate(
        _ capability: XiangqiFutureCapability,
        _ userFacingName: String
    ) -> XiangqiFutureCapabilityGate {
        XiangqiFutureCapabilityGate(
            capability: capability,
            userFacingName: userFacingName,
            mustShipBehindParentGate: true,
            requiredArtifacts: requiredArtifacts,
            prohibitedInFirstRelease: true
        )
    }
}

struct XiangqiFutureCapabilityGate: Codable, Equatable, Identifiable {
    var id: XiangqiFutureCapability { capability }
    let capability: XiangqiFutureCapability
    let userFacingName: String
    let mustShipBehindParentGate: Bool
    let requiredArtifacts: [XiangqiComplianceArtifact]
    let prohibitedInFirstRelease: Bool
}

enum XiangqiFutureCapability: String, Codable, Equatable, CaseIterable {
    case externalLink
    case iCloud
    case purchase
    case remoteConfig
}

enum XiangqiComplianceArtifact: String, Codable, Equatable, CaseIterable {
    case appStorePrivacyAnswers
    case childSafetyGuide
    case offlineReadinessTests
    case parentGateTests
    case parentGuide
    case privacySummary
    case releaseReviewNotes
}

struct XiangqiComplianceReleasePolicy: Codable, Equatable {
    let firstReleaseNetworkAccessAllowed: Bool
    let requiresParentGateBeforeAdultEntry: Bool
    let requiresDocumentationUpdateBeforeCapabilityMerge: Bool
    let requiresTestUpdateBeforeCapabilityMerge: Bool
}
