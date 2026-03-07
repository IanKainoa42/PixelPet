import SwiftUI

/// State for QuickChatBubblesView to enable Equatable conformance and memoization
struct QuickChatBubblesViewState: Equatable {
    let stage: EvolutionStage
}

/// Displays quick-tap chat suggestion bubbles based on the creature's evolution stage
struct QuickChatBubblesView: View, Equatable {
    let state: QuickChatBubblesViewState
    let onChat: (String) -> Void

    static func == (lhs: QuickChatBubblesView, rhs: QuickChatBubblesView) -> Bool {
        lhs.state == rhs.state
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(suggestions, id: \.self) { phrase in
                    Button(action: { onChat(phrase) }) {
                        Text(phrase)
                            .font(.system(size: 10, weight: .medium, design: .monospaced))
                            .foregroundColor(AppTheme.Colors.lcdDark)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(
                                Capsule()
                                    .fill(AppTheme.Colors.lcdLight)
                                    .overlay(
                                        Capsule()
                                            .stroke(AppTheme.Colors.lcdDark, lineWidth: 1)
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var suggestions: [String] {
        switch state.stage {
        case .baby:
            return ["Hi!", "Love you!", "Play!"]
        case .child:
            return ["Hey!", "Wanna play?", "How are you?"]
        case .teen:
            return ["What's up?", "Let's play!", "Tell me something"]
        default:
            return ["Hello!", "How are you?", "Let's chat!"]
        }
    }
}
