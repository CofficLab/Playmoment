import SwiftUI

/// 方案五：工具箱网格主题 (Toolkit Grid)
/// 概念：六边形点阵，象征 DotMine 作为一个多功能插件工具箱
struct Logo5: View {
    var isMonochrome: Bool = false
    var disableAnimation: Bool = true

    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let center = CGPoint(x: size / 2, y: size / 2)
            let radius = size * 0.35
            let dotSize = size * 0.1
            
            ZStack {
                // 中心点
                Circle()
                    .fill(isMonochrome ? Color.primary : Color.blue)
                    .frame(width: dotSize * 1.5, height: dotSize * 1.5)
                    .position(center)
                    .shadow(color: isMonochrome ? .clear : .blue.opacity(0.4), radius: dotSize)
                
                // 环绕点 (六边形)
                ForEach(0..<6) { i in
                    let angle = Double(i) * 60 * .pi / 180
                    let x = center.x + cos(angle) * radius
                    let y = center.y + sin(angle) * radius
                    
                    Circle()
                        .fill(isMonochrome ? Color.primary.opacity(0.6) : circleColor(index: i))
                        .frame(width: dotSize, height: dotSize)
                        .position(x: x, y: y)
                }
                
                // 虚线连接环
                Circle()
                    .stroke(isMonochrome ? Color.primary.opacity(0.2) : Color.gray.opacity(0.2), style: StrokeStyle(lineWidth: 1, dash: [5]))
                    .frame(width: radius * 2, height: radius * 2)
                    .position(center)
            }
            .frame(width: size, height: size)
        }
    }
    
    func circleColor(index: Int) -> Color {
        let colors: [Color] = [.blue, .cyan, .teal, .indigo, .purple, .blue]
        return colors[index % colors.count].opacity(0.8)
    }
}

#Preview {
    Logo5()
        .padding()
        .frame(width: 200, height: 200)
}
