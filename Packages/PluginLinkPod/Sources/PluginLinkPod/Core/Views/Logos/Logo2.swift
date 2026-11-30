import SwiftUI

/// 方案二：发现旗帜主题 (Mine & Discovery)
/// 概念：像素风旗帜，象征在数据中挖掘价值与扫雷的核心元素
struct Logo2: View {
    var isMonochrome: Bool = false
    var disableAnimation: Bool = true

    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let pixelSize = size * 0.1
            
            ZStack {
                // 背景网格
                VStack(spacing: pixelSize * 0.2) {
                    ForEach(0..<6) { r in
                        HStack(spacing: pixelSize * 0.2) {
                            ForEach(0..<6) { c in
                                RoundedRectangle(cornerRadius: pixelSize * 0.2)
                                    .fill(isMonochrome ? Color.primary.opacity(0.1) : Color.gray.opacity(0.1))
                                    .frame(width: pixelSize, height: pixelSize)
                            }
                        }
                    }
                }
                
                // 旗帜主体 (像素化)
                Group {
                    // 旗杆
                    Rectangle()
                        .fill(isMonochrome ? Color.primary : Color.primary.opacity(0.8))
                        .frame(width: pixelSize * 0.4, height: size * 0.5)
                        .offset(x: -pixelSize * 1.5, y: pixelSize)
                    
                    // 旗面 (红色)
                    Path { path in
                        path.move(to: CGPoint(x: size * 0.35, y: size * 0.25))
                        path.addLine(to: CGPoint(x: size * 0.75, y: size * 0.35))
                        path.addLine(to: CGPoint(x: size * 0.35, y: size * 0.45))
                        path.closeSubpath()
                    }
                    .fill(isMonochrome ? Color.primary.opacity(0.8) : Color.red)
                    .shadow(color: isMonochrome ? .clear : .red.opacity(0.3), radius: size * 0.05)
                }
                
                // 底部"挖掘"点
                Circle()
                    .fill(isMonochrome ? Color.primary : Color.blue)
                    .frame(width: pixelSize, height: pixelSize)
                    .offset(x: -pixelSize * 1.5, y: size * 0.35)
            }
            .frame(width: size, height: size)
        }
    }
}

#Preview {
    Logo2()
        .padding()
        .frame(width: 200, height: 200)
}
