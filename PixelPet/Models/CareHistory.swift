import Foundation

/// Tracks care quality for evolution decisions
struct CareHistory: Codable, Equatable {
    var happinessSum: Double = 0
    var hungerSum: Double = 0
    var checkCount: Int = 0
    var mistakes: Int = 0
    var disciplineActions: Int = 0
    
    // Action counts
    var totalFeedings: Int = 0
    var totalPlaytime: Int = 0
    var totalCleanings: Int = 0
    var totalTrainings: Int = 0
    var timesNeglected: Int = 0
    var timesLoved: Int = 0
    
    // MARK: - Recording
    
    mutating func recordStats(happiness: Double, hunger: Double) {
        happinessSum += happiness
        hungerSum += hunger
        checkCount += 1
        
        // Track mistakes (letting stats get too low)
        if happiness < 20 || hunger < 20 {
            mistakes += 1
        }
    }
    
    mutating func recordFeeding() {
        totalFeedings += 1
    }
    
    mutating func recordPlay() {
        totalPlaytime += 1
    }
    
    mutating func recordCleaning() {
        totalCleanings += 1
    }
    
    mutating func recordDiscipline() {
        disciplineActions += 1
    }
    
    mutating func recordTraining() {
        totalTrainings += 1
    }
    
    mutating func recordNeglect() {
        timesNeglected += 1
        mistakes += 1
    }
    
    mutating func recordLove() {
        timesLoved += 1
    }
    
    // MARK: - Computed Properties
    
    var averageHappiness: Double {
        guard checkCount > 0 else { return 50 }
        return happinessSum / Double(checkCount)
    }
    
    var averageHunger: Double {
        guard checkCount > 0 else { return 50 }
        return hungerSum / Double(checkCount)
    }
    
    var careQuality: CareQuality {
        if mistakes < 5 && averageHappiness > 70 {
            return .excellent
        } else if mistakes < 15 && averageHappiness > 50 {
            return .good
        } else if mistakes < 25 {
            return .fair
        } else {
            return .poor
        }
    }
}

enum CareQuality: String, Codable {
    case excellent
    case good
    case fair
    case poor
}
