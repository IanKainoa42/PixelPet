import SwiftUI

/// View state for StatsBarView to enable Equatable conformance and performance optimization
struct StatsBarViewState: Equatable {
    let lives: Int
    let energy: Int
    let training: Int
    let health: Int
}

/// Top stats bar showing lives, energy, and HP with pixelated monochrome style
struct StatsBarView: View, Equatable {
    let state: StatsBarViewState

    static func == (lhs: StatsBarView, rhs: StatsBarView) -> Bool {
        return lhs.state == rhs.state
    }
    
    var body: some View {
        HStack(spacing: 8) {
            // Lives
            StatItem(
                iconType: .health,
                value: "\(state.lives)"
            )
            
            Spacer()
            
            // Energy (Sleep meter)
            StatItem(
                label: "ZZ",
                value: "\(state.energy)"
            )
            
            Spacer()
            
            // Training
            StatItem(
                label: "TR",
                value: "\(state.training)"
            )
            
            Spacer()
            
            // Health
            StatItem(
                label: "HP",
                value: "\(state.health)"
            )
        }
        .padding(.horizontal, 4)
    }
}

struct StatItem: View {
    var iconType: PixelIconType?
    var label: String?
    let value: String
    
    var body: some View {
        HStack(spacing: 4) {
            if let iconType = iconType {
                PixelIcon(type: iconType, size: 12, color: AppTheme.Colors.lcdDark)
            }
            
            if let label = label {
                Text(label)
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .foregroundColor(AppTheme.Colors.lcdDark)
            }
            
            Text(value)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(AppTheme.Colors.lcdDark)
                .frame(minWidth: 20)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 4)
                .fill(AppTheme.Colors.lcdLight)
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(AppTheme.Colors.lcdDark, lineWidth: 1)
                )
        )
    }
}

#Preview {
    ZStack {
        AppTheme.Colors.lcdBackground
        StatsBarView(
            state: StatsBarViewState(
                lives: 3,
                energy: 90,
                training: 45,
                health: 100
            )
        )
        .padding()
    }
}
