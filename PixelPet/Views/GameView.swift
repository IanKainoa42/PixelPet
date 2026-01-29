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
            lcdScreen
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

    // MARK: - LCD Screen

    private var lcdScreen: some View {
        ZStack {
            // Screen background with subtle texture
            RoundedRectangle(cornerRadius: 8)
                .fill(AppTheme.Colors.lcdBackground)

            // Scanline overlay
            RoundedRectangle(cornerRadius: 8)
                .fill(
                    LinearGradient(
                        colors: [
                            AppTheme.Colors.lcdDark.opacity(0.02),
                            AppTheme.Colors.lcdDark.opacity(0.05),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            // Screen content with proper spacing
            VStack(spacing: 0) {
                // Top bar: Stats on left, Status indicators on right
                HStack(alignment: .center) {
                    // Stats bar (lives, health)
                    StatsBarView(
                        state: StatsBarViewState(
                            lives: viewModel.state.lives,
                            energy: Int(viewModel.state.energy),
                            training: Int(viewModel.state.training),
                            health: Int(viewModel.state.health)
                        )
                    )
                    .equatable()

                    Spacer()

                    // Status warning indicators
                    HStack(spacing: 6) {
                        StatusIndicator(iconType: .hunger, active: viewModel.needsHungryIndicator)
                        StatusIndicator(iconType: .sleep, active: viewModel.needsSleepyIndicator)
                        StatusIndicator(iconType: .dirty, active: viewModel.needsDirtyIndicator)
                        StatusIndicator(iconType: .sick, active: viewModel.needsSickIndicator)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.top, 10)

                Spacer(minLength: 8)

                // Creature - centered and prominent
                CreatureView(
                    viewModel: viewModel,
                    state: CreatureViewState(
                        speech: viewModel.creatureAI.currentSpeech,
                        stage: viewModel.state.stage,
                        mood: viewModel.currentMood,
                        isSleeping: viewModel.state.isSleeping,
                        isDead: viewModel.state.isDead,
                        isSick: viewModel.state.isSick
                    )
                )
                .equatable()
                .frame(height: 110)

                Spacer(minLength: 8)

                // Progress bars in a clean 2x2 grid
                progressBarsGrid
                    .padding(.horizontal, 12)

                Spacer(minLength: 8)

                // Bottom area: Feedback or chat suggestions
                bottomFeedbackArea
                    .frame(height: 32)
                    .padding(.horizontal, 12)
                    .padding(.bottom, 10)
            }

            // Night mode overlay
            if viewModel.state.isSleeping {
                RoundedRectangle(cornerRadius: 8)
                    .fill(AppTheme.Colors.lcdDark.opacity(0.75))

                VStack {
                    HStack {
                        PixelIcon(type: .sleep, size: 20, color: AppTheme.Colors.lcdLight)
                            .padding(12)
                        Spacer()
                    }
                    Spacer()
                }
            }
        }
        .aspectRatio(4 / 3.2, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(AppTheme.Colors.lcdDark, lineWidth: 3)
        )
        .animation(.easeInOut(duration: 0.3), value: viewModel.state.isSleeping)
    }

    // MARK: - Progress Bars Grid

    private var progressBarsGrid: some View {
        VStack(spacing: 6) {
            HStack(spacing: 16) {
                ProgressBarView(iconType: .hunger, value: viewModel.state.hunger)
                    .equatable()
                ProgressBarView(iconType: .clean, value: viewModel.state.hygiene)
                    .equatable()
            }
            HStack(spacing: 16) {
                ProgressBarView(iconType: .sleep, value: viewModel.state.energy)
                    .equatable()
                ProgressBarView(iconType: .train, value: viewModel.state.training)
                    .equatable()
            }
        }
    }

    // MARK: - Bottom Feedback Area

    private var bottomFeedbackArea: some View {
        ZStack {
            // Action feedback takes priority
            if let feedback = viewModel.actionFeedback {
                feedbackBubble(feedback)
                    .transition(.scale.combined(with: .opacity))
            } else if !viewModel.showingChat && viewModel.state.stage != .egg {
                // Quick chat suggestions
                QuickChatBubblesView(
                    state: QuickChatBubblesViewState(stage: viewModel.state.stage),
                    onChat: viewModel.sendChat
                )
                .equatable()
                .transition(.opacity)
            }
        }
        .animation(
            .spring(response: 0.3, dampingFraction: 0.7), value: viewModel.actionFeedback != nil)
    }

    private func feedbackBubble(_ feedback: (iconType: PixelIconType?, text: String)) -> some View {
        HStack(spacing: 6) {
            if let iconType = feedback.iconType {
                PixelIcon(type: iconType, size: 14, color: AppTheme.Colors.lcdDark)
            }
            Text(feedback.text)
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundColor(AppTheme.Colors.lcdDark)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(AppTheme.Colors.lcdLight)
                .overlay(
                    Capsule()
                        .stroke(AppTheme.Colors.lcdDark, lineWidth: 1.5)
                )
        )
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
            onSend: { message in viewModel.sendChat(message) },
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

// MARK: - Quick Chat Bubbles

struct QuickChatBubblesViewState: Equatable {
    let stage: EvolutionStage
}

struct QuickChatBubblesView: View, Equatable {
    let state: QuickChatBubblesViewState
    let onChat: (String) -> Void

    static func == (lhs: QuickChatBubblesView, rhs: QuickChatBubblesView) -> Bool {
        // Functions are not equatable, so we ignore them for equality check
        // This is safe because the action usually comes from the same ViewModel instance
        return lhs.state == rhs.state
    }

    private var phrases: [String] {
        switch state.stage {
        case .egg: return []
        case .baby: return ["Hi!", "Love!", "Play?"]
        case .child: return ["Hello!", "Play?", "Love you!"]
        default: return ["Hey!", "Chat?", "Play!"]
        }
    }

    var body: some View {
        HStack(spacing: 8) {
            ForEach(phrases, id: \.self) { phrase in
                Button(action: { onChat(phrase) }) {
                    Text(phrase)
                        .font(.system(size: 9, weight: .medium, design: .monospaced))
                        .foregroundColor(AppTheme.Colors.lcdDark)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            Capsule()
                                .fill(AppTheme.Colors.lcdBackground.opacity(0.5))
                                .overlay(
                                    Capsule()
                                        .stroke(AppTheme.Colors.lcdDark.opacity(0.6), lineWidth: 1)
                                )
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Status Indicator

struct StatusIndicator: View {
    let iconType: PixelIconType
    let active: Bool
    @State private var isPulsing = false

    var body: some View {
        PixelIcon(type: iconType, size: 14, color: AppTheme.Colors.lcdDark)
            .opacity(active ? 1 : 0.15)
            .scaleEffect(active && isPulsing ? 1.15 : 1.0)
            .animation(.spring(response: 0.3), value: active)
            .onChange(of: active) { _, isActive in
                if isActive {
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
