import SwiftUI

/// Main game view container
struct GameView: View {
    @EnvironmentObject var viewModel: GameViewModel
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [AppTheme.Colors.backgroundPrimary, AppTheme.Colors.backgroundSecondary],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 12) {
                // Device frame
                VStack(spacing: 12) {
                    // Stats bar
                    StatsBarView()
                    
                    // Main screen
                    ZStack {
                        // LCD screen background
                        RoundedRectangle(cornerRadius: 12)
                            .fill(AppTheme.Colors.screenBackground)
                            .overlay(
                                // Scanline effect
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(AppTheme.Colors.screenInner)
                                    .opacity(0.5)
                            )
                        
                        // Screen content
                        VStack {
                            // Status indicators
                            HStack(spacing: 8) {
                                Spacer()
                                StatusIndicator(emoji: "🍖", active: viewModel.needsHungryIndicator)
                                StatusIndicator(emoji: "💤", active: viewModel.needsSleepyIndicator)
                                StatusIndicator(emoji: "💩", active: viewModel.needsDirtyIndicator)
                                StatusIndicator(emoji: "💊", active: viewModel.needsSickIndicator)
                            }
                            .padding(.horizontal, 12)
                            .padding(.top, 8)
                            
                            Spacer()
                            
                            // Creature
                            CreatureView()
                            
                            Spacer()
                            
                            // Action feedback
                            if let feedback = viewModel.actionFeedback {
                                Text("\(feedback.emoji) \(feedback.text)")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(AppTheme.Colors.screenText)
                                    .padding(8)
                                    .background(
                                        Capsule()
                                            .fill(AppTheme.Colors.screenBackground.opacity(0.8))
                                    )
                                    .transition(.scale.combined(with: .opacity))
                            }
                        }
                        .padding(8)
                        
                        // Night mode overlay
                        if viewModel.state.isSleeping {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.black.opacity(0.6))
                            
                            Text("🌙")
                                .font(.system(size: 24))
                                .position(x: 30, y: 30)
                        }
                    }
                    .aspectRatio(4/3, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(AppTheme.Colors.deviceBorder, lineWidth: 4)
                    )
                    .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 4)
                    
                    // Secondary stats (hunger/hygiene bars)
                    HStack(spacing: 20) {
                        ProgressBarView(
                            icon: "🍖",
                            value: viewModel.state.hunger,
                            colors: [.red, .yellow, .green]
                        )
                        ProgressBarView(
                            icon: "🧼",
                            value: viewModel.state.hygiene,
                            colors: [AppTheme.Colors.accentPurple, AppTheme.Colors.accentBlue]
                        )
                    }
                    .padding(.horizontal)
                    
                    // Controls
                    ControlsView()
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.Sizing.cornerRadius)
                        .fill(
                            LinearGradient(
                                colors: [AppTheme.Colors.deviceBackground, AppTheme.Colors.deviceBackground.opacity(0.9)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: AppTheme.Sizing.cornerRadius)
                                .stroke(AppTheme.Colors.deviceBorder, lineWidth: 4)
                        )
                        .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 8)
                )
                .frame(maxWidth: AppTheme.Sizing.deviceMaxWidth)
                
                // Age display
                Text("Age: \(viewModel.state.formattedAge)")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundColor(AppTheme.Colors.deviceBorder)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(Color.white.opacity(0.1))
                    )
            }
            .padding()
        }
        .animation(.easeInOut(duration: 0.3), value: viewModel.state.isSleeping)
        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: viewModel.actionFeedback != nil)
        
        // Overlays
        .sheet(isPresented: $viewModel.showingMenu) {
            MenuOverlay()
                .environmentObject(viewModel)
        }
        .sheet(isPresented: $viewModel.showingStats) {
            StatsOverlay()
                .environmentObject(viewModel)
        }
        .sheet(isPresented: $viewModel.showingChat) {
            ChatOverlay()
                .environmentObject(viewModel)
        }
        .fullScreenCover(isPresented: $viewModel.showingEvolution) {
            EvolutionOverlay()
                .environmentObject(viewModel)
        }
        .fullScreenCover(isPresented: $viewModel.showingDeath) {
            DeathOverlay(isGameOver: false)
                .environmentObject(viewModel)
        }
        .fullScreenCover(isPresented: $viewModel.showingGameOver) {
            DeathOverlay(isGameOver: true)
                .environmentObject(viewModel)
        }
    }
}

// MARK: - Status Indicator

struct StatusIndicator: View {
    let emoji: String
    let active: Bool
    
    var body: some View {
        Text(emoji)
            .font(.system(size: 16))
            .opacity(active ? 1 : 0)
            .scaleEffect(active ? 1 : 0)
            .animation(.spring(response: 0.4, dampingFraction: 0.6), value: active)
            .modifier(PulseModifier(active: active))
    }
}

struct PulseModifier: ViewModifier {
    let active: Bool
    @State private var isPulsing = false
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(isPulsing ? 1.2 : 1.0)
            .onChange(of: active) { _, newValue in
                if newValue {
                    withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                        isPulsing = true
                    }
                } else {
                    isPulsing = false
                }
            }
    }
}

#Preview {
    GameView()
        .environmentObject(GameViewModel())
}
