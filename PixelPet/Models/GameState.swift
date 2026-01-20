import Foundation

/// Core game state - all the stats and status of the pet
struct GameState: Codable, Equatable {
    // Core stats
    var lives: Int = 3
    var health: Double = 100
    var happiness: Double = 100
    var hunger: Double = 100
    var hygiene: Double = 100
    var energy: Double = 100      // Sleep/rest level
    var training: Double = 0      // Training/fitness progress
    var discipline: Double = 0
    var weight: Double = 5
    
    // Evolution
    var stage: EvolutionStage = .egg
    var stageStartDate: Date = Date()
    var age: TimeInterval = 0 // in seconds
    
    // Status flags
    var isSleeping: Bool = false
    var isSick: Bool = false
    var isDead: Bool = false
    var poopCount: Int = 0
    
    // Care history for evolution decisions
    var careHistory: CareHistory = CareHistory()
    
    // Timestamps
    var createdAt: Date = Date()
    var lastUpdate: Date = Date()
    var sleepStartTime: Date?
    
    // Random entropy for deterministic mood calculation between ticks
    var moodEntropy: Double?

    // MARK: - Computed Properties
    
    var isAlive: Bool {
        !isDead && health > 0
    }
    
    var needsAttention: Bool {
        hunger < 30 || happiness < 30 || hygiene < 30 || energy < 30 || isSick
    }
    
    var formattedAge: String {
        if age < 60 {
            return "\(Int(age)) sec"
        } else if age < 3600 {
            return "\(Int(age / 60)) min"
        } else {
            let hours = Int(age / 3600)
            let mins = Int((age.truncatingRemainder(dividingBy: 3600)) / 60)
            return "\(hours)h \(mins)m"
        }
    }
}

// MARK: - Default State

extension GameState {
    static var new: GameState {
        GameState()
    }
}
