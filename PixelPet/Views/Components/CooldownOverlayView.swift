import SwiftUI

/// A pixelated cooldown overlay that shows remaining time with an animated circular progress
// Note: Uses .task based animation loop for better performance than TimelineView
struct CooldownOverlayView: View {
    let cooldownEnd: Date
    let duration: TimeInterval

    @State private var now = Date()

    var body: some View {
        if CooldownLogic.isActive(end: cooldownEnd, now: now) {
            ZStack {
                // Darkening overlay
                Circle()
                    .fill(AppTheme.Colors.lcdDark.opacity(0.6))

                // Progress from 1 (full cooldown) to 0 (ready)
                let progress = CooldownLogic.progress(end: cooldownEnd, duration: duration, now: now)

                // Circular progress indicator (inverted - shows depleting)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        AppTheme.Colors.lcdLight,
                        style: StrokeStyle(lineWidth: 3, lineCap: .butt, dash: [4, 2])
                    )
                    .rotationEffect(.degrees(-90))

                // Timer icon
                PixelIcon(type: .timer, size: 14, color: AppTheme.Colors.lcdLight)
                    .modifier(HourglassWiggle())
            }
            .task(id: cooldownEnd) {
                while CooldownLogic.isActive(end: cooldownEnd, now: Date()) {
                    if Task.isCancelled { break }
                    now = Date()
                    // Use try? but check cancellation immediately after loop condition or inside
                    // Using do-catch to handle cancellation properly
                    do {
                        try await Task.sleep(nanoseconds: 100_000_000) // 0.1s
                    } catch {
                        break // Exit loop on cancellation
                    }
                }
                if !Task.isCancelled {
                    now = Date() // Final update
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
struct CooldownOverlayRectView: View {
    let cooldownEnd: Date
    let duration: TimeInterval
    let cornerRadius: CGFloat

    @State private var now = Date()

    var body: some View {
        if CooldownLogic.isActive(end: cooldownEnd, now: now) {
            ZStack {
                // Darkening overlay
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(AppTheme.Colors.lcdDark.opacity(0.6))

                // Progress bar at bottom
                VStack {
                    Spacer()
                    let progress = CooldownLogic.progress(end: cooldownEnd, duration: duration, now: now)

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
                    .modifier(HourglassWiggle())
            }
            .task(id: cooldownEnd) {
                while CooldownLogic.isActive(end: cooldownEnd, now: Date()) {
                    if Task.isCancelled { break }
                    now = Date()
                    do {
                        try await Task.sleep(nanoseconds: 100_000_000) // 0.1s
                    } catch {
                        break // Exit loop on cancellation
                    }
                }
                if !Task.isCancelled {
                    now = Date()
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
