import SwiftUI

/// 方案一：连接点主题 (Connection & Dots)
/// 概念：互联的点阵，象征系统插件的协作与数据流动
struct Logo1: View {
    var isMonochrome: Bool = false
    var disableAnimation: Bool = true

    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let dotSize = size * 0.12
            
            ZStack {
                // 背景连接线
                Path { path in
                    let points = [
                        CGPoint(x: size * 0.3, y: size * 0.3),
                        CGPoint(x: size * 0.7, y: size * 0.3),
                        CGPoint(x: size * 0.7, y: size * 0.7),
                        CGPoint(x: size * 0.3, y: size * 0.7),
                        CGPoint(x: size * 0.5, y: size * 0.5)
                    ]
                    
                    path.move(to: points[0])
                    path.addLine(to: points[1])
                    path.addLine(to: points[2])
                    path.addLine(to: points[3])
                    path.closeSubpath()
                    
                    path.move(to: points[0])
                    path.addLine(to: points[4])
                    path.move(to: points[1])
                    path.addLine(to: points[4])
                    path.move(to: points[2])
                    path.addLine(to: points[4])
                    path.move(to: points[3])
                    path.addLine(to: points[4])
                }
                .stroke(isMonochrome ? Color.primary.opacity(0.3) : Color.blue.opacity(0.3), lineWidth: size * 0.02)
                
                // 顶点圆点
                Group {
                    Dot(pos: CGPoint(x: 0.3, y: 0.3), size: dotSize, color: .blue, isMonochrome: isMonochrome)
                    Dot(pos: CGPoint(x: 0.7, y: 0.3), size: dotSize, color: .purple, isMonochrome: isMonochrome)
                    Dot(pos: CGPoint(x: 0.7, y: 0.7), size: dotSize, color: .cyan, isMonochrome: isMonochrome)
                    Dot(pos: CGPoint(x: 0.3, y: 0.7), size: dotSize, color: .indigo, isMonochrome: isMonochrome)
                    Dot(pos: CGPoint(x: 0.5, y: 0.5), size: dotSize * 1.2, color: .blue, isMonochrome: isMonochrome)
                }
                .environment(\.size, size)
            }
            .frame(width: size, height: size)
        }
    }
    
    struct Dot: View {
        let pos: CGPoint
        let size: CGFloat
        let color: Color
        let isMonochrome: Bool
        @Environment(\.size) var canvasSize: CGFloat
        
        var body: some View {
            Circle()
                .fill(isMonochrome ? Color.primary : color)
                .frame(width: size, height: size)
                .position(x: pos.x * canvasSize, y: pos.y * canvasSize)
                .shadow(color: isMonochrome ? .clear : color.opacity(0.5), radius: size * 0.5)
        }
    }
}

private struct SizeKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

extension EnvironmentValues {
    var size: CGFloat {
        get { self[SizeKey.self] }
        set { self[SizeKey.self] = newValue }
    }
}

#Preview {
    Logo1()
        .padding()
        .frame(width: 200, height: 200)
}
