import SwiftUI

struct RootView<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        ZStack {
            AppBackground()
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .foregroundStyle(.primary)
        .tint(.plantDefenseAccent)
    }
}

private struct AppBackground: View {
    var body: some View {
        ZStack {
            Color(red: 0.97, green: 0.96, blue: 0.92)

            GeometryReader { proxy in
                Path { path in
                    let step: CGFloat = 32
                    stride(from: CGFloat.zero, through: proxy.size.width, by: step).forEach { x in
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: proxy.size.height))
                    }
                    stride(from: CGFloat.zero, through: proxy.size.height, by: step).forEach { y in
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: proxy.size.width, y: y))
                    }
                }
                .stroke(Color.black.opacity(0.045), lineWidth: 1)
            }
        }
        .ignoresSafeArea()
    }
}

extension Color {
    static let plantDefenseAccent = Color(red: 0.09, green: 0.42, blue: 0.36)
    static let plantDefenseAccentDark = Color(red: 0.05, green: 0.30, blue: 0.26)
    static let plantDefenseBoard = Color(red: 0.84, green: 0.63, blue: 0.36)
}

/// 草坪页与设置面板共用的卡片样式（材质底 + 描边 + 轻阴影）。
struct PlantDefensePanelModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(.black.opacity(0.10))
            }
            .shadow(color: .black.opacity(0.07), radius: 20, y: 10)
    }
}

extension View {
    func panelStyle() -> some View {
        modifier(PlantDefensePanelModifier())
    }
}
