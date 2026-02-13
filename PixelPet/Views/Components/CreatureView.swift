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

    @State private var bounceOffset: CGFloat = 0
    @State private var isAnimating = false
    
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
            
            // Creature sprite
            ZStack {
                // Creature
                Text(state.stage.sprite)
                    .font(.system(size: 80))
                    .offset(y: bounceOffset)
                    .modifier(CreatureStateModifier(isDead: state.isDead, isSick: state.isSick))
                
                // Mood indicator (small, to the side)
                if !state.isSleeping {
                    Text(state.mood.emoji)
                        .font(.system(size: 20))
                        .offset(x: 50, y: -30)
                        .opacity(0.8)
                }
                
                // Sleep zzz's
                if state.isSleeping {
                    FloatingZZZ()
                        .offset(x: 40, y: -40)
                }
            }
            .frame(height: 120)
            
            // Shadow
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [AppTheme.Colors.lcdDark.opacity(0.3), Color.clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 40
                    )
                )
                .frame(width: 80, height: 20)
                .scaleEffect(x: state.isSleeping ? 0.8 : (1 - bounceOffset / 100))
                .opacity(state.isSleeping ? 0.2 : 0.3)
        }
        .onAppear {
            startBouncing()
        }
        .onTapGesture {
            handleTap()
        }
    }
    
    private func startBouncing() {
        guard !state.isSleeping && !state.isDead else { return }
        
        withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) {
            bounceOffset = -10
        }
    }
    
    private func handleTap() {
        // Show chat or make creature speak
        if state.stage.canTalk {
            viewModel.showingChat = true
        } else if state.stage == .egg {
            // Egg wiggles
            withAnimation(.easeInOut(duration: 0.1).repeatCount(5, autoreverses: true)) {
                bounceOffset = -5
            }
        }
    }
}

// MARK: - Creature State Modifier

struct CreatureStateModifier: ViewModifier {
    let isDead: Bool
    let isSick: Bool
    
    func body(content: Content) -> some View {
        content
            .grayscale(isDead ? 1 : 0)
            .opacity(isDead ? 0.5 : 1)
            .rotationEffect(.degrees(isDead ? 90 : 0))
            .saturation(isSick ? 0.5 : 1)
            .modifier(SickWobbleModifier(isSick: isSick))
    }
}

struct SickWobbleModifier: ViewModifier {
    let isSick: Bool
    @State private var wobbleAngle: Double = 0
    
    func body(content: Content) -> some View {
        content
            .rotationEffect(.degrees(wobbleAngle))
            .onAppear {
                if isSick {
                    withAnimation(.easeInOut(duration: 0.3).repeatForever(autoreverses: true)) {
                        wobbleAngle = 5
                    }
                }
            }
            .onChange(of: isSick) { _, newValue in
                if newValue {
                    withAnimation(.easeInOut(duration: 0.3).repeatForever(autoreverses: true)) {
                        wobbleAngle = 5
                    }
                } else {
                    withAnimation {
                        wobbleAngle = 0
                    }
                }
            }
    }
}

// MARK: - Floating ZZZ

struct FloatingZZZ: View {
    @State private var offset: CGFloat = 0
    @State private var opacity: Double = 1
    
    var body: some View {
        PixelIcon(type: .sleep, size: 24, color: AppTheme.Colors.lcdDark)
            .offset(y: offset)
            .opacity(opacity)
            .onAppear {
                withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: false)) {
                    offset = -20
                    opacity = 0.3
                }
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
