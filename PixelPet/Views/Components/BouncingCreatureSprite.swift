import SwiftUI

/// Isolated sprite component for the creature to prevent unnecessary re-renders of the parent view during animation.
struct BouncingCreatureSprite: View, Equatable {
    let stage: EvolutionStage
    let mood: Mood
    let isSleeping: Bool
    let isDead: Bool
    let isSick: Bool
    let onChatRequest: () -> Void

    @State private var bounceOffset: CGFloat = 0

    private static let shadowGradient = RadialGradient(
        colors: [AppTheme.Colors.lcdDark.opacity(0.3), Color.clear],
        center: .center,
        startRadius: 0,
        endRadius: 40
    )

    static func == (lhs: BouncingCreatureSprite, rhs: BouncingCreatureSprite) -> Bool {
        // Exclude onChatRequest from equality check as it's a closure and doesn't affect visual state
        return lhs.stage == rhs.stage &&
               lhs.mood == rhs.mood &&
               lhs.isSleeping == rhs.isSleeping &&
               lhs.isDead == rhs.isDead &&
               lhs.isSick == rhs.isSick
    }

    var body: some View {
        VStack(spacing: 0) {
            // Creature sprite
            ZStack {
                // Creature
                Text(stage.sprite)
                    .font(.system(size: 80))
                    .offset(y: bounceOffset)
                    .modifier(CreatureStateModifier(isDead: isDead, isSick: isSick))

                // Mood indicator (small, to the side)
                if !isSleeping {
                    Text(mood.emoji)
                        .font(.system(size: 20))
                        .offset(x: 50, y: -30)
                        .opacity(0.8)
                }

                // Sleep zzz's
                if isSleeping {
                    FloatingZZZ()
                        .offset(x: 40, y: -40)
                }
            }
            .frame(height: 120)

            // Shadow
            Ellipse()
                .fill(Self.shadowGradient)
                .frame(width: 80, height: 20)
                .scaleEffect(x: isSleeping ? 0.8 : (1 - bounceOffset / 100))
                .opacity(isSleeping ? 0.2 : 0.3)
        }
        .onAppear {
            updateBouncingState()
        }
        .onChange(of: isSleeping) { _, _ in updateBouncingState() }
        .onChange(of: isDead) { _, _ in updateBouncingState() }
        .onTapGesture {
            handleTap()
        }
    }

    private func updateBouncingState() {
        if isSleeping || isDead {
            withAnimation(.default) {
                bounceOffset = 0
            }
        } else {
            withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) {
                bounceOffset = -10
            }
        }
    }

    private func handleTap() {
        // Show chat or make creature speak
        if stage.canTalk {
            onChatRequest()
        } else if stage == .egg {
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
            .equatable()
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
