import CoreGraphics

enum XiangqiBoardVisualSpec {
    static let legalTargetSymbol = "sparkle"
    static let reviewTargetSymbol = "eye.fill"
    static let lastMoveDashSegments: [CGFloat] = [0.16, 0.10]

    static func boardLineWidth(highContrast: Bool) -> CGFloat {
        highContrast ? 1.8 : 1.2
    }

    static func pieceStrokeWidth(selected: Bool, highContrast: Bool) -> CGFloat {
        if selected { return highContrast ? 5 : 4 }
        return highContrast ? 3 : 2
    }

    static func targetOutlineWidth(highContrast: Bool) -> CGFloat {
        highContrast ? 3 : 2
    }

    static func usesShapeAndSymbolMarkers(differentiateWithoutColor: Bool, highContrast: Bool) -> Bool {
        differentiateWithoutColor || highContrast
    }
}
