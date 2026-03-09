import SwiftUI

/// Death and game over overlay
struct DeathOverlay: View {
    @EnvironmentObject var viewModel: GameViewModel
    let isGameOver: Bool
    
    var body: some View {
        DeathOverlayContentView(
            isGameOver: isGameOver,
            lives: viewModel.state.lives,
            onRevive: {
                viewModel.revive()
            },
            onRestart: {
                viewModel.restart()
            }
        )
        .equatable()
    }
}

/// Extracted content view for Death to enable Equatable and prevent re-renders
struct DeathOverlayContentView: View, Equatable {
    let isGameOver: Bool
    let lives: Int
    let onRevive: () -> Void
    let onRestart: () -> Void

    static func == (lhs: DeathOverlayContentView, rhs: DeathOverlayContentView) -> Bool {
        return lhs.isGameOver == rhs.isGameOver &&
               lhs.lives == rhs.lives
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Text(isGameOver ? "GAME OVER" : "OH NO!")
                    .font(.system(size: 28, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                
                Text("💀")
                    .font(.system(size: 80))
                
                Text(isGameOver ? "No lives remaining..." : "Your pet has passed away...")
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                
                if !isGameOver {
                    Text("Lives remaining: \(lives - 1)")
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundColor(AppTheme.Colors.accentYellow)
                }
                
                VStack(spacing: 12) {
                    if !isGameOver {
                        Button(action: onRevive) {
                            HStack {
                                Text("💫")
                                Text("Revive")
                                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                            }
                            .foregroundColor(.black)
                            .padding(.horizontal, 32)
                            .padding(.vertical, 16)
                            .background(
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [AppTheme.Colors.accentYellow, .orange],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .shadow(color: .orange.opacity(0.5), radius: 0, x: 0, y: 4)
                            )
                        }
                    }
                    
                    Button(action: onRestart) {
                        HStack {
                            Text("🔄")
                            Text("New Game")
                                .font(.system(size: 14, weight: .bold, design: .monospaced))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 16)
                        .background(
                            Capsule()
                                .fill(Color.gray.opacity(0.5))
                                .overlay(
                                    Capsule()
                                        .stroke(Color.white.opacity(0.3), lineWidth: 2)
                                )
                        )
                    }
                }
            }
        }
    }
}

#Preview {
    DeathOverlay(isGameOver: false)
        .environmentObject(GameViewModel())
}
