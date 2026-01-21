import Foundation

/// Evolution stages from egg to adult with branching paths
enum EvolutionStage: String, Codable, CaseIterable {
    case egg
    case baby
    case child
    case teen
    case adult
    case adultHappy
    case adultStrong
    case adultNeglected
    
    /// Emoji sprite for this stage
    var sprite: String {
        switch self {
        case .egg: return "🥚"
        case .baby: return "🐣"
        case .child: return "🐥"
        case .teen: return "🐤"
        case .adult: return "🐔"
        case .adultHappy: return "🦜"
        case .adultStrong: return "🦅"
        case .adultNeglected: return "🦆"
        }
    }
    
    /// Display name
    var displayName: String {
        switch self {
        case .egg: return "Egg"
        case .baby: return "Baby"
        case .child: return "Child"
        case .teen: return "Teen"
        case .adult: return "Adult"
        case .adultHappy: return "Happy Adult"
        case .adultStrong: return "Strong Adult"
        case .adultNeglected: return "Neglected Adult"
        }
    }
    
    /// Duration in seconds before evolving (nil = no more evolution)
    var duration: TimeInterval? {
        switch self {
        case .egg: return 30          // 30 seconds
        case .baby: return 120        // 2 minutes
        case .child: return 300       // 5 minutes
        case .teen: return 600        // 10 minutes
        default: return nil           // Adults don't evolve
        }
    }
    
    /// Whether this stage can eat
    var canEat: Bool {
        self != .egg
    }
    
    /// Whether this stage can play
    var canPlay: Bool {
        self != .egg
    }
    
    /// Whether this stage can be disciplined
    var canBeDisciplined: Bool {
        switch self {
        case .egg, .baby: return false
        default: return true
        }
    }
    
    /// Whether this stage can have conversations
    var canTalk: Bool {
        self != .egg
    }
    
    /// AI vocabulary level for this stage
    var vocabularyLevel: VocabularyLevel {
        switch self {
        case .egg: return .none
        case .baby: return .baby
        case .child: return .child
        case .teen: return .teen
        default: return .adult
        }
    }
    
    /// Whether this is an adult stage (final form)
    var isAdult: Bool {
        switch self {
        case .adult, .adultHappy, .adultStrong, .adultNeglected:
            return true
        default:
            return false
        }
    }
    
    /// Get the next stage based on care history
    func nextStage(careHistory: CareHistory) -> EvolutionStage {
        switch self {
        case .egg: return .baby
        case .baby: return .child
        case .child: return .teen
        case .teen: return determineAdultForm(careHistory: careHistory)
        default: return self // Adults stay as they are
        }
    }
    
    private func determineAdultForm(careHistory: CareHistory) -> EvolutionStage {
        let avgHappiness = careHistory.checkCount > 0 
            ? careHistory.happinessSum / Double(careHistory.checkCount) 
            : 50
        let avgHunger = careHistory.checkCount > 0 
            ? careHistory.hungerSum / Double(careHistory.checkCount) 
            : 50
        
        if avgHappiness > 70 && careHistory.mistakes < 5 {
            return .adultHappy
        } else if avgHunger > 70 && careHistory.disciplineActions > 10 {
            return .adultStrong
        } else if careHistory.mistakes > 15 {
            return .adultNeglected
        }
        return .adult
    }
}

/// Vocabulary levels for AI filtering
enum VocabularyLevel: Int, Codable {
    case none = 0
    case baby = 1
    case child = 2
    case teen = 3
    case adult = 4
}

/// Mood states for the creature
enum Mood: String, Codable {
    case happy
    case neutral
    case hungry
    case sleeping
    case sick
    case sad
    case angry
    case excited
    
    var emoji: String {
        switch self {
        case .happy: return "😊"
        case .neutral: return "😐"
        case .hungry: return "😫"
        case .sleeping: return "😴"
        case .sick: return "🤢"
        case .sad: return "😢"
        case .angry: return "😤"
        case .excited: return "🤩"
        }
    }
    
    /// Determine mood based on current stats
    static func from(state: GameState, randomRoll: Double? = nil) -> Mood {
        if state.isSleeping { return .sleeping }
        if state.isSick { return .sick }
        if state.hunger < 20 { return .hungry }
        if state.happiness < 20 { return .sad }
        if state.happiness > 90 { return .excited }
        if state.happiness > 70 && state.hunger > 60 { return .happy }

        let roll = randomRoll ?? state.moodEntropy ?? Double.random(in: 0...1)
        if state.discipline < 20 && roll > 0.7 { return .angry }
        return .neutral
    }
}
