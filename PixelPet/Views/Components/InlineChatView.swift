import SwiftUI

/// Inline chat input panel with clean composition
struct InlineChatView: View {
    @EnvironmentObject var viewModel: GameViewModel
    @State private var messageText = ""
    @FocusState private var isInputFocused: Bool

    var body: some View {
        VStack(spacing: 12) {
            // Header with close button
            HStack {
                Text("Chat")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(AppTheme.Colors.lcdDark)

                Spacer()

                Button(action: { viewModel.showingChat = false }) {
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
        switch viewModel.state.stage {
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
        viewModel.sendChat(message)
    }
}

#Preview {
    VStack {
        Spacer()
        InlineChatView()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(AppTheme.Colors.lcdLight)
            )
            .padding()
            .environmentObject(GameViewModel())
    }
    .background(AppTheme.Colors.lcdMid)
}
