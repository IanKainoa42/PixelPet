import SwiftUI

/// Stats detail overlay
struct StatsOverlay: View {
    @EnvironmentObject var viewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        StatsOverlayContentView(
            stage: viewModel.state.stage,
            formattedAge: viewModel.state.formattedAge,
            hunger: Int(viewModel.state.hunger),
            happiness: Int(viewModel.state.happiness),
            health: Int(viewModel.state.health),
            hygiene: Int(viewModel.state.hygiene),
            discipline: Int(viewModel.state.discipline),
            weight: Int(viewModel.state.weight),
            lives: viewModel.state.lives,
            creatureName: viewModel.creatureAI.memoryManager.memory.creatureName,
            ownerName: viewModel.creatureAI.memoryManager.memory.ownerName,
            learnedWordsCount: viewModel.creatureAI.memoryManager.memory.learnedWords.count,
            onClose: {
                dismiss()
            }
        )
        .equatable()
    }
}

/// Extracted content view for Stats to enable Equatable and prevent re-renders
struct StatsOverlayContentView: View, Equatable {
    let stage: EvolutionStage
    let formattedAge: String
    let hunger: Int
    let happiness: Int
    let health: Int
    let hygiene: Int
    let discipline: Int
    let weight: Int
    let lives: Int
    let creatureName: String?
    let ownerName: String?
    let learnedWordsCount: Int
    let onClose: () -> Void

    static func == (lhs: StatsOverlayContentView, rhs: StatsOverlayContentView) -> Bool {
        return lhs.stage == rhs.stage &&
               lhs.formattedAge == rhs.formattedAge &&
               lhs.hunger == rhs.hunger &&
               lhs.happiness == rhs.happiness &&
               lhs.health == rhs.health &&
               lhs.hygiene == rhs.hygiene &&
               lhs.discipline == rhs.discipline &&
               lhs.weight == rhs.weight &&
               lhs.lives == rhs.lives &&
               lhs.creatureName == rhs.creatureName &&
               lhs.ownerName == rhs.ownerName &&
               lhs.learnedWordsCount == rhs.learnedWordsCount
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
                    Text(stage.sprite)
                        .font(.system(size: 60))
                    
                    // Stats grid
                    VStack(spacing: 8) {
                        StatRow(label: "Age", value: formattedAge)
                        StatRow(label: "Stage", value: stage.displayName)
                        Divider().background(AppTheme.Colors.screenText.opacity(0.3))
                        StatRow(label: "Hunger", value: "\(hunger)%")
                        StatRow(label: "Happiness", value: "\(happiness)%")
                        StatRow(label: "Health", value: "\(health)")
                        StatRow(label: "Hygiene", value: "\(hygiene)%")
                        Divider().background(AppTheme.Colors.screenText.opacity(0.3))
                        StatRow(label: "Discipline", value: "\(discipline)%")
                        StatRow(label: "Weight", value: "\(weight) lb")
                        StatRow(label: "Lives", value: "\(lives)")
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.black.opacity(0.1))
                    )
                    
                    // Memory info (if creature can talk)
                    if stage != .egg {
                        VStack(spacing: 4) {
                            if let name = creatureName {
                                Text("Name: \(name)")
                                    .font(.system(size: 10, design: .monospaced))
                            }
                            if let owner = ownerName {
                                Text("Owner: \(owner)")
                                    .font(.system(size: 10, design: .monospaced))
                            }
                            if learnedWordsCount > 0 {
                                Text("Words learned: \(learnedWordsCount)")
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
