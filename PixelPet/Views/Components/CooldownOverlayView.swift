import SwiftUI

/// A pixelated cooldown overlay that shows remaining time with an animated circular progress
// Note: Uses TimelineView for smoother animation and less overhead
struct CooldownOverlayView: View, Equatable {
    let cooldownEnd: Date
    let duration: TimeInterval

    static func == (lhs: CooldownOverlayView, rhs: CooldownOverlayView) -> Bool {
        return lhs.cooldownEnd == rhs.cooldownEnd && lhs.duration == rhs.duration
    }

    var body: some View {
        if CooldownLogic.isActive(now: Date(), end: cooldownEnd) {
            TimelineView(.animation) { context in
                let now = context.date
                let progress = CooldownLogic.progress(now: now, end: cooldownEnd, duration: duration)
                let isActive = CooldownLogic.isActive(now: now, end: cooldownEnd)

                ZStack {
                    if isActive {
                        // Darkening overlay
                        Circle()
                            .fill(AppTheme.Colors.lcdDark.opacity(0.6))

                        // Circular progress indicator (inverted - shows depleting)
                        Circle()
                            .trim(from: 0, to: progress)
                            .stroke(
                                AppTheme.Colors.lcdLight,
                                style: StrokeStyle(lineWidth: 3, lineCap: .butt, dash: [4, 2])
                            )
                            .rotationEffect(.degrees(-90))
                        // Note: .animation modifier on the shape is removed because TimelineView drives the update smoothly

                        // Timer icon
                        PixelIcon(type: .timer, size: 14, color: AppTheme.Colors.lcdLight)
                            .equatable()
                            .modifier(HourglassWiggle())
                    }
                }
            }
        }
    }
}

/// Wiggle animation for the hourglass
struct HourglassWiggle: ViewModifier {
    @State private var isWiggling = false

    func body(content: Content) -> some View {
        content
            .rotationEffect(.degrees(isWiggling ? 10 : -10))
            .onAppear {
                withAnimation(.easeInOut(duration: 0.3).repeatForever(autoreverses: true)) {
                    isWiggling = true
                }
            }
    }
}

/// A rectangular version for non-circular buttons
struct CooldownOverlayRectView: View, Equatable {
    let cooldownEnd: Date
    let duration: TimeInterval
    let cornerRadius: CGFloat

    static func == (lhs: CooldownOverlayRectView, rhs: CooldownOverlayRectView) -> Bool {
        return lhs.cooldownEnd == rhs.cooldownEnd && lhs.duration == rhs.duration && lhs.cornerRadius == rhs.cornerRadius
    }

    var body: some View {
        if CooldownLogic.isActive(now: Date(), end: cooldownEnd) {
            TimelineView(.animation) { context in
                let now = context.date
                let progress = CooldownLogic.progress(now: now, end: cooldownEnd, duration: duration)
                let isActive = CooldownLogic.isActive(now: now, end: cooldownEnd)

                ZStack {
                    if isActive {
                        // Darkening overlay
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(AppTheme.Colors.lcdDark.opacity(0.6))

                        // Progress bar at bottom
                        VStack {
                            Spacer()

                            // Note: Using Canvas instead of HStack/ForEach for high-frequency updates
                            Canvas { context, size in
                                let segmentCount = 5
                                let spacing: CGFloat = 2.0
                                let totalSpacing = CGFloat(segmentCount - 1) * spacing
                                let segmentWidth = (size.width - totalSpacing) / CGFloat(segmentCount)
                                let segmentHeight: CGFloat = 4.0
                                let yOffset = (size.height - segmentHeight) / 2.0

                                for index in 0..<segmentCount {
                                    let segmentThreshold = Double(index + 1) / 5.0
                                    let xOffset = CGFloat(index) * (segmentWidth + spacing)
                                    let rect = CGRect(x: xOffset, y: yOffset, width: segmentWidth, height: segmentHeight)

                                    let color = progress >= segmentThreshold
                                        ? AppTheme.Colors.lcdLight
                                        : AppTheme.Colors.lcdLight.opacity(0.3)

                                    context.fill(Path(rect), with: .color(color))
                                }
                            }
                            .frame(height: 8)
                            .padding(.horizontal, 4)
                        }

                        // Timer icon
                        PixelIcon(type: .timer, size: 12, color: AppTheme.Colors.lcdLight)
                            .equatable()
                            .modifier(HourglassWiggle())
                    }
                }
            }
        }
    }
}

#Preview {
    VStack(spacing: 40) {
        // Circle button preview with cooldown
        ZStack {
            Circle()
                .fill(AppTheme.Colors.buttonPrimary)
                .frame(width: 56, height: 56)

            PixelIcon(type: .feed, size: 20, color: AppTheme.Colors.lcdDark)

            CooldownOverlayView(
                cooldownEnd: Date().addingTimeInterval(3),
                duration: 3
            )
        }
        .frame(width: 56, height: 56)

        // Square button preview with cooldown
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(AppTheme.Colors.buttonPrimary)
                .frame(width: 56, height: 56)

            PixelIcon(type: .play, size: 20, color: AppTheme.Colors.lcdDark)

            CooldownOverlayRectView(
                cooldownEnd: Date().addingTimeInterval(5),
                duration: 5,
                cornerRadius: 12
            )
        }
        .frame(width: 56, height: 56)
    }
    .padding()
    .background(AppTheme.Colors.deviceBackground)
}
