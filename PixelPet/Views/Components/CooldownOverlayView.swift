import SwiftUI

/// A pixelated cooldown overlay that shows remaining time with an animated circular progress
struct CooldownOverlayView: View {
    let cooldownEnd: Date
    let duration: TimeInterval
    
    @State private var progress: Double = 0
    @State private var timer: Timer?
    
    private var isActive: Bool {
        Date() < cooldownEnd
    }
    
    var body: some View {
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
                    .animation(.linear(duration: 0.1), value: progress)
                
                // Hourglass icon
                Text("⏳")
                    .font(.system(size: 14))
                    .modifier(HourglassWiggle())
            }
        }
        .onAppear {
            startTimer()
        }
        .onDisappear {
            timer?.invalidate()
        }
        .onChange(of: cooldownEnd) { _, _ in
            startTimer()
        }
    }
    
    private func startTimer() {
        timer?.invalidate()
        updateProgress()
        
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            updateProgress()
        }
    }
    
    private func updateProgress() {
        let now = Date()
        let remaining = cooldownEnd.timeIntervalSince(now)
        
        if remaining <= 0 {
            progress = 0
            timer?.invalidate()
        } else {
            // Progress from 1 (full cooldown) to 0 (ready)
            progress = min(1, remaining / duration)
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
    
    @State private var progress: Double = 0
    @State private var timer: Timer?
    
    private var isActive: Bool {
        Date() < cooldownEnd
    }
    
    var body: some View {
        ZStack {
            if isActive {
                // Darkening overlay
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(AppTheme.Colors.lcdDark.opacity(0.6))
                
                // Progress bar at bottom
                VStack {
                    Spacer()
                    GeometryReader { geometry in
                        HStack(spacing: 2) {
                            ForEach(0..<5, id: \.self) { index in
                                let segmentThreshold = Double(index + 1) / 5.0
                                Rectangle()
                                    .fill(progress >= segmentThreshold ? AppTheme.Colors.lcdLight : AppTheme.Colors.lcdLight.opacity(0.3))
                                    .frame(height: 4)
                            }
                        }
                        .padding(.horizontal, 4)
                    }
                    .frame(height: 8)
                }
                
                // Hourglass icon
                Text("⏳")
                    .font(.system(size: 12))
                    .modifier(HourglassWiggle())
            }
        }
        .onAppear {
            startTimer()
        }
        .onDisappear {
            timer?.invalidate()
        }
        .onChange(of: cooldownEnd) { _, _ in
            startTimer()
        }
    }
    
    private func startTimer() {
        timer?.invalidate()
        updateProgress()
        
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            updateProgress()
        }
    }
    
    private func updateProgress() {
        let now = Date()
        let remaining = cooldownEnd.timeIntervalSince(now)
        
        if remaining <= 0 {
            progress = 0
            timer?.invalidate()
        } else {
            progress = min(1, remaining / duration)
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
