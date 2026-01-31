import SwiftUI

/// State for the LCD screen to enable efficient Equatable conformance
struct LCDViewState: Equatable {
    let stats: StatsBarViewState
    let indicators: StatusIndicatorsViewState
    let creature: CreatureViewState
    let hunger: Int
    let hygiene: Int
    let energy: Int
    let training: Int
    let feedbackIcon: PixelIconType?
    let feedbackText: String?
    let showingChat: Bool
    let stage: EvolutionStage
}

/// The main LCD screen component, extracted to isolate rendering updates
struct LCDView: View, Equatable {
    let viewModel: GameViewModel
    let state: LCDViewState

    static func == (lhs: LCDView, rhs: LCDView) -> Bool {
        return lhs.state == rhs.state && lhs.viewModel === rhs.viewModel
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
                ProgressBarView(iconType: .sleep, value: Double(state.energy))
                    .equatable()
                ProgressBarView(iconType: .train, value: Double(state.training))
                    .equatable()
            }
        }
    }

    // MARK: - Bottom Feedback Area

    private var bottomFeedbackArea: some View {
        ZStack {
            // Action feedback takes priority
            if let text = state.feedbackText {
                feedbackBubble(icon: state.feedbackIcon, text: text)
                    .transition(.scale.combined(with: .opacity))
            } else if !state.showingChat && state.stage != .egg {
                // Quick chat suggestions
                QuickChatBubblesView(
                    state: QuickChatBubblesViewState(stage: state.stage),
                    onChat: viewModel.sendChat
                )
                .equatable()
                .transition(.opacity)
            }
        }
        .animation(
            .spring(response: 0.3, dampingFraction: 0.7), value: state.feedbackText != nil)
    }

    private func feedbackBubble(icon: PixelIconType?, text: String) -> some View {
        HStack(spacing: 6) {
            if let iconType = icon {
                PixelIcon(type: iconType, size: 14, color: AppTheme.Colors.lcdDark)
            }
            Text(text)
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
