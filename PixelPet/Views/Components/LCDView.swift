import SwiftUI

/// State for LCDView to enable Equatable conformance and memoization
struct LCDViewState: Equatable {
    // Nested States
    let stats: StatsBarViewState
    let indicators: StatusIndicatorsViewState
    let creature: CreatureViewState

    // Progress Bars (Values used directly in grid)
    let hunger: Int
    let hygiene: Int

    // Chat/Feedback
    let actionFeedback: ActionFeedback?
    let showingChat: Bool

    // Helper wrapper for tuple to make it Equatable
    struct ActionFeedback: Equatable {
        let iconType: PixelIconType?
        let text: String

        static func == (lhs: ActionFeedback, rhs: ActionFeedback) -> Bool {
            lhs.iconType == rhs.iconType && lhs.text == rhs.text
        }
    }
}

struct LCDView: View, Equatable {
    let state: LCDViewState
    let viewModel: GameViewModel

    static func == (lhs: LCDView, rhs: LCDView) -> Bool {
        lhs.state == rhs.state && lhs.viewModel === rhs.viewModel
    }

    var body: some View {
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
                    StatsBarView(state: state.stats)
                        .equatable()

                    Spacer()

                    // Status warning indicators
                    StatusIndicatorsView(state: state.indicators)
                        .equatable()
                }
                .padding(.horizontal, 12)
                .padding(.top, 10)

                Spacer(minLength: 8)

                // Creature - centered and prominent
                CreatureView(
                    viewModel: viewModel,
                    state: state.creature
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
            if state.creature.isSleeping {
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
        .animation(.easeInOut(duration: 0.3), value: state.creature.isSleeping)
    }

    // MARK: - Progress Bars Grid

    private var progressBarsGrid: some View {
        VStack(spacing: 6) {
            HStack(spacing: 16) {
                ProgressBarView(iconType: .hunger, value: Double(state.hunger))
                    .equatable()
                ProgressBarView(iconType: .clean, value: Double(state.hygiene))
                    .equatable()
            }
            HStack(spacing: 16) {
                ProgressBarView(iconType: .sleep, value: Double(state.stats.energy))
                    .equatable()
                ProgressBarView(iconType: .train, value: Double(state.stats.training))
                    .equatable()
            }
        }
    }

    // MARK: - Bottom Feedback Area

    private var bottomFeedbackArea: some View {
        ZStack {
            // Action feedback takes priority
            if let feedback = state.actionFeedback {
                feedbackBubble(feedback)
                    .transition(.scale.combined(with: .opacity))
            } else if !state.showingChat && state.creature.stage != .egg {
                // Quick chat suggestions
                QuickChatBubblesView(
                    state: QuickChatBubblesViewState(stage: state.creature.stage),
                    onChat: viewModel.sendChat
                )
                .equatable()
                .transition(.opacity)
            }
        }
        .animation(
            .spring(response: 0.3, dampingFraction: 0.7), value: state.actionFeedback != nil)
    }

    private func feedbackBubble(_ feedback: LCDViewState.ActionFeedback) -> some View {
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
}

// MARK: - Factory Extension

extension LCDViewState {
    init(viewModel: GameViewModel) {
        self.init(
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
            actionFeedback: viewModel.actionFeedback.map {
                LCDViewState.ActionFeedback(iconType: $0.iconType, text: $0.text)
            },
            showingChat: viewModel.showingChat
        )
    }
}
