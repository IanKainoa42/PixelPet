import SwiftUI

/// Speech bubble above the creature
struct ChatBubbleView: View, Equatable {
    let text: String
    let stage: EvolutionStage
    
    static func == (lhs: ChatBubbleView, rhs: ChatBubbleView) -> Bool {
        return lhs.text == rhs.text && lhs.stage == rhs.stage
    }

    var body: some View {
        VStack(spacing: 0) {
            Text(text)
                .font(fontForStage)
                .foregroundColor(AppTheme.Colors.screenText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white)
                        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 2)
                )
            
            // Speech bubble tail
            Triangle()
                .fill(Color.white)
                .frame(width: 12, height: 8)
                .rotationEffect(.degrees(180))
                .offset(y: -1)
        }
        .frame(maxWidth: 200)
        .padding(.bottom, 8)
    }
    
    internal var fontForStage: Font {
        switch stage {
        case .egg:
            return .system(size: 14)
        case .baby:
            return .system(size: 18, weight: .bold, design: .rounded)
        case .child:
            return .system(size: 14, weight: .medium, design: .rounded)
        case .teen:
            return .system(size: 12, design: .rounded)
        default:
            return .system(size: 12)
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        ChatBubbleView(text: "Peep! 🐣", stage: .baby)
        ChatBubbleView(text: "I wanna play! Can we play?", stage: .child)
        ChatBubbleView(text: "That's like, totally cool I guess 😎", stage: .teen)
    }
    .padding()
    .background(AppTheme.Colors.screenBackground)
}
