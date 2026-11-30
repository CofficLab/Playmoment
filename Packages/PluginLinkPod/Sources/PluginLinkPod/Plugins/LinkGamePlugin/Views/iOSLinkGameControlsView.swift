import SwiftUI

#if os(iOS)
struct LinkGameControlsView: View {
    @ObservedObject var viewModel: LinkGameViewModel

    var body: some View {
        HStack {
            Button(action: {
                if viewModel.gameState == .playing {
                    viewModel.pauseGame()
                } else if viewModel.gameState == .paused {
                    viewModel.resumeGame()
                } else {
                    viewModel.newGame()
                }
            }) {
                HStack {
                    Image(systemName: buttonIcon)
                    Text(buttonText)
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
        }
        .padding()
        .background(Color(.systemBackground))
    }

    private var buttonText: String {
        switch viewModel.gameState {
        case .playing: return "暂停"
        case .paused: return "继续"
        default: return "新游戏"
        }
    }

    private var buttonIcon: String {
        switch viewModel.gameState {
        case .playing: return "pause.fill"
        case .paused: return "play.fill"
        default: return "arrow.clockwise"
        }
    }
}

struct LinkGameControlsView_Previews: PreviewProvider {
    static var previews: some View {
        LinkGameControlsView(viewModel: LinkGameViewModel())
            .previewLayout(.sizeThatFits)
    }
}
#endif
