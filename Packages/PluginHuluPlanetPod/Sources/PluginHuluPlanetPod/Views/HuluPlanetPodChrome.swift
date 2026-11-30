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
        .tint(.huluPlanetAccent)
    }
}

private struct AppBackground: View {
    var body: some View {
        ZStack {
            Color(red: 0.97, green: 0.96, blue: 0.92)

            GeometryReader { proxy in
                Path { path in
                    let step: CGFloat = 32
                    stride(from: CGFloat.zero, through: proxy.size.width, by: step).forEach { horizontalPosition in
                        path.move(to: CGPoint(x: horizontalPosition, y: 0))
                        path.addLine(to: CGPoint(x: horizontalPosition, y: proxy.size.height))
                    }
                    stride(from: CGFloat.zero, through: proxy.size.height, by: step).forEach { verticalPosition in
                        path.move(to: CGPoint(x: 0, y: verticalPosition))
                        path.addLine(to: CGPoint(x: proxy.size.width, y: verticalPosition))
                    }
                }
                .stroke(Color.black.opacity(0.045), lineWidth: 1)
            }
        }
        .ignoresSafeArea()
    }
}

extension Color {
    static let huluPlanetAccent = Color(red: 0.12, green: 0.42, blue: 0.54)
    static let huluPlanetAccentDark = Color(red: 0.06, green: 0.25, blue: 0.34)
    static let huluPlanetWarm = Color(red: 0.93, green: 0.58, blue: 0.20)
    static let huluPlanetBoard = Color(red: 0.88, green: 0.91, blue: 0.78)
    static let huluPlanetCrystal = Color(red: 0.58, green: 0.78, blue: 0.93)
    static let huluPlanetDust = Color(red: 0.75, green: 0.70, blue: 0.78)
}
