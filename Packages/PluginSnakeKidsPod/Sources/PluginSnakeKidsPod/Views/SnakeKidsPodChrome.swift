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
        .tint(.snakeKidsAccent)
    }
}

private struct AppBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 1.00, green: 0.97, blue: 0.86),
                    Color(red: 0.88, green: 0.96, blue: 1.00)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            GeometryReader { proxy in
                Path { path in
                    let groundY = proxy.size.height * 0.78
                    path.move(to: CGPoint(x: 0, y: groundY))
                    path.addCurve(
                        to: CGPoint(x: proxy.size.width, y: groundY + 18),
                        control1: CGPoint(x: proxy.size.width * 0.28, y: groundY - 52),
                        control2: CGPoint(x: proxy.size.width * 0.72, y: groundY + 58)
                    )
                    path.addLine(to: CGPoint(x: proxy.size.width, y: proxy.size.height))
                    path.addLine(to: CGPoint(x: 0, y: proxy.size.height))
                    path.closeSubpath()
                }
                .fill(Color.snakeKidsMeadow.opacity(0.32))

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
    static let snakeKidsAccent = Color(red: 0.18, green: 0.54, blue: 0.34)
    static let snakeKidsAccentDark = Color(red: 0.08, green: 0.30, blue: 0.19)
    static let snakeKidsWarm = Color(red: 0.95, green: 0.54, blue: 0.18)
    static let snakeKidsBoard = Color(red: 0.86, green: 0.94, blue: 0.78)
    static let snakeKidsGrass = Color(red: 0.47, green: 0.74, blue: 0.30)
    static let snakeKidsMeadow = Color(red: 0.70, green: 0.88, blue: 0.44)
}
