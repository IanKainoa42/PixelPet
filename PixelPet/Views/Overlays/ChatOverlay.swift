import SwiftUI

/// Chat overlay for talking to the creature
struct ChatOverlay: View {
    @EnvironmentObject var viewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ChatOverlayContentView(
            stage: viewModel.state.stage,
            isLLMAvailable: viewModel.creatureAI.isLLMAvailable,
            currentSpeech: viewModel.creatureAI.currentSpeech,
            isThinking: viewModel.creatureAI.isThinking,
            onSend: { message in
                viewModel.sendChat(message)
            },
            onClose: {
                dismiss()
            }
        )
        .equatable()
    }
}

/// Extracted content view for Chat to enable Equatable and prevent re-renders
struct ChatOverlayContentView: View, Equatable {
    let stage: EvolutionStage
    let isLLMAvailable: Bool
    let currentSpeech: String?
    let isThinking: Bool
    let onSend: (String) -> Void
    let onClose: () -> Void

    @State private var messageText = ""
    @FocusState private var isInputFocused: Bool
    
    static func == (lhs: ChatOverlayContentView, rhs: ChatOverlayContentView) -> Bool {
        return lhs.stage == rhs.stage &&
               lhs.isLLMAvailable == rhs.isLLMAvailable &&
               lhs.currentSpeech == rhs.currentSpeech &&
               lhs.isThinking == rhs.isThinking
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.screenBackground
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Creature display
                    VStack(spacing: 8) {
                        Text(stage.sprite)
                            .font(.system(size: 60))
                        
                        Text(stage.displayName)
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(AppTheme.Colors.screenText)
                        
                        // LLM status
                        HStack(spacing: 4) {
                            Circle()
                                .fill(isLLMAvailable ? Color.green : Color.orange)
                                .frame(width: 8, height: 8)
                            Text(isLLMAvailable ? "AI Connected" : "Offline Mode")
                                .font(.system(size: 8, design: .monospaced))
                                .foregroundColor(AppTheme.Colors.screenText.opacity(0.6))
                        }
                    }
                    .padding()
                    
                    // Current speech bubble
                    if let speech = currentSpeech {
                        Text(speech)
                            .font(.system(size: 14))
                            .foregroundColor(AppTheme.Colors.screenText)
                            .multilineTextAlignment(.center)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white)
                            )
                            .padding(.horizontal)
                            .transition(.scale.combined(with: .opacity))
                    }
                    
                    if isThinking {
                        HStack(spacing: 4) {
                            ForEach(0..<3) { i in
                                Circle()
                                    .fill(AppTheme.Colors.screenText)
                                    .frame(width: 8, height: 8)
                                    .opacity(0.5)
                            }
                        }
                        .padding()
                    }
                    
                    Spacer()
                    
                    // Vocabulary info for younger stages
                    if stage == .baby {
                        Text("Baby can only say simple sounds!")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(AppTheme.Colors.screenText.opacity(0.6))
                            .padding(.bottom, 8)
                    } else if stage == .child {
                        Text("Child is learning to talk - try teaching new words!")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(AppTheme.Colors.screenText.opacity(0.6))
                            .padding(.bottom, 8)
                    }
                    
                    // Quick phrases
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(quickPhrases, id: \.self) { phrase in
                                Button(action: { sendMessage(phrase) }) {
                                    Text(phrase)
                                        .font(.system(size: 10, design: .monospaced))
                                        .foregroundColor(AppTheme.Colors.screenText)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(
                                            Capsule()
                                                .fill(Color.white.opacity(0.5))
                                        )
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.bottom, 8)
                    
                    // Input field
                    HStack(spacing: 12) {
                        TextField("Say something...", text: $messageText)
                            .textFieldStyle(.plain)
                            .font(.system(size: 14))
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.white)
                            )
                            .focused($isInputFocused)
                            .onSubmit {
                                sendMessage(messageText)
                            }
                        
                        Button(action: { sendMessage(messageText) }) {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.system(size: 32))
                                .foregroundColor(AppTheme.Colors.accentPurple)
                        }
                        .disabled(messageText.isEmpty)
                    }
                    .padding()
                    .background(AppTheme.Colors.deviceBackground)
                }
            }
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: currentSpeech)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close", action: onClose)
                        .foregroundColor(AppTheme.Colors.screenText)
                }
            }
        }
    }
    
    private var quickPhrases: [String] {
        switch stage {
        case .baby:
            return ["Hi!", "I love you!", "Are you hungry?", "Good baby!"]
        case .child:
            return ["What's your name?", "Do you want to play?", "I love you!", "What's your favorite food?"]
        case .teen:
            return ["How are you?", "Let's play a game!", "What do you think?", "I missed you!"]
        default:
            return ["Hello!", "How are you feeling?", "Let's play a game!", "Tell me a joke!", "I love you!"]
        }
    }
    
    private func sendMessage(_ message: String) {
        guard !message.isEmpty else { return }
        onSend(message)
        messageText = ""
        isInputFocused = false
    }
}

#Preview {
    ChatOverlay()
        .environmentObject(GameViewModel())
}
