import SwiftUI

/// Progress bar for hunger and hygiene
struct ProgressBarView: View {
    let icon: String
    let value: Double
    let colors: [Color]
    
    var body: some View {
        HStack(spacing: 8) {
            Text(icon)
                .font(.system(size: 14))
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.black.opacity(0.2))
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(AppTheme.Colors.deviceBorder, lineWidth: 2)
                        )
                    
                    // Fill
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: colors,
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(0, geometry.size.width * value / 100 - 4))
                        .padding(2)
                        .animation(.easeInOut(duration: 0.5), value: value)
                }
            }
            .frame(width: 100, height: 12)
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        ProgressBarView(icon: "🍖", value: 75, colors: [.red, .yellow, .green])
        ProgressBarView(icon: "🧼", value: 50, colors: [.purple, .blue])
        ProgressBarView(icon: "❤️", value: 25, colors: [.red])
    }
    .padding()
    .background(AppTheme.Colors.deviceBackground)
}
