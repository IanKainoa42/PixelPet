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
    
    func learnWord(_ word: String) {
        _learnWord(word)
        Task { await save() }
    }
    
    private func _learnWord(_ word: String) {
        memory.learnWord(word)
    }

    func setOwnerName(_ name: String) {
        _setOwnerName(name)
        Task { await save() }
    }
    
    private func _setOwnerName(_ name: String) {
        memory.ownerName = name
        _recordEvent("Learned owner's name: \(name)", importance: 5)
    }

    func setCreatureName(_ name: String) {
        _setCreatureName(name)
        Task { await save() }
    }
    
    private func _setCreatureName(_ name: String) {
        memory.creatureName = name
        _recordEvent("Was given the name: \(name)", importance: 5)
    }

    func setFavorite(_ thing: String, category: String) {
        _setFavorite(thing, category: category)
        Task { await save() }
    }
    
    private func _setFavorite(_ thing: String, category: String) {
        memory.setFavorite(thing, category: category)
        _recordEvent("Discovered favorite \(category): \(thing)", importance: 3)
    }

    // MARK: - Conversation
    
    func recordConversation(user: String, creature: String) {
        memory.recordConversation(user: user, creature: creature)
        
        // Try to learn from the conversation
        extractLearnings(from: user)
        
        Task { await save() }
    }
    
    private func extractLearnings(from userMessage: String) {
        let lower = userMessage.lowercased()
        
        // Check for name teaching
        if lower.contains("my name is") || lower.contains("i'm called") || lower.contains("call me") {
            if let name = extractName(from: userMessage, lower: lower, patterns: ["my name is", "i'm called", "call me", "i am"]) {
                _setOwnerName(name)
            }
        }
        
        // Check for creature name
        if lower.contains("your name is") || lower.contains("i'll call you") || lower.contains("you're called") {
            if let name = extractName(from: userMessage, lower: lower, patterns: ["your name is", "i'll call you", "you're called", "you are"]) {
                _setCreatureName(name)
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
    
    func recordEvent(_ description: String, importance: Int = 1) {
        _recordEvent(description, importance: importance)
        Task { await save() }
    }
    
    private func _recordEvent(_ description: String, importance: Int = 1) {
        memory.recordEvent(description, importance: importance)
    }

    func recordEvolution(from oldStage: EvolutionStage, to newStage: EvolutionStage) {
        _recordEvent(
            "Evolved from \(oldStage.displayName) to \(newStage.displayName)!",
            importance: 5
        )
        Task { await save() }
    }
    
    // MARK: - Personality
    
    func updatePersonality(from careHistory: CareHistory) {
        _updatePersonality(from: careHistory)
        Task { await save() }
    }
    
    private func _updatePersonality(from careHistory: CareHistory) {
        memory.personality.adjustFromCare(careHistory)
    }

    func setMood(_ mood: String) {
        memory.currentMood = mood
    }
}
