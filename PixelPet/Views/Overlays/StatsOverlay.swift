import SwiftUI

/// Stats detail overlay
struct StatsOverlay: View {
    @EnvironmentObject var viewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss
    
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
                    Text(viewModel.state.stage.sprite)
                        .font(.system(size: 60))
                    
                    // Stats grid
                    VStack(spacing: 8) {
                        StatRow(label: "Age", value: viewModel.state.formattedAge)
                        StatRow(label: "Stage", value: viewModel.state.stage.displayName)
                        Divider().background(AppTheme.Colors.screenText.opacity(0.3))
                        StatRow(label: "Hunger", value: "\(Int(viewModel.state.hunger))%")
                        StatRow(label: "Happiness", value: "\(Int(viewModel.state.happiness))%")
                        StatRow(label: "Health", value: "\(Int(viewModel.state.health))")
                        StatRow(label: "Hygiene", value: "\(Int(viewModel.state.hygiene))%")
                        Divider().background(AppTheme.Colors.screenText.opacity(0.3))
                        StatRow(label: "Discipline", value: "\(Int(viewModel.state.discipline))%")
                        StatRow(label: "Weight", value: "\(Int(viewModel.state.weight)) lb")
                        StatRow(label: "Lives", value: "\(viewModel.state.lives)")
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.black.opacity(0.1))
                    )
                    
                    // Memory info (if creature can talk)
                    if viewModel.state.stage != .egg {
                        VStack(spacing: 4) {
                            if let name = viewModel.creatureAI.memoryManager.memory.creatureName {
                                Text("Name: \(name)")
                                    .font(.system(size: 10, design: .monospaced))
                            }
                            if let owner = viewModel.creatureAI.memoryManager.memory.ownerName {
                                Text("Owner: \(owner)")
                                    .font(.system(size: 10, design: .monospaced))
                            }
                            if !viewModel.creatureAI.memoryManager.memory.learnedWords.isEmpty {
                                Text("Words learned: \(viewModel.creatureAI.memoryManager.memory.learnedWords.count)")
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
                    Button("Close") {
                        dismiss()
                    }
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
