import SwiftUI

/// 方案四：抽象字母主题 (Abstract 'M')
/// 概念：由点和路径组成的 'M'，代表 DotMine 的品牌首字母
struct Logo4: View {
    var isMonochrome: Bool = false
    var disableAnimation: Bool = true

    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let dotSize = size * 0.15
            
            ZStack {
                // M 路径
                Path { path in
                    path.move(to: CGPoint(x: size * 0.2, y: size * 0.7))
                    path.addLine(to: CGPoint(x: size * 0.2, y: size * 0.3))
                    path.addLine(to: CGPoint(x: size * 0.5, y: size * 0.6))
                    path.addLine(to: CGPoint(x: size * 0.8, y: size * 0.3))
                    path.addLine(to: CGPoint(x: size * 0.8, y: size * 0.7))
                }
                .stroke(
                    LinearGradient(
                        colors: isMonochrome ? [Color.primary, Color.primary] : [.blue, .purple],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    style: StrokeStyle(lineWidth: size * 0.08, lineCap: .round, lineJoin: .round)
                )
                
                // 关键连接点
                Circle()
                    .fill(isMonochrome ? Color.primary : Color.blue)
                    .frame(width: dotSize, height: dotSize)
                    .position(x: size * 0.5, y: size * 0.6)
                    .shadow(color: isMonochrome ? .clear : .blue.opacity(0.5), radius: dotSize * 0.4)
            }
            .frame(width: size, height: size)
        }
    }
}

#Preview {
    Logo4()
        .padding()
        .frame(width: 200, height: 200)
}
