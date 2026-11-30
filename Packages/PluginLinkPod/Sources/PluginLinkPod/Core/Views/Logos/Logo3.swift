import SwiftUI

/// 方案三：数据矩阵主题 (Data Matrix)
/// 概念：3x3 矩阵，象征系统资源的组织与监控
struct Logo3: View {
    var isMonochrome: Bool = false
    var disableAnimation: Bool = true

    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let spacing = size * 0.1
            let dotSize = size * 0.18
            
            ZStack {
                VStack(spacing: spacing) {
                    ForEach(0..<3) { r in
                        HStack(spacing: spacing) {
                            ForEach(0..<3) { c in
                                Circle()
                                    .fill(dotColor(row: r, col: c))
                                    .frame(width: dotSize, height: dotSize)
                                    .shadow(color: shadowColor(row: r, col: c), radius: dotSize * 0.3)
                            }
                        }
                    }
                }
            }
            .frame(width: size, height: size)
        }
    }
    
    func dotColor(row: Int, col: Int) -> Color {
        if isMonochrome {
            return (row == 1 && col == 1) ? Color.primary : Color.primary.opacity(0.3)
        }
        
        // 突出中心点
        if row == 1 && col == 1 {
            return .blue
        }
        
        // 渐变色
        let colors: [[Color]] = [
            [.cyan.opacity(0.6), .blue.opacity(0.5), .indigo.opacity(0.6)],
            [.blue.opacity(0.5), .blue, .purple.opacity(0.5)],
            [.indigo.opacity(0.6), .purple.opacity(0.5), .purple.opacity(0.8)]
        ]
        return colors[row][col]
    }
    
    func shadowColor(row: Int, col: Int) -> Color {
        if isMonochrome { return .clear }
        return dotColor(row: row, col: col).opacity(0.4)
    }
}

#Preview {
    Logo3()
        .padding()
        .frame(width: 200, height: 200)
}
