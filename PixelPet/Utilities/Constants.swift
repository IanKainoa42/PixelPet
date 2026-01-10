import SwiftUI

/// Design constants matching the web app aesthetic
enum AppTheme {
    // MARK: - Colors
    
    enum Colors {
        // Monochrome LCD palette
        static let lcdDark = Color(red: 0.05, green: 0.07, blue: 0.05)
        static let lcdMid = Color(red: 0.25, green: 0.27, blue: 0.25)
        static let lcdLight = Color(red: 0.55, green: 0.58, blue: 0.53)
        static let lcdBackground = Color(red: 0.72, green: 0.76, blue: 0.68)
        static let lcdAccent = Color(red: 0.15, green: 0.17, blue: 0.15)
        
        // Legacy mappings for compatibility
        static let backgroundPrimary = lcdMid
        static let backgroundSecondary = lcdDark
        static let deviceBackground = lcdLight
        static let deviceBorder = lcdDark
        
        // LCD Screen colors (monochrome)
        static let screenBackground = lcdBackground
        static let screenInner = lcdLight
        static let screenText = lcdDark
        
        // Button colors (monochrome)
        static let buttonPrimary = lcdLight
        static let buttonShadow = lcdMid
        
        // Accent colors (all monochrome now)
        static let accentPink = lcdMid
        static let accentPurple = lcdMid
        static let accentBlue = lcdMid
        static let accentGreen = lcdMid
        static let accentYellow = lcdMid
        static let accentRed = lcdDark
    }
    
    // MARK: - Sizing
    
    enum Sizing {
        static let deviceMaxWidth: CGFloat = 420
        static let screenPadding: CGFloat = 16
        static let cornerRadius: CGFloat = 24
        static let buttonSize: CGFloat = 56
        static let specialButtonSize: CGFloat = 80
    }
    
    // MARK: - Animation Timing
    
    enum Animation {
        static let bounce: SwiftUI.Animation = .interpolatingSpring(stiffness: 300, damping: 10)
        static let smooth: SwiftUI.Animation = .easeInOut(duration: 0.3)
        static let quick: SwiftUI.Animation = .easeOut(duration: 0.15)
    }
    
    // MARK: - Game Timing (in seconds)
    
    enum GameTiming {
        static let tickInterval: TimeInterval = 5        // Main game tick
        static let decayHunger: Double = 5               // Hunger loss per tick
        static let decayHappiness: Double = 3            // Happiness loss per tick
        static let decayHygiene: Double = 2              // Hygiene loss per tick
        static let decayEnergy: Double = 1               // Energy loss per tick
        static let decayTraining: Double = 0.5           // Training decay per tick
        static let healthDrain: Double = 2               // Health loss when hungry/dirty
        static let autoSaveInterval: TimeInterval = 30   // Auto-save frequency
    }
    
    // MARK: - Action Effects
    
    enum ActionEffects {
        // Feeding
        static let feedHungerGain: Double = 25
        static let feedWeightGain: Double = 1
        static let feedHappinessGain: Double = 5
        
        // Playing
        static let playHappinessGain: Double = 20
        static let playHungerLoss: Double = 10
        static let playWeightLoss: Double = 0.5
        
        // Cleaning
        static let cleanHygieneGain: Double = 30
        static let cleanHappinessGain: Double = 5
        
        // Discipline
        static let disciplineGain: Double = 10
        static let disciplineHappinessLoss: Double = 5
        
        // Training
        static let trainingGain: Double = 15
        static let trainingEnergyLoss: Double = 20
        static let trainingHappinessGain: Double = 5
        
        // Sleep health restoration rate (per tick while sleeping)
        static let sleepHealthGain: Double = 5
        static let sleepEnergyGain: Double = 10
    }
    
    // MARK: - Cooldowns (in seconds)
    
    enum Cooldowns {
        static let feed: TimeInterval = 3
        static let play: TimeInterval = 5
        static let clean: TimeInterval = 2
        static let discipline: TimeInterval = 10
        static let training: TimeInterval = 8
        static let medicine: TimeInterval = 30
    }
}

// MARK: - LLM Configuration

enum LLMConfig {
    // Local vLLM server
    static let baseURL = "http://localhost:8000/v1"
    static let model = "gemma"
    static let maxTokens = 100
    static let temperature = 0.8
}
