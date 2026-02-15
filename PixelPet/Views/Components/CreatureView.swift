import SwiftUI

/// State for CreatureView to enable Equatable conformance
struct CreatureViewState: Equatable {
    let speech: String?
    let stage: EvolutionStage
    let mood: Mood
    let isSleeping: Bool
    let isDead: Bool
    let isSick: Bool
}

/// Animated creature display
struct CreatureView: View, Equatable {
    let viewModel: GameViewModel
    let state: CreatureViewState

    static func == (lhs: CreatureView, rhs: CreatureView) -> Bool {
        return lhs.state == rhs.state && lhs.viewModel === rhs.viewModel
    }

    var body: some View {
        VStack(spacing: 0) {
            // Chat bubble
            if let speech = state.speech {
                ChatBubbleView(text: speech, stage: state.stage)
                    .equatable()
                    .transition(.scale.combined(with: .opacity))
                    .onTapGesture {
                        viewModel.creatureAI.clearSpeech()
                    }
            }
            
            // Creature sprite with isolated animation state
            BouncingCreatureSprite(
                stage: state.stage,
                mood: state.mood,
                isSleeping: state.isSleeping,
                isDead: state.isDead,
                isSick: state.isSick,
                onChatRequest: {
                    viewModel.showingChat = true
                }
            )
            .equatable()
        }
    }
}

#Preview {
    ZStack {
        AppTheme.Colors.lcdBackground
        CreatureView(
            viewModel: GameViewModel(),
            state: CreatureViewState(
                speech: "Hello!",
                stage: .baby,
                mood: .happy,
                isSleeping: false,
                isDead: false,
                isSick: false
            )
        )
    }
}
