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
        .tint(.spotDifferenceAccent)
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
    static let spotDifferenceAccent = Color(red: 0.14, green: 0.42, blue: 0.68)
    static let spotDifferenceAccentDark = Color(red: 0.08, green: 0.24, blue: 0.42)
    static let spotDifferenceWarm = Color(red: 0.92, green: 0.48, blue: 0.20)
    static let spotDifferenceBoard = Color(red: 0.93, green: 0.89, blue: 0.78)
}
