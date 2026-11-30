import SwiftUI

/// ChessPod 原生棋盘主题外壳（迁移自原 ChessPod/Core/Bootstrap/RootView.swift）。
struct RootView<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        ZStack {
            AppBackground()
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .foregroundStyle(.primary)
        .tint(.chessAccent)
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
    static let chessAccent = Color(red: 0.09, green: 0.42, blue: 0.36)
    static let chessAccentDark = Color(red: 0.05, green: 0.30, blue: 0.26)
    static let chessBoard = Color(red: 0.84, green: 0.63, blue: 0.36)
}
