import SwiftUI

#if os(macOS)
/// macOS 版本的游戏结束叠加层
struct LinkGameOverOverlayView: View {
    @ObservedObject var viewModel: LinkGameViewModel

    var body: some View {
        if viewModel.gameState == .gameOver || viewModel.gameState == .won {
            ZStack {
                Color.black.opacity(0.4)

                VStack(spacing: 20) {
                    Text(viewModel.gameState == .won ? "You Won!" : "Game Over")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Text("Final Score: \(viewModel.score)")
                        .font(.title2)
                        .foregroundColor(.white)

                    Button("Play Again") {
                        viewModel.newGame()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
                .padding(40)
                .background(VisualEffectView(material: .hudWindow, blendingMode: .withinWindow).cornerRadius(20))
                .shadow(radius: 10)
            }
        }
    }
}
#endif
