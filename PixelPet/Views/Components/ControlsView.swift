import SwiftUI

/// Control buttons matching the wireframe layout
struct ControlsView: View, Equatable {
    // Explicit dependencies to enable Equatable conformance and prevent unnecessary re-renders
    let isSleeping: Bool
    let feedCooldown: Date
    let playCooldown: Date
    let cleanCooldown: Date
    let trainingCooldown: Date

    // Actions are passed via viewModel reference (not observed)
    let viewModel: GameViewModel

    static func == (lhs: ControlsView, rhs: ControlsView) -> Bool {
        return lhs.isSleeping == rhs.isSleeping &&
               lhs.feedCooldown == rhs.feedCooldown &&
               lhs.playCooldown == rhs.playCooldown &&
               lhs.cleanCooldown == rhs.cleanCooldown &&
               lhs.trainingCooldown == rhs.trainingCooldown &&
               lhs.viewModel === rhs.viewModel
    }

    var body: some View {
        VStack(spacing: 12) {
            // Top row: Menu, Chat, Clear, Status
            HStack(spacing: 12) {
                CircleButton(iconType: .menu, action: { viewModel.showingMenu = true })
                CircleButton(iconType: .chat, action: { viewModel.showingChat.toggle() })
                SmallButton(icon: "○", action: { viewModel.clearFeedback() })
                OvalButton(iconType: .info, action: { viewModel.showingStats = true })
            }

            // Bottom row: Feed, Play, Clean, Train
            HStack(spacing: 12) {
                TriangleButton(
                    iconType: .feed,
                    label: "FEED",
                    action: { viewModel.feed() },
                    cooldownEnd: feedCooldown,
                    cooldownDuration: AppTheme.Cooldowns.feed
                )
                SquareButton(
                    iconType: .play,
                    label: "PLAY",
                    action: { viewModel.play() },
                    cooldownEnd: playCooldown,
                    cooldownDuration: AppTheme.Cooldowns.play
                )
                DiamondButton(
                    iconType: .clean,
                    label: "CLEAN",
                    action: { viewModel.clean() },
                    cooldownEnd: cleanCooldown,
                    cooldownDuration: AppTheme.Cooldowns.clean
                )
                TriangleButton(
                    iconType: .train,
                    label: "TRAIN",
                    action: { viewModel.train() },
                    cooldownEnd: trainingCooldown,
                    cooldownDuration: AppTheme.Cooldowns.training
                )
            }

            // Special button: Sleep
            SpecialButton(
                iconType: isSleeping ? .wake : .sleep,
                label: isSleeping ? "WAKE" : "SLEEP",
                action: { viewModel.toggleSleep() }
            )
        }
    }
}

// MARK: - Button Styles

struct CircleButton: View {
    let iconType: PixelIconType
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            PixelIcon(type: iconType, size: 20, color: AppTheme.Colors.lcdDark)
                .frame(width: AppTheme.Sizing.buttonSize, height: AppTheme.Sizing.buttonSize)
                .background(
                    Circle()
                        .fill(AppTheme.Colors.buttonPrimary)
                        .shadow(color: AppTheme.Colors.buttonShadow, radius: 0, x: 0, y: 4)
                )
                .overlay(
                    Circle()
                        .stroke(AppTheme.Colors.deviceBorder, lineWidth: 3)
                )
        }
        .buttonStyle(BounceButtonStyle())
    }
}

struct SmallButton: View {
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(icon)
                .font(.system(size: 12))
                .frame(width: 36, height: 36)
                .background(
                    Circle()
                        .fill(AppTheme.Colors.buttonPrimary)
                        .shadow(color: AppTheme.Colors.buttonShadow, radius: 0, x: 0, y: 3)
                )
                .overlay(
                    Circle()
                        .stroke(AppTheme.Colors.deviceBorder, lineWidth: 2)
                )
        }
        .buttonStyle(BounceButtonStyle())
    }
}

struct OvalButton: View {
    let iconType: PixelIconType
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            PixelIcon(type: iconType, size: 20, color: AppTheme.Colors.lcdDark)
                .frame(width: 70, height: AppTheme.Sizing.buttonSize)
                .background(
                    Capsule()
                        .fill(AppTheme.Colors.buttonPrimary)
                        .shadow(color: AppTheme.Colors.buttonShadow, radius: 0, x: 0, y: 4)
                )
                .overlay(
                    Capsule()
                        .stroke(AppTheme.Colors.deviceBorder, lineWidth: 3)
                )
        }
        .buttonStyle(BounceButtonStyle())
    }
}

struct SquareButton: View {
    let iconType: PixelIconType
    let label: String
    let action: () -> Void
    var cooldownEnd: Date = .distantPast
    var cooldownDuration: TimeInterval = 0

    var body: some View {
        Button(action: action) {
            ZStack {
                VStack(spacing: 2) {
                    PixelIcon(type: iconType, size: 20, color: AppTheme.Colors.lcdDark)
                    Text(label)
                        .font(.system(size: 6, weight: .bold, design: .monospaced))
                        .foregroundColor(AppTheme.Colors.deviceBorder)
                }
                .frame(width: AppTheme.Sizing.buttonSize, height: AppTheme.Sizing.buttonSize)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(AppTheme.Colors.buttonPrimary)
                        .shadow(color: AppTheme.Colors.buttonShadow, radius: 0, x: 0, y: 4)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(AppTheme.Colors.deviceBorder, lineWidth: 3)
                )

                CooldownOverlayRectView(
                    cooldownEnd: cooldownEnd,
                    duration: cooldownDuration,
                    cornerRadius: 12
                )
            }
        }
        .buttonStyle(BounceButtonStyle())
    }
}

struct DiamondButton: View {
    let iconType: PixelIconType
    let label: String
    let action: () -> Void
    var cooldownEnd: Date = .distantPast
    var cooldownDuration: TimeInterval = 0

    var body: some View {
        Button(action: action) {
            ZStack {
                VStack(spacing: 2) {
                    PixelIcon(type: iconType, size: 20, color: AppTheme.Colors.lcdDark)
                        .rotationEffect(.degrees(-45))
                    Text(label)
                        .font(.system(size: 6, weight: .bold, design: .monospaced))
                        .foregroundColor(AppTheme.Colors.deviceBorder)
                        .rotationEffect(.degrees(-45))
                }
                .frame(width: AppTheme.Sizing.buttonSize, height: AppTheme.Sizing.buttonSize)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(AppTheme.Colors.buttonPrimary)
                        .shadow(color: AppTheme.Colors.buttonShadow, radius: 0, x: 0, y: 4)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(AppTheme.Colors.deviceBorder, lineWidth: 3)
                )
                .rotationEffect(.degrees(45))

                CooldownOverlayRectView(
                    cooldownEnd: cooldownEnd,
                    duration: cooldownDuration,
                    cornerRadius: 12
                )
                .rotationEffect(.degrees(45))
            }
        }
        .buttonStyle(BounceButtonStyle())
    }
}

struct TriangleButton: View {
    let iconType: PixelIconType
    let label: String
    let action: () -> Void
    var cooldownEnd: Date = .distantPast
    var cooldownDuration: TimeInterval = 0

    var body: some View {
        Button(action: action) {
            ZStack {
                VStack(spacing: 4) {
                    PixelIcon(type: iconType, size: 18, color: AppTheme.Colors.lcdDark)
                    Text(label)
                        .font(.system(size: 6, weight: .bold, design: .monospaced))
                        .foregroundColor(AppTheme.Colors.deviceBorder)
                }
                .frame(width: 50, height: 50)
                .background(
                    Triangle()
                        .fill(AppTheme.Colors.buttonPrimary)
                        .shadow(color: AppTheme.Colors.buttonShadow, radius: 0, x: 0, y: 4)
                )
                .overlay(
                    Triangle()
                        .stroke(AppTheme.Colors.deviceBorder, lineWidth: 3)
                )

                CooldownOverlayView(
                    cooldownEnd: cooldownEnd,
                    duration: cooldownDuration
                )
            }
        }
        .buttonStyle(BounceButtonStyle())
    }
}

struct SpecialButton: View {
    let iconType: PixelIconType
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                PixelIcon(type: iconType, size: 28, color: AppTheme.Colors.lcdDark)
                Text(label)
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .foregroundColor(AppTheme.Colors.lcdDark)
            }
            .frame(
                width: AppTheme.Sizing.specialButtonSize, height: AppTheme.Sizing.specialButtonSize
            )
            .background(
                Circle()
                    .fill(AppTheme.Colors.lcdLight)
                    .shadow(color: AppTheme.Colors.lcdMid, radius: 0, x: 0, y: 6)
            )
            .overlay(
                Circle()
                    .stroke(AppTheme.Colors.lcdDark, lineWidth: 3)
            )
        }
        .buttonStyle(BounceButtonStyle())
    }
}

// MARK: - Triangle Shape

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Bounce Button Style

struct BounceButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .offset(y: configuration.isPressed ? 2 : 0)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

#Preview {
    ZStack {
        AppTheme.Colors.deviceBackground
        ControlsView(
            isSleeping: false,
            feedCooldown: .distantPast,
            playCooldown: .distantPast,
            cleanCooldown: .distantPast,
            trainingCooldown: .distantPast,
            viewModel: GameViewModel()
        )
    }
}
