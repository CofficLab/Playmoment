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
        .tint(.emotionMatchAccent)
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
    static let emotionMatchAccent = Color(red: 0.38, green: 0.35, blue: 0.78)
    static let emotionMatchAccentDark = Color(red: 0.22, green: 0.20, blue: 0.50)
    static let emotionMatchWarm = Color(red: 0.93, green: 0.52, blue: 0.23)
    static let emotionMatchBoard = Color(red: 0.92, green: 0.90, blue: 0.98)
}
