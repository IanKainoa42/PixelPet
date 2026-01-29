import SwiftUI

/// State for InlineChatView to enable Equatable conformance
struct InlineChatViewState: Equatable {
    let stage: EvolutionStage
}

/// Inline chat input panel with clean composition
struct InlineChatView: View, Equatable {
    let state: InlineChatViewState
    let onSend: (String) -> Void
    let onClose: () -> Void

    @State private var messageText = ""
    @FocusState private var isInputFocused: Bool

    static func == (lhs: InlineChatView, rhs: InlineChatView) -> Bool {
        return lhs.state == rhs.state
    }

    var body: some View {
        VStack(spacing: 12) {
            // Header with close button
            HStack {
                Text("Chat")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(AppTheme.Colors.lcdDark)

                Spacer()

                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(AppTheme.Colors.lcdDark)
                        .frame(width: 24, height: 24)
                        .background(Circle().fill(AppTheme.Colors.lcdBackground))
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)

            // Quick suggestion bubbles
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(quickPhrases, id: \.self) { phrase in
                        Button(action: { sendMessage(phrase) }) {
                            Text(phrase)
                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                                .foregroundColor(AppTheme.Colors.lcdDark)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(
                                    Capsule()
                                        .fill(AppTheme.Colors.lcdBackground)
                                        .overlay(
                                            Capsule()
                                                .stroke(AppTheme.Colors.lcdDark, lineWidth: 1)
                                        )
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }

            // Input row
            HStack(spacing: 12) {
                TextField("Say something...", text: $messageText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 14, design: .monospaced))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(AppTheme.Colors.lcdBackground)
                            .overlay(
                                RoundedRectangle(cornerRadius: 24)
                                    .stroke(AppTheme.Colors.lcdDark, lineWidth: 2)
                            )
                    )
                    .focused($isInputFocused)
                    .onSubmit { sendMessage(messageText) }

                Button(action: { sendMessage(messageText) }) {
                    PixelIcon(
                        type: .chat, size: 20,
                        color: messageText.isEmpty
                            ? AppTheme.Colors.lcdMid : AppTheme.Colors.lcdLight
                    )
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(
                                messageText.isEmpty
                                    ? AppTheme.Colors.lcdLight : AppTheme.Colors.lcdDark)
                    )
                    .overlay(
                        Circle()
                            .stroke(AppTheme.Colors.lcdDark, lineWidth: 2)
                    )
                }
                .disabled(messageText.isEmpty)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isInputFocused = true
            }
        }
    }

    private var quickPhrases: [String] {
        switch state.stage {
        case .baby:
            return ["Hi!", "Love you!", "Hungry?", "Sleepy?", "Play!"]
        case .child:
            return ["What's your name?", "Wanna play?", "I love you!", "How are you?"]
        case .teen:
            return ["Hey!", "Let's play!", "What's up?", "Tell me something"]
        default:
            return ["Hello!", "How are you?", "Let's play!", "Tell me something!", "I love you!"]
        }
    }

    private func sendMessage(_ message: String) {
        guard !message.isEmpty else { return }
        messageText = ""
        onSend(message)
    }
}

#Preview {
    VStack {
        Spacer()
        InlineChatView(
            state: InlineChatViewState(stage: .child),
            onSend: { _ in },
            onClose: {}
        )
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppTheme.Colors.lcdLight)
        )
        .padding()
    }
    .background(AppTheme.Colors.lcdMid)
}
