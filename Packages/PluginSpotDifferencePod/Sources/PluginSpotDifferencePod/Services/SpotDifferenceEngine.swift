import Foundation

enum SpotDifferenceEngine {
    static let levels: [SpotLevel] = [
        SpotLevel(
            id: "garden",
            title: "花园下午",
            theme: "自然",
            difficulty: .easy,
            leftElements: [
                e("sun", .circle, "", 0.82, 0.18, 0.13, 0.13, "F6C453"),
                e("tree", .triangle, "", 0.20, 0.46, 0.18, 0.24, "4F9D5D"),
                e("trunk", .rectangle, "", 0.20, 0.63, 0.06, 0.16, "8B5A3C"),
                e("flower1", .star, "", 0.48, 0.62, 0.09, 0.09, "E9588D"),
                e("flower2", .star, "", 0.63, 0.60, 0.08, 0.08, "7A6DF0"),
                e("stone", .capsule, "", 0.73, 0.78, 0.14, 0.07, "9AA1A8")
            ],
            rightElements: [
                e("sun", .circle, "", 0.82, 0.18, 0.13, 0.13, "F6C453"),
                e("tree", .triangle, "", 0.20, 0.46, 0.18, 0.24, "4F9D5D"),
                e("trunk", .rectangle, "", 0.20, 0.63, 0.06, 0.16, "8B5A3C"),
                e("flower1", .star, "", 0.48, 0.62, 0.09, 0.09, "F6C453"),
                e("flower2", .star, "", 0.68, 0.60, 0.08, 0.08, "7A6DF0"),
                e("stone", .capsule, "", 0.73, 0.78, 0.10, 0.06, "9AA1A8")
            ],
            differences: [
                d("garden-color", "花朵颜色不同", .color, .right, 0.48, 0.62, 0.07),
                d("garden-position", "紫花位置不同", .position, .right, 0.68, 0.60, 0.07),
                d("garden-size", "石头大小不同", .size, .right, 0.73, 0.78, 0.08)
            ]
        ),
        SpotLevel(
            id: "playroom",
            title: "玩具房间",
            theme: "玩具",
            difficulty: .normal,
            leftElements: [
                e("ball", .circle, "球", 0.22, 0.70, 0.15, 0.15, "4D8BE8"),
                e("block1", .rectangle, "", 0.45, 0.68, 0.13, 0.13, "E95D44"),
                e("block2", .rectangle, "", 0.55, 0.56, 0.12, 0.12, "F0B84D"),
                e("kite", .triangle, "", 0.73, 0.32, 0.18, 0.18, "6EC28F"),
                e("car", .capsule, "车", 0.70, 0.78, 0.20, 0.09, "7D6BEA"),
                e("star", .star, "", 0.30, 0.30, 0.10, 0.10, "F6D65B")
            ],
            rightElements: [
                e("ball", .circle, "球", 0.22, 0.70, 0.15, 0.15, "4D8BE8"),
                e("block1", .rectangle, "", 0.45, 0.68, 0.13, 0.13, "E95D44"),
                e("block2", .rectangle, "", 0.55, 0.56, 0.12, 0.12, "7ACB7A"),
                e("kite", .triangle, "", 0.75, 0.26, 0.18, 0.18, "6EC28F"),
                e("car", .capsule, "车", 0.70, 0.78, 0.16, 0.09, "7D6BEA")
            ],
            differences: [
                d("playroom-color", "积木颜色不同", .color, .right, 0.55, 0.56, 0.08),
                d("playroom-missing", "星星少了", .missing, .left, 0.30, 0.30, 0.08),
                d("playroom-position", "风筝位置不同", .position, .right, 0.75, 0.26, 0.09),
                d("playroom-size", "小车长度不同", .size, .right, 0.70, 0.78, 0.10)
            ]
        ),
        SpotLevel(
            id: "kitchen",
            title: "早餐桌",
            theme: "生活",
            difficulty: .normal,
            leftElements: [
                e("plate", .circle, "", 0.34, 0.62, 0.26, 0.16, "EDE7D8"),
                e("egg", .circle, "", 0.32, 0.60, 0.09, 0.07, "F6C453"),
                e("cup", .rectangle, "杯", 0.68, 0.43, 0.13, 0.17, "5CB5AA"),
                e("spoon", .capsule, "", 0.55, 0.74, 0.22, 0.04, "B8C0CC"),
                e("bread", .rectangle, "", 0.25, 0.36, 0.16, 0.12, "D59B55"),
                e("berry", .circle, "", 0.47, 0.50, 0.05, 0.05, "D94A61")
            ],
            rightElements: [
                e("plate", .circle, "", 0.34, 0.62, 0.26, 0.16, "EDE7D8"),
                e("egg", .circle, "", 0.32, 0.60, 0.09, 0.07, "F6C453"),
                e("cup", .rectangle, "杯", 0.68, 0.43, 0.13, 0.17, "E96A4A"),
                e("spoon", .capsule, "", 0.58, 0.74, 0.22, 0.04, "B8C0CC"),
                e("bread", .rectangle, "", 0.25, 0.36, 0.13, 0.10, "D59B55")
            ],
            differences: [
                d("kitchen-cup", "杯子颜色不同", .color, .right, 0.68, 0.43, 0.09),
                d("kitchen-spoon", "勺子位置不同", .position, .right, 0.58, 0.74, 0.09),
                d("kitchen-bread", "面包大小不同", .size, .right, 0.25, 0.36, 0.09),
                d("kitchen-berry", "红色小果少了", .missing, .left, 0.47, 0.50, 0.06)
            ]
        ),
        SpotLevel(
            id: "street",
            title: "街边小路",
            theme: "交通",
            difficulty: .hard,
            leftElements: [
                e("car", .capsule, "车", 0.25, 0.72, 0.22, 0.10, "E95D44"),
                e("wheel1", .circle, "", 0.18, 0.78, 0.05, 0.05, "2E3440"),
                e("wheel2", .circle, "", 0.32, 0.78, 0.05, 0.05, "2E3440"),
                e("sign", .rectangle, "", 0.68, 0.45, 0.10, 0.22, "6B7C93"),
                e("sign-top", .circle, "", 0.68, 0.31, 0.12, 0.12, "F6C453"),
                e("cloud1", .capsule, "", 0.28, 0.20, 0.18, 0.08, "F2F4F7"),
                e("cloud2", .capsule, "", 0.55, 0.17, 0.16, 0.07, "F2F4F7")
            ],
            rightElements: [
                e("car", .capsule, "车", 0.28, 0.72, 0.22, 0.10, "E95D44"),
                e("wheel1", .circle, "", 0.21, 0.78, 0.05, 0.05, "2E3440"),
                e("wheel2", .circle, "", 0.35, 0.78, 0.05, 0.05, "2E3440"),
                e("sign", .rectangle, "", 0.68, 0.45, 0.10, 0.22, "6B7C93"),
                e("sign-top", .triangle, "", 0.68, 0.31, 0.12, 0.12, "F6C453"),
                e("cloud1", .capsule, "", 0.28, 0.20, 0.18, 0.08, "F2F4F7"),
                e("cloud2", .capsule, "", 0.55, 0.17, 0.13, 0.06, "F2F4F7")
            ],
            differences: [
                d("street-car", "小车位置不同", .position, .right, 0.28, 0.72, 0.11),
                d("street-sign", "路牌形状不同", .shape, .right, 0.68, 0.31, 0.08),
                d("street-cloud", "云朵大小不同", .size, .right, 0.55, 0.17, 0.09)
            ]
        )
    ]

    static func nextLevel(difficulty: SpotDifficulty, excluding recentIDs: [String]) -> SpotLevel {
        let sameDifficulty = levels.filter { $0.difficulty == difficulty }
        let pool = sameDifficulty.isEmpty ? levels : sameDifficulty
        let candidates = pool.filter { !recentIDs.contains($0.id) }
        return (candidates.isEmpty ? pool : candidates).randomElement() ?? levels[0]
    }

    private static func e(_ id: String, _ shape: SceneElementShape, _ label: String, _ x: Double, _ y: Double, _ width: Double, _ height: Double, _ colorHex: String, opacity: Double = 1) -> SceneElement {
        SceneElement(id: id, shape: shape, label: label, x: x, y: y, width: width, height: height, colorHex: colorHex, opacity: opacity)
    }

    private static func d(_ id: String, _ title: String, _ kind: DifferenceKind, _ side: SceneSide, _ x: Double, _ y: Double, _ radius: Double) -> DifferencePoint {
        DifferencePoint(id: id, title: title, kind: kind, side: side, x: x, y: y, radius: radius)
    }
}
