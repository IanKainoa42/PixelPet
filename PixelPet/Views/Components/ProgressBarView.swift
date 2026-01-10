import SwiftUI

/// Pixelated progress bar for stats display
struct ProgressBarView: View {
    let iconType: PixelIconType
    let value: Double
    let segments: Int
    
    init(iconType: PixelIconType, value: Double, segments: Int = 10) {
        self.iconType = iconType
        self.value = value
        self.segments = segments
    }
    
    var body: some View {
        HStack(spacing: 4) {
            PixelIcon(type: iconType, size: 12, color: AppTheme.Colors.lcdDark)
            
            HStack(spacing: 2) {
                ForEach(0..<segments, id: \.self) { index in
                    let threshold = Double(index + 1) / Double(segments) * 100
                    PixelSegment(filled: value >= threshold)
                }
            }
            .padding(2)
            .background(
                RoundedRectangle(cornerRadius: 2)
                    .fill(AppTheme.Colors.lcdBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 2)
                            .stroke(AppTheme.Colors.lcdDark, lineWidth: 1)
                    )
            )
        }
    }
}

struct PixelSegment: View {
    let filled: Bool
    
    var body: some View {
        Rectangle()
            .fill(filled ? AppTheme.Colors.lcdDark : AppTheme.Colors.lcdLight.opacity(0.3))
            .frame(width: 6, height: 10)
    }
}

#Preview {
    VStack(spacing: 20) {
        ProgressBarView(iconType: .hunger, value: 75)
        ProgressBarView(iconType: .sleep, value: 50)
        ProgressBarView(iconType: .train, value: 25)
        ProgressBarView(iconType: .clean, value: 100)
    }
    .padding()
    .background(AppTheme.Colors.lcdBackground)
}
