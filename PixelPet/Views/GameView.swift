import SwiftUI

/// Main game view container with monochrome pixelated LCD aesthetic
struct GameView: View {
    @EnvironmentObject var viewModel: GameViewModel
    
    var body: some View {
        ZStack {
            // Monochrome background
            AppTheme.Colors.lcdMid
                .ignoresSafeArea()
            
            VStack(spacing: 12) {
                // Device frame
                VStack(spacing: 12) {
                    // Stats bar
                    StatsBarView()
                    
                    // Main screen
                    ZStack {
                        // LCD screen background
                        RoundedRectangle(cornerRadius: 8)
                            .fill(AppTheme.Colors.lcdBackground)
                            .overlay(
                                // Scanline effect for pixelated look
                                VStack(spacing: 2) {
                                    ForEach(0..<50, id: \.self) { _ in
                                        Rectangle()
                                            .fill(AppTheme.Colors.lcdDark.opacity(0.03))
                                            .frame(height: 1)
                                    }
                                }
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            )
                        
                        // Screen content
                        VStack {
                            // Status indicators
                            HStack(spacing: 8) {
                                Spacer()
                                StatusIndicator(iconType: .hunger, active: viewModel.needsHungryIndicator)
                                StatusIndicator(iconType: .sleep, active: viewModel.needsSleepyIndicator)
                                StatusIndicator(iconType: .dirty, active: viewModel.needsDirtyIndicator)
                                StatusIndicator(iconType: .sick, active: viewModel.needsSickIndicator)
                            }
                            .padding(.horizontal, 12)
                            .padding(.top, 8)
                            
                            Spacer()
                            
                            // Creature
                            CreatureView()
                            
                            Spacer()
                            
                            // Action feedback
                            if let feedback = viewModel.actionFeedback {
                                HStack(spacing: 4) {
                                    if let iconType = feedback.iconType {
                                        PixelIcon(type: iconType, size: 14, color: AppTheme.Colors.lcdDark)
                                    }
                                    Text(feedback.text)
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundColor(AppTheme.Colors.lcdDark)
                                }
                                .padding(6)
                                .background(
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(AppTheme.Colors.lcdLight)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 4)
                                                .stroke(AppTheme.Colors.lcdDark, lineWidth: 1)
                                        )
                                )
                                .transition(.scale.combined(with: .opacity))
                            }
                        }
                        .padding(8)
                        
                        // Night mode overlay
                        if viewModel.state.isSleeping {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(AppTheme.Colors.lcdDark.opacity(0.7))
                            
                            PixelIcon(type: .sleep, size: 24, color: AppTheme.Colors.lcdLight)
                                .position(x: 30, y: 30)
                        }
                    }
                    .aspectRatio(4/3, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(AppTheme.Colors.lcdDark, lineWidth: 3)
                    )
                    
                    // Stat meters: hunger, hygiene, energy, training
                    VStack(spacing: 8) {
                        HStack(spacing: 16) {
                            ProgressBarView(iconType: .hunger, value: viewModel.state.hunger)
                            ProgressBarView(iconType: .clean, value: viewModel.state.hygiene)
                        }
                        HStack(spacing: 16) {
                            ProgressBarView(iconType: .sleep, value: viewModel.state.energy)
                            ProgressBarView(iconType: .train, value: viewModel.state.training)
                        }
                    }
                    .padding(.horizontal, 8)
                    
                    // Controls
                    ControlsView()
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(AppTheme.Colors.lcdLight)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(AppTheme.Colors.lcdDark, lineWidth: 3)
                        )
                        .shadow(color: AppTheme.Colors.lcdDark.opacity(0.3), radius: 8, x: 0, y: 8)
                )
                .frame(maxWidth: AppTheme.Sizing.deviceMaxWidth)
                
                // Age display
                Text("Age: \(viewModel.state.formattedAge)")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundColor(AppTheme.Colors.lcdLight)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 4)
                            .fill(AppTheme.Colors.lcdDark)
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
    let iconType: PixelIconType
    let active: Bool
    
    var body: some View {
        PixelIcon(type: iconType, size: 14, color: AppTheme.Colors.lcdDark)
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
