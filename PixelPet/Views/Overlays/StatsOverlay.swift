import SwiftUI

/// Stats detail overlay
struct StatsOverlay: View {
    @EnvironmentObject var viewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        StatsOverlayContentView(
            state: viewModel.state,
            memory: viewModel.creatureAI.memoryManager.memory,
            onClose: {
                dismiss()
            }
        )
        .equatable()
    }
}

/// Extracted content view for Stats to enable Equatable and prevent re-renders
struct StatsOverlayContentView: View, Equatable {
    let state: GameState
    let memory: CreatureMemory
    let onClose: () -> Void

    static func == (lhs: StatsOverlayContentView, rhs: StatsOverlayContentView) -> Bool {
        return lhs.state == rhs.state && lhs.memory == rhs.memory
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.screenBackground
                    .opacity(0.95)
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Text("STATS")
                        .font(.system(size: 20, weight: .bold, design: .monospaced))
                        .foregroundColor(AppTheme.Colors.screenText)
                    
                    // Creature preview
                    Text(state.stage.sprite)
                        .font(.system(size: 60))
                    
                    // Stats grid
                    VStack(spacing: 8) {
                        StatRow(label: "Age", value: state.formattedAge)
                        StatRow(label: "Stage", value: state.stage.displayName)
                        Divider().background(AppTheme.Colors.screenText.opacity(0.3))
                        StatRow(label: "Hunger", value: "\(Int(state.hunger))%")
                        StatRow(label: "Happiness", value: "\(Int(state.happiness))%")
                        StatRow(label: "Health", value: "\(Int(state.health))")
                        StatRow(label: "Hygiene", value: "\(Int(state.hygiene))%")
                        Divider().background(AppTheme.Colors.screenText.opacity(0.3))
                        StatRow(label: "Discipline", value: "\(Int(state.discipline))%")
                        StatRow(label: "Weight", value: "\(Int(state.weight)) lb")
                        StatRow(label: "Lives", value: "\(state.lives)")
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.black.opacity(0.1))
                    )
                    
                    // Memory info (if creature can talk)
                    if state.stage != .egg {
                        VStack(spacing: 4) {
                            if let name = memory.creatureName {
                                Text("Name: \(name)")
                                    .font(.system(size: 10, design: .monospaced))
                            }
                            if let owner = memory.ownerName {
                                Text("Owner: \(owner)")
                                    .font(.system(size: 10, design: .monospaced))
                            }
                            if !memory.learnedWords.isEmpty {
                                Text("Words learned: \(memory.learnedWords.count)")
                                    .font(.system(size: 10, design: .monospaced))
                            }
                        }
                        .foregroundColor(AppTheme.Colors.screenText.opacity(0.7))
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close", action: onClose)
                        .foregroundColor(AppTheme.Colors.screenText)
                }
            }
        }
    }
}

struct StatRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 12, design: .monospaced))
            Spacer()
            Text(value)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
        }
        .foregroundColor(AppTheme.Colors.screenText)
    }
}

#Preview {
    StatsOverlay()
        .environmentObject(GameViewModel())
}
