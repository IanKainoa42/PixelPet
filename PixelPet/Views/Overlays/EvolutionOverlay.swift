import SwiftUI

/// Evolution animation overlay
struct EvolutionOverlay: View {
    @EnvironmentObject var viewModel: GameViewModel

    var body: some View {
        EvolutionContentView(
            oldStage: viewModel.evolutionOldStage,
            newStage: viewModel.evolutionNewStage,
            onContinue: {
                viewModel.completeEvolution()
            }
        )
        .equatable()
    }
}

/// Extracted content view for Evolution to enable Equatable and prevent re-renders
struct EvolutionContentView: View, Equatable {
    let oldStage: EvolutionStage
    let newStage: EvolutionStage
    let onContinue: () -> Void

    @State private var phase = 0
    @State private var showNewForm = false

    static func == (lhs: EvolutionContentView, rhs: EvolutionContentView) -> Bool {
        return lhs.oldStage == rhs.oldStage &&
               lhs.newStage == rhs.newStage
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.9)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Text("EVOLUTION!")
                    .font(.system(size: 24, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                
                // Evolution animation
                ZStack {
                    // Sparkles
                    ForEach(0..<8) { i in
                        Text("✨")
                            .font(.system(size: 24))
                            .offset(
                                x: cos(Double(i) * .pi / 4 + Double(phase) * 0.5) * 60,
                                y: sin(Double(i) * .pi / 4 + Double(phase) * 0.5) * 60
                            )
                            .opacity(Double(phase % 2))
                    }
                    
                    // Creature transforming
                    Text(showNewForm ? newStage.sprite : oldStage.sprite)
                        .font(.system(size: 100))
                        .scaleEffect(showNewForm ? 1.2 : 1.0)
                        .opacity(phase > 0 ? 1 : 0.5)
                }
                .frame(height: 150)
                
                // Stage names
                HStack(spacing: 16) {
                    Text(oldStage.sprite)
                        .font(.system(size: 30))
                        .opacity(showNewForm ? 0.3 : 1)
                    
                    Text("→")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(newStage.sprite)
                        .font(.system(size: 30))
                        .opacity(showNewForm ? 1 : 0.3)
                }
                
                Text("\(oldStage.displayName) → \(newStage.displayName)")
                    .font(.system(size: 14, design: .monospaced))
                    .foregroundColor(.white.opacity(0.8))
                
                if showNewForm {
                    Button(action: onContinue) {
                        Text("Continue")
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .foregroundColor(AppTheme.Colors.screenText)
                            .padding(.horizontal, 32)
                            .padding(.vertical, 16)
                            .background(
                                Capsule()
                                    .fill(AppTheme.Colors.screenBackground)
                                    .shadow(color: .green.opacity(0.5), radius: 0, x: 0, y: 4)
                            )
                    }
                    .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .onAppear {
            startAnimation()
        }
    }
    
    private func startAnimation() {
        // Phase animation
        Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { timer in
            withAnimation(.easeInOut(duration: 0.2)) {
                phase += 1
            }
            
            if phase > 10 {
                timer.invalidate()
                withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                    showNewForm = true
                }
            }
        }
    }
}

#Preview {
    EvolutionOverlay()
        .environmentObject(GameViewModel())
}
