import Foundation

/// Persistent memory for the AI creature
struct CreatureMemory: Codable, Equatable {
    // Identity
    var ownerName: String?
    var creatureName: String?
    
    // Learned words (for child stage)
    var learnedWords: [String] = []
    
    // Preferences (for teen/adult stages)
    var favorites: [String: String] = [:] // "food": "pizza", "game": "riddles"
    
    // Important events
    var importantEvents: [MemoryEvent] = []
    
    // Conversation context (last few exchanges)
    var recentConversations: [ConversationTurn] = []
    
    // Personality traits developed through care
    var currentMood: String = "happy"
    var personality: PersonalityTraits = PersonalityTraits()
    
    // MARK: - Learning
    
    mutating func learnWord(_ word: String) {
        let cleaned = word.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        if !learnedWords.contains(cleaned) && cleaned.count > 1 {
            learnedWords.append(cleaned)
            // Keep only last 50 words
            if learnedWords.count > 50 {
                learnedWords.removeFirst()
            }
        }
    }
    
    mutating func setFavorite(_ thing: String, category: String) {
        favorites[category] = thing
    }
    
    mutating func recordEvent(_ description: String, importance: Int = 1) {
        let event = MemoryEvent(
            description: description,
            date: Date(),
            importance: importance
        )
        importantEvents.append(event)
        
        // Keep only most important 20 events
        if importantEvents.count > 20 {
            // PERF: Sorting the entire array is O(N log N). Since we only need the top 20,
            // we could use a min-heap or simply partition. However, for N=20, sort is fine,
            // but let's mark it as a potential optimization if history grows.
            importantEvents.sort { $0.importance > $1.importance }
            importantEvents = Array(importantEvents.prefix(20))
        }
    }
    
    mutating func recordConversation(user: String, creature: String) {
        let turn = ConversationTurn(
            userMessage: user,
            creatureResponse: creature,
            timestamp: Date()
        )
        recentConversations.append(turn)
        
        // Keep only last 10 conversations
        if recentConversations.count > 10 {
            recentConversations.removeFirst()
        }
    }
    
    // MARK: - Formatted for AI
    
    func formattedMemories() -> String {
        var parts: [String] = []
        
        if let name = ownerName {
            parts.append("Owner's name: \(name)")
        }
        
        if let creatureName = creatureName {
            parts.append("My name: \(creatureName)")
        }
        
        if !favorites.isEmpty {
            let favStrings = favorites.map { "\($0.key): \($0.value)" }
            parts.append("Favorites: \(favStrings.joined(separator: ", "))")
        }
        
        if !importantEvents.isEmpty {
            let eventStrings = importantEvents.prefix(5).map { $0.description }
            parts.append("Important memories: \(eventStrings.joined(separator: "; "))")
        }
        
        return parts.joined(separator: "\n")
    }
    
    func recentContext() -> String {
        guard !recentConversations.isEmpty else { return "" }
        
        let recent = recentConversations.suffix(3)
        let turns = recent.map { "User: \($0.userMessage)\nMe: \($0.creatureResponse)" }
        return "Recent conversation:\n" + turns.joined(separator: "\n")
    }
}

struct MemoryEvent: Codable, Equatable {
    let description: String
    let date: Date
    let importance: Int // 1-5, higher = more important
}

struct ConversationTurn: Codable, Equatable {
    let userMessage: String
    let creatureResponse: String
    let timestamp: Date
}

struct PersonalityTraits: Codable, Equatable {
    var playfulness: Double = 0.5      // 0 = serious, 1 = very playful
    var affection: Double = 0.5        // 0 = aloof, 1 = very loving
    var confidence: Double = 0.5       // 0 = shy, 1 = bold
    var curiosity: Double = 0.5        // 0 = content, 1 = very curious
    var sass: Double = 0.3             // 0 = obedient, 1 = sassy/rebellious
    
    mutating func adjustFromCare(_ careHistory: CareHistory) {
        // Well-cared-for creatures are more affectionate
        if careHistory.averageHappiness > 70 {
            affection = min(1.0, affection + 0.1)
        }
        
        // Lots of play makes them more playful
        if careHistory.totalPlaytime > 20 {
            playfulness = min(1.0, playfulness + 0.1)
        }
        
        // Neglect makes them more aloof
        if careHistory.timesNeglected > 10 {
            affection = max(0.0, affection - 0.1)
            sass = min(1.0, sass + 0.1)
        }
        
        // Discipline affects confidence and sass
        if careHistory.disciplineActions > 15 {
            sass = max(0.0, sass - 0.1)
        }
    }
}
