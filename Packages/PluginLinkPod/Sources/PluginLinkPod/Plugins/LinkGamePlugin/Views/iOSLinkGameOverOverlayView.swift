import SwiftUI

#if os(iOS)
struct LinkGameOverOverlayView: View {
    @ObservedObject var viewModel: LinkGameViewModel

    var body: some View {
        if viewModel.gameState == .gameOver || viewModel.gameState == .won {
            ZStack {
                Color.black.opacity(0.6)

                VStack(spacing: 25) {
                    Image(systemName: viewModel.gameState == .won ? "trophy.fill" : "xmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(viewModel.gameState == .won ? .yellow : .red)

                    VStack(spacing: 8) {
                        Text(viewModel.gameState == .won ? "恭喜过关！" : "游戏结束")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.white)

                        Text("最终得分：\(viewModel.score)")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.8))
                    }

                    Button(action: {
                        viewModel.newGame()
                    }) {
                        Text("再玩一局")
                            .font(.headline)
                            .padding(.horizontal, 40)
                            .padding(.vertical, 15)
                            .background(Color.white)
                            .foregroundColor(.black)
                            .cornerRadius(30)
                    }
                }
                .padding(40)
            }
            .ignoresSafeArea()
        }
    }
}

struct LinkGameOverOverlayView_Previews: PreviewProvider {
    static var previews: some View {
        LinkGameOverOverlayView(viewModel: LinkGameViewModel())
            .previewLayout(.sizeThatFits)
    }
}
#endif
