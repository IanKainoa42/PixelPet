import SwiftUI

/// Control buttons matching the wireframe layout
struct ControlsView: View {
    @EnvironmentObject var viewModel: GameViewModel
    
    var body: some View {
        VStack(spacing: 12) {
            // Top row: Menu, Select, Back, Status
            HStack(spacing: 12) {
                CircleButton(icon: "☰", action: { viewModel.showingMenu = true })
                SmallButton(icon: "●", action: {})
                SmallButton(icon: "○", action: { viewModel.clearFeedback() })
                OvalButton(icon: "ℹ️", action: { viewModel.showingStats = true })
            }
            
            // Bottom row: Feed, Play, Clean, Discipline
            HStack(spacing: 12) {
                TriangleButton(icon: "🍔", label: "FEED", action: { viewModel.feed() })
                SquareButton(icon: "🎮", label: "PLAY", action: { viewModel.play() })
                DiamondButton(icon: "🧹", label: "CLEAN", action: { viewModel.clean() })
                TriangleButton(icon: "👆", label: "TRAIN", action: { viewModel.discipline() })
            }
            
            // Special button: Sleep
            SpecialButton(
                icon: viewModel.state.isSleeping ? "☀️" : "💤",
                label: viewModel.state.isSleeping ? "WAKE" : "SLEEP",
                action: { viewModel.toggleSleep() }
            )
        }
    }
}

// MARK: - Button Styles

struct CircleButton: View {
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(icon)
                .font(.system(size: 20))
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
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(icon)
                .font(.system(size: 20))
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
    let icon: String
    let label: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Text(icon)
                    .font(.system(size: 20))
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
        }
        .buttonStyle(BounceButtonStyle())
    }
}

struct DiamondButton: View {
    let icon: String
    let label: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Text(icon)
                    .font(.system(size: 20))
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
        }
        .buttonStyle(BounceButtonStyle())
    }
}

struct TriangleButton: View {
    let icon: String
    let label: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(icon)
                    .font(.system(size: 18))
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
        }
        .buttonStyle(BounceButtonStyle())
    }
}

struct SpecialButton: View {
    let icon: String
    let label: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(icon)
                    .font(.system(size: 28))
                Text(label)
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .foregroundColor(.white.opacity(0.8))
            }
            .frame(width: AppTheme.Sizing.specialButtonSize, height: AppTheme.Sizing.specialButtonSize)
            .background(
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [AppTheme.Colors.accentPurple, Color.purple],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: AppTheme.Colors.accentPurple.opacity(0.4), radius: 10, x: 0, y: 0)
                    .shadow(color: Color.purple.opacity(0.8), radius: 0, x: 0, y: 6)
            )
            .overlay(
                Circle()
                    .stroke(Color.purple.opacity(0.8), lineWidth: 3)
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
        ControlsView()
            .environmentObject(GameViewModel())
    }
}
