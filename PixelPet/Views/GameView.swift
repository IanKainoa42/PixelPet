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
        let actionFeedback: LCDViewState.ActionFeedback?
        if let feedback = viewModel.actionFeedback {
            actionFeedback = LCDViewState.ActionFeedback(iconType: feedback.iconType, text: feedback.text)
        } else {
            actionFeedback = nil
        }

        return LCDView(
            state: LCDViewState(
                lives: viewModel.state.lives,
                energy: Int(viewModel.state.energy),
                training: Int(viewModel.state.training),
                health: Int(viewModel.state.health),
                hunger: Int(viewModel.state.hunger),
                hygiene: Int(viewModel.state.hygiene),
                needsHungryIndicator: viewModel.needsHungryIndicator,
                needsSleepyIndicator: viewModel.needsSleepyIndicator,
                needsDirtyIndicator: viewModel.needsDirtyIndicator,
                needsSickIndicator: viewModel.needsSickIndicator,
                stage: viewModel.state.stage,
                mood: viewModel.currentMood,
                speech: viewModel.creatureAI.currentSpeech,
                isSleeping: viewModel.state.isSleeping,
                isDead: viewModel.state.isDead,
                isSick: viewModel.state.isSick,
                actionFeedback: actionFeedback,
                showingChat: viewModel.showingChat
            ),
            viewModel: viewModel
        )
        .equatable()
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
        InlineChatView()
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

#Preview {
    GameView()
        .environmentObject(GameViewModel())
}
