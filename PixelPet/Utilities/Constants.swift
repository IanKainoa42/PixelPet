import SwiftUI

/// Design constants matching the web app aesthetic
enum AppTheme {
    // MARK: - Colors
    
    enum Colors {
        static let backgroundPrimary = Color(red: 0.545, green: 0.529, blue: 0.659)
        static let backgroundSecondary = Color(red: 0.420, green: 0.404, blue: 0.533)
        static let deviceBackground = Color(red: 0.584, green: 0.565, blue: 0.702)
        static let deviceBorder = Color(red: 0.290, green: 0.275, blue: 0.400)
        
        // LCD Screen colors (Game Boy inspired)
        static let screenBackground = Color(red: 0.608, green: 0.737, blue: 0.059)
        static let screenInner = Color(red: 0.545, green: 0.675, blue: 0.059)
        static let screenText = Color(red: 0.059, green: 0.220, blue: 0.059)
        
        // Button colors
        static let buttonPrimary = Color(red: 0.820, green: 0.804, blue: 0.902)
        static let buttonShadow = Color(red: 0.420, green: 0.404, blue: 0.533)
        
        // Accent colors
        static let accentPink = Color(red: 1.0, green: 0.420, blue: 0.616)
        static let accentPurple = Color(red: 0.659, green: 0.333, blue: 0.969)
        static let accentBlue = Color(red: 0.231, green: 0.510, blue: 0.965)
        static let accentGreen = Color(red: 0.133, green: 0.773, blue: 0.369)
        static let accentYellow = Color(red: 0.918, green: 0.702, blue: 0.031)
        static let accentRed = Color(red: 0.937, green: 0.267, blue: 0.267)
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
        
        // Sleep health restoration rate (per tick while sleeping)
        static let sleepHealthGain: Double = 5
    }
    
    // MARK: - Cooldowns (in seconds)
    
    enum Cooldowns {
        static let feed: TimeInterval = 3
        static let play: TimeInterval = 5
        static let clean: TimeInterval = 2
        static let discipline: TimeInterval = 10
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
