import SwiftUI

/// Pixelated progress bar for stats display
struct ProgressBarView: View, Equatable {
    let iconType: PixelIconType
    let value: Double
    let segments: Int
    
    init(iconType: PixelIconType, value: Double, segments: Int = 10) {
        self.iconType = iconType
        self.value = value
        self.segments = segments
    }

    static func == (lhs: ProgressBarView, rhs: ProgressBarView) -> Bool {
        guard lhs.iconType == rhs.iconType, lhs.segments == rhs.segments else { return false }
        return lhs.filledSegmentCount == rhs.filledSegmentCount
    }

    private var filledSegmentCount: Int {
        var count = 0
        for index in 0..<segments {
            let threshold = Double(index + 1) / Double(segments) * 100
            if value >= threshold {
                count += 1
            } else {
                break
            }
        }
        return count
    }
    
    static func == (lhs: ProgressBarView, rhs: ProgressBarView) -> Bool {
        guard lhs.iconType == rhs.iconType && lhs.segments == rhs.segments else {
            return false
        }

        let lhsFilled = (0..<lhs.segments).filter { index in
            let threshold = Double(index + 1) / Double(lhs.segments) * 100
            return lhs.value >= threshold
        }.count

        let rhsFilled = (0..<rhs.segments).filter { index in
            let threshold = Double(index + 1) / Double(rhs.segments) * 100
            return rhs.value >= threshold
        }.count

        return lhsFilled == rhsFilled
    }

    var body: some View {
        HStack(spacing: 4) {
            PixelIcon(type: iconType, size: 12, color: AppTheme.Colors.lcdDark)
            
            Canvas { context, size in
                let segmentWidth = 6.0
                let segmentHeight = 10.0
                let spacing = 2.0

                for index in 0..<segments {
                    let threshold = Double(index + 1) / Double(segments) * 100
                    let isFilled = value >= threshold
                    let color = isFilled ? AppTheme.Colors.lcdDark : AppTheme.Colors.lcdLight.opacity(0.3)

                    let xOffset = Double(index) * (segmentWidth + spacing)
                    let rect = CGRect(x: xOffset, y: 0, width: segmentWidth, height: segmentHeight)

                    context.fill(Path(rect), with: .color(color))
                }
            }
            .frame(width: CGFloat(segments * 8 - 2), height: 10)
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
