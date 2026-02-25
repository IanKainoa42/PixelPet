import SwiftUI

/// State for StatusIndicatorsView to enable Equatable conformance
struct StatusIndicatorsViewState: Equatable {
    let needsHungryIndicator: Bool
    let needsSleepyIndicator: Bool
    let needsDirtyIndicator: Bool
    let needsSickIndicator: Bool
}

/// Row of status indicators that pulses when active
struct StatusIndicatorsView: View, Equatable {
    let state: StatusIndicatorsViewState

    var body: some View {
        HStack(spacing: 6) {
            StatusIndicator(iconType: .hunger, active: state.needsHungryIndicator)
            StatusIndicator(iconType: .sleep, active: state.needsSleepyIndicator)
            StatusIndicator(iconType: .dirty, active: state.needsDirtyIndicator)
            StatusIndicator(iconType: .sick, active: state.needsSickIndicator)
        }
    }
}

struct StatusIndicator: View {
    let iconType: PixelIconType
    let active: Bool
    @State private var isPulsing = false

    var body: some View {
        PixelIcon(type: iconType, size: 14, color: AppTheme.Colors.lcdDark)
            .opacity(active ? 1 : 0.15)
            .scaleEffect(active && isPulsing ? 1.15 : 1.0)
            .animation(.spring(response: 0.3), value: active)
            .onAppear {
                if active {
                    withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                        isPulsing = true
                    }
                }
            }
            .onChange(of: active) { _, isActive in
                if isActive {
                    withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                        isPulsing = true
                    }
                } else {
                    isPulsing = false
                }
            }
    }
}

#Preview {
    ZStack {
        AppTheme.Colors.lcdBackground
        StatusIndicatorsView(
            state: StatusIndicatorsViewState(
                needsHungryIndicator: true,
                needsSleepyIndicator: false,
                needsDirtyIndicator: true,
                needsSickIndicator: false
            )
        )
        .padding()
    }
}
