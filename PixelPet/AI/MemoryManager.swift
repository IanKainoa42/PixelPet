import Foundation

/// Manages the creature's persistent memory
@MainActor
class MemoryManager: ObservableObject {
    @Published var memory: CreatureMemory
    
    private let persistence = PersistenceManager()
    
    init() {
        self.memory = CreatureMemory()
        Task {
            await loadMemory()
        }
    }
    
    // MARK: - Loading/Saving
    
    private func loadMemory() async {
        if let saved = await persistence.loadCreatureMemory() {
            memory = saved
        }
    }
    
    func save() async {
        await persistence.saveCreatureMemory(memory)
    }
    
    func reset() async {
        memory = CreatureMemory()
        await persistence.deleteCreatureMemory()
    }
    
    // MARK: - Learning
    
    func learnWord(_ word: String, saveImmediately: Bool = true) {
        memory.learnWord(word)
        if saveImmediately {
            Task { await save() }
        }
    }
    
    func setOwnerName(_ name: String, saveImmediately: Bool = true) {
        memory.ownerName = name
        memory.recordEvent("Learned owner's name: \(name)", importance: 5)
        if saveImmediately {
            Task { await save() }
        }
    }
    
    func setCreatureName(_ name: String, saveImmediately: Bool = true) {
        memory.creatureName = name
        memory.recordEvent("Was given the name: \(name)", importance: 5)
        if saveImmediately {
            Task { await save() }
        }
    }
    
    func setFavorite(_ thing: String, category: String, saveImmediately: Bool = true) {
        memory.setFavorite(thing, category: category)
        memory.recordEvent("Discovered favorite \(category): \(thing)", importance: 3)
        if saveImmediately {
            Task { await save() }
        }
    }
    
    private func _setFavorite(_ thing: String, category: String) {
        memory.setFavorite(thing, category: category)
        _recordEvent("Discovered favorite \(category): \(thing)", importance: 3)
    }

    // MARK: - Conversation
    
    func recordConversation(user: String, creature: String) {
        memory.recordConversation(user: user, creature: creature)
        
        // Try to learn from the conversation (updates memory internally without saving)
        extractLearnings(from: user)
        
        // Final save for the conversation and any learnings
        Task { await save() }
    }
    
    private func extractLearnings(from userMessage: String) {
        let lower = userMessage.lowercased()
        
        // Check for name teaching
        if lower.contains("my name is") || lower.contains("i'm called") || lower.contains("call me") {
            if let name = extractName(from: userMessage, lower: lower, patterns: ["my name is", "i'm called", "call me", "i am"]) {
                setOwnerName(name, saveImmediately: false)
            }
        }
        
        // Check for creature name
        if lower.contains("your name is") || lower.contains("i'll call you") || lower.contains("you're called") {
            if let name = extractName(from: userMessage, lower: lower, patterns: ["your name is", "i'll call you", "you're called", "you are"]) {
                setCreatureName(name, saveImmediately: false)
            }
        }
        
        // Check for favorites
        if lower.contains("favorite") || lower.contains("like") || lower.contains("love") {
            // This could be expanded to extract what they like
        }
    }
    
    private func extractName(from text: String, lower: String, patterns: [String]) -> String? {
        for pattern in patterns {
            if let range = lower.range(of: pattern) {
                let afterPattern = String(text[range.upperBound...])
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                
                // Get first word as the name
                let words = afterPattern.components(separatedBy: .whitespacesAndNewlines)
                if let firstName = words.first, !firstName.isEmpty {
                    // Clean punctuation
                    let name = firstName.trimmingCharacters(in: .punctuationCharacters)
                    if name.count >= 2 && name.count <= 20 {
                        return name.capitalized
                    }
                }
            }
        }
        
        return nil
    }
    
    // MARK: - Events
    
    func recordEvent(_ description: String, importance: Int = 1, saveImmediately: Bool = true) {
        memory.recordEvent(description, importance: importance)
        if saveImmediately {
            Task { await save() }
        }
    }
    
    func recordEvolution(from oldStage: EvolutionStage, to newStage: EvolutionStage, saveImmediately: Bool = true) {
        memory.recordEvent(
            "Evolved from \(oldStage.displayName) to \(newStage.displayName)!",
            importance: 5,
            saveImmediately: false
        )
        if saveImmediately {
            Task { await save() }
        }
    }
    
    // MARK: - Personality
    
    func updatePersonality(from careHistory: CareHistory, saveImmediately: Bool = true) {
        memory.personality.adjustFromCare(careHistory)
        if saveImmediately {
            Task { await save() }
        }
    }
    
    private func _updatePersonality(from careHistory: CareHistory) {
        memory.personality.adjustFromCare(careHistory)
    }

    func setMood(_ mood: String) {
        memory.currentMood = mood
    }
}
