import SwiftUI

/// Main game view container with monochrome pixelated LCD aesthetic
struct GameView: View {
    @EnvironmentObject var viewModel: GameViewModel

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background gradient for depth
                LinearGradient(
                    colors: [
                        AppTheme.Colors.lcdMid,
                        AppTheme.Colors.lcdDark.opacity(0.8),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    Spacer(minLength: 20)

                    // Device frame
                    deviceFrame
                        .frame(
                            maxWidth: min(geometry.size.width - 32, AppTheme.Sizing.deviceMaxWidth))

                    // Age badge - outside device, subtle
                    ageBadge
                        .padding(.top, 12)

                    // Inline chat panel
                    if viewModel.showingChat {
                        inlineChatPanel
                            .frame(
                                maxWidth: min(
                                    geometry.size.width - 32, AppTheme.Sizing.deviceMaxWidth)
                            )
                            .padding(.top, 16)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }

                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 16)
            }
            .animation(.spring(response: 0.35, dampingFraction: 0.75), value: viewModel.showingChat)
        }
        // Sheet overlays
        .sheet(isPresented: $viewModel.showingMenu) {
            MenuOverlay().environmentObject(viewModel)
        }
        .sheet(isPresented: $viewModel.showingStats) {
            StatsOverlay().environmentObject(viewModel)
        }
        .fullScreenCover(isPresented: $viewModel.showingEvolution) {
            EvolutionOverlay().environmentObject(viewModel)
        }
        .fullScreenCover(isPresented: $viewModel.showingDeath) {
            DeathOverlay(isGameOver: false).environmentObject(viewModel)
        }
        .fullScreenCover(isPresented: $viewModel.showingGameOver) {
            DeathOverlay(isGameOver: true).environmentObject(viewModel)
        }
    }

    // MARK: - Device Frame

    private var deviceFrame: some View {
        VStack(spacing: 0) {
            // LCD Screen Area
            // FIXME: LCDViewState initialization uses 'stats', 'indicators', 'creature' which do not exist in LCDViewState struct. This logic seems broken or outdated.
            LCDView(
                viewModel: viewModel,
                state: LCDViewState(
                    stats: StatsBarViewState(
                        lives: viewModel.state.lives,
                        energy: Int(viewModel.state.energy),
                        training: Int(viewModel.state.training),
                        health: Int(viewModel.state.health)
                    ),
                    indicators: StatusIndicatorsViewState(
                        needsHungryIndicator: viewModel.needsHungryIndicator,
                        needsSleepyIndicator: viewModel.needsSleepyIndicator,
                        needsDirtyIndicator: viewModel.needsDirtyIndicator,
                        needsSickIndicator: viewModel.needsSickIndicator
                    ),
                    creature: CreatureViewState(
                        speech: viewModel.creatureAI.currentSpeech,
                        stage: viewModel.state.stage,
                        mood: viewModel.currentMood,
                        isSleeping: viewModel.state.isSleeping,
                        isDead: viewModel.state.isDead,
                        isSick: viewModel.state.isSick
                    ),
                    hunger: Int(viewModel.state.hunger),
                    hygiene: Int(viewModel.state.hygiene),
                    energy: Int(viewModel.state.energy),
                    training: Int(viewModel.state.training),
                    feedbackIcon: viewModel.actionFeedback?.iconType,
                    feedbackText: viewModel.actionFeedback?.text,
                    showingChat: viewModel.showingChat,
                    stage: viewModel.state.stage
                )
            )
            .equatable()
            .padding(12)

            // Divider between screen and controls
            Rectangle()
                .fill(AppTheme.Colors.lcdDark)
                .frame(height: 2)
                .padding(.horizontal, 16)

            // Control panel
            ControlsView(
                viewModel: viewModel,
                state: ControlsViewState(
                    isSleeping: viewModel.state.isSleeping,
                    feedCooldown: viewModel.feedCooldown,
                    playCooldown: viewModel.playCooldown,
                    cleanCooldown: viewModel.cleanCooldown,
                    trainingCooldown: viewModel.trainingCooldown,
                    disciplineCooldown: viewModel.disciplineCooldown
                )
            )
            .equatable()
            .padding(.vertical, 16)
            .padding(.horizontal, 12)
        }
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(AppTheme.Colors.lcdLight)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(AppTheme.Colors.lcdDark, lineWidth: 4)
        )
        .shadow(color: AppTheme.Colors.lcdDark.opacity(0.4), radius: 12, x: 0, y: 8)
    }


    // MARK: - Age Badge

    private var ageBadge: some View {
        Text("Age: \(viewModel.state.formattedAge)")
            .font(.system(size: 11, weight: .medium, design: .monospaced))
            .foregroundColor(AppTheme.Colors.lcdLight.opacity(0.9))
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(AppTheme.Colors.lcdDark.opacity(0.8))
            )
    }

    // MARK: - Inline Chat Panel

    private var inlineChatPanel: some View {
        InlineChatView(
            state: InlineChatViewState(stage: viewModel.state.stage),
            onSend: viewModel.sendChat,
            onClose: { viewModel.showingChat = false }
        )
        .equatable()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppTheme.Colors.lcdLight)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(AppTheme.Colors.lcdDark, lineWidth: 2)
                )
                .shadow(color: AppTheme.Colors.lcdDark.opacity(0.2), radius: 6, x: 0, y: 4)
        )
    }
}

#Preview {
    GameView()
        .environmentObject(GameViewModel())
}
