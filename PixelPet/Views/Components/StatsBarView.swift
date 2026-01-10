import SwiftUI

/// Top stats bar showing lives, happiness, and HP
struct StatsBarView: View {
    @EnvironmentObject var viewModel: GameViewModel
    
    var body: some View {
        HStack {
            // Lives
            StatItem(
                icon: "❤️",
                value: "\(viewModel.state.lives)"
            )
            
            Spacer()
            
            // Happiness
            StatItem(
                label: "HIT%",
                value: "\(Int(viewModel.state.happiness))"
            )
            
            Spacer()
            
            // Health
            StatItem(
                label: "HP",
                value: "\(Int(viewModel.state.health))"
            )
        }
        .padding(.horizontal, 4)
    }
}

struct StatItem: View {
    var icon: String?
    var label: String?
    let value: String
    
    var body: some View {
        HStack(spacing: 6) {
            if let icon = icon {
                Text(icon)
                    .font(.system(size: 14))
            }
            
            if let label = label {
                Text(label)
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .foregroundColor(AppTheme.Colors.deviceBorder)
            }
            
            Text(value)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(AppTheme.Colors.deviceBorder)
                .frame(minWidth: 28)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.black.opacity(0.15))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(AppTheme.Colors.deviceBorder, lineWidth: 2)
                )
        )
    }
}

#Preview {
    ZStack {
        AppTheme.Colors.deviceBackground
        StatsBarView()
            .environmentObject(GameViewModel())
            .padding()
    }
}
