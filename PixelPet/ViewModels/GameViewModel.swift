import SwiftUI
import Combine

/// Main view model managing game state, actions, and AI
@MainActor
class GameViewModel: ObservableObject {
    // MARK: - Published State
    
    @Published var state: GameState
    @Published var showingMenu = false
    @Published var showingStats = false
    @Published var showingEvolution = false
    @Published var showingDeath = false
    @Published var showingGameOver = false
    @Published var showingChat = false
    
    @Published var evolutionOldStage: EvolutionStage = .egg
    @Published var evolutionNewStage: EvolutionStage = .baby
    
    @Published var actionFeedback: (emoji: String, text: String)?
    
    // MARK: - AI
    
    let creatureAI = CreatureAI()
    
    // MARK: - Cooldowns
    
    @Published var feedCooldown: Date = .distantPast
    @Published var playCooldown: Date = .distantPast
    @Published var cleanCooldown: Date = .distantPast
    @Published var disciplineCooldown: Date = .distantPast
    
    // MARK: - Private
    
    private let persistence = PersistenceManager()
    private var gameTimer: Timer?
    private var autoSaveTimer: Timer?
    private var feedbackDismissTask: Task<Void, Never>?
    
    // MARK: - Initialization
    
    init() {
        self.state = .new
        
        Task {
            await loadGame()
            startGameLoops()
        }
    }
    
    deinit {
        gameTimer?.invalidate()
        autoSaveTimer?.invalidate()
    }
    
    // MARK: - Save/Load
    
    private func loadGame() async {
        if let saved = await persistence.loadGameState() {
            state = saved
            processOfflineTime()
        }
    }
    
    func save() {
        Task {
            state.lastUpdate = Date()
            await persistence.saveGameState(state)
        }
    }
    
    private func processOfflineTime() {
        let elapsed = Date().timeIntervalSince(state.lastUpdate)
        guard elapsed > 10 else { return }
        
        // Apply reduced decay for offline time
        let ticks = Int(elapsed / AppTheme.GameTiming.tickInterval)
        for _ in 0..<min(ticks, 100) { // Cap to prevent huge catch-up
            applyDecay(multiplier: 0.3)
        }
        
        state.age += elapsed
        checkEvolution()
    }
    
    // MARK: - Game Loops
    
    private func startGameLoops() {
        // Main game tick
        gameTimer = Timer.scheduledTimer(withTimeInterval: AppTheme.GameTiming.tickInterval, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
        
        // Auto-save
        autoSaveTimer = Timer.scheduledTimer(withTimeInterval: AppTheme.GameTiming.autoSaveInterval, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.save()
            }
        }
    }
    
    private func tick() {
        guard !state.isDead && !state.isSleeping && !showingEvolution else { return }
        
        state.age += AppTheme.GameTiming.tickInterval
        applyDecay(multiplier: 1.0)
        
        // Track care history
        state.careHistory.recordStats(happiness: state.happiness, hunger: state.hunger)
        
        // Random events
        checkForPoop()
        checkForSickness()
        
        // Check evolution
        checkEvolution()
        
        // Check death
        checkDeath()
        
        // Spontaneous speech
        if let speech = creatureAI.spontaneousSpeech(for: state) {
            showFeedback(emoji: state.stage.sprite, text: speech)
        }
    }
    
    private func applyDecay(multiplier: Double) {
        state.hunger = max(0, state.hunger - AppTheme.GameTiming.decayHunger * multiplier)
        state.happiness = max(0, state.happiness - AppTheme.GameTiming.decayHappiness * multiplier)
        state.hygiene = max(0, state.hygiene - AppTheme.GameTiming.decayHygiene * multiplier)
        
        // Health drains when hungry or dirty
        if state.hunger < 20 || state.hygiene < 20 || state.isSick {
            state.health = max(0, state.health - AppTheme.GameTiming.healthDrain * multiplier)
        }
    }
    
    // MARK: - Actions
    
    func feed() {
        guard canPerformAction(.feed) else { return }
        guard state.stage.canEat && !state.isSleeping else {
            showFeedback(emoji: "❌", text: state.isSleeping ? "Sleeping!" : "Can't eat yet!")
            return
        }
        
        state.hunger = min(100, state.hunger + AppTheme.ActionEffects.feedHungerGain)
        state.weight += AppTheme.ActionEffects.feedWeightGain
        state.happiness = min(100, state.happiness + AppTheme.ActionEffects.feedHappinessGain)
        state.careHistory.recordFeeding()
        
        feedCooldown = Date().addingTimeInterval(AppTheme.Cooldowns.feed)
        showFeedback(emoji: "🍔", text: "+\(Int(AppTheme.ActionEffects.feedHungerGain))")
        save()
    }
    
    func play() {
        guard canPerformAction(.play) else { return }
        guard state.stage.canPlay && !state.isSleeping else {
            showFeedback(emoji: "❌", text: state.isSleeping ? "Sleeping!" : "Can't play yet!")
            return
        }
        
        if state.hunger < 10 {
            showFeedback(emoji: "😫", text: "Too hungry!")
            return
        }
        
        state.happiness = min(100, state.happiness + AppTheme.ActionEffects.playHappinessGain)
        state.hunger = max(0, state.hunger - AppTheme.ActionEffects.playHungerLoss)
        state.weight = max(1, state.weight - AppTheme.ActionEffects.playWeightLoss)
        state.careHistory.recordPlay()
        
        playCooldown = Date().addingTimeInterval(AppTheme.Cooldowns.play)
        showFeedback(emoji: "🎮", text: "+\(Int(AppTheme.ActionEffects.playHappinessGain)) 😊")
        save()
    }
    
    func clean() {
        guard canPerformAction(.clean) else { return }
        guard state.stage != .egg else {
            showFeedback(emoji: "❌", text: "Can't clean yet!")
            return
        }
        
        state.hygiene = min(100, state.hygiene + AppTheme.ActionEffects.cleanHygieneGain)
        state.happiness = min(100, state.happiness + AppTheme.ActionEffects.cleanHappinessGain)
        state.poopCount = 0
        state.careHistory.recordCleaning()
        
        cleanCooldown = Date().addingTimeInterval(AppTheme.Cooldowns.clean)
        showFeedback(emoji: "🧹", text: "Clean!")
        save()
    }
    
    func toggleSleep() {
        guard state.stage != .egg else {
            showFeedback(emoji: "❌", text: "Can't sleep yet!")
            return
        }
        
        state.isSleeping.toggle()
        
        if state.isSleeping {
            state.sleepStartTime = Date()
            showFeedback(emoji: "💤", text: "Good night!")
        } else {
            // Calculate health restored during sleep
            if let sleepStart = state.sleepStartTime {
                let duration = Date().timeIntervalSince(sleepStart)
                let ticks = duration / AppTheme.GameTiming.tickInterval
                let restored = ticks * AppTheme.ActionEffects.sleepHealthGain
                state.health = min(100, state.health + restored)
            }
            state.sleepStartTime = nil
            showFeedback(emoji: "☀️", text: "Good morning!")
        }
        
        save()
    }
    
    func discipline() {
        guard canPerformAction(.discipline) else { return }
        guard state.stage.canBeDisciplined && !state.isSleeping else {
            showFeedback(emoji: "❌", text: state.isSleeping ? "Sleeping!" : "Too young!")
            return
        }
        
        state.discipline = min(100, state.discipline + AppTheme.ActionEffects.disciplineGain)
        state.happiness = max(0, state.happiness - AppTheme.ActionEffects.disciplineHappinessLoss)
        state.careHistory.recordDiscipline()
        
        disciplineCooldown = Date().addingTimeInterval(AppTheme.Cooldowns.discipline)
        showFeedback(emoji: "👆", text: "+Discipline")
        save()
    }
    
    func giveMedicine() {
        guard state.isSick else {
            showFeedback(emoji: "🏥", text: "Not sick!")
            return
        }
        
        state.isSick = false
        state.health = min(100, state.health + 30)
        showFeedback(emoji: "💊", text: "Cured!")
        save()
    }
    
    private func canPerformAction(_ action: ActionType) -> Bool {
        let cooldown: Date
        switch action {
        case .feed: cooldown = feedCooldown
        case .play: cooldown = playCooldown
        case .clean: cooldown = cleanCooldown
        case .discipline: cooldown = disciplineCooldown
        }
        
        if Date() < cooldown {
            showFeedback(emoji: "⏳", text: "Wait!")
            return false
        }
        
        return true
    }
    
    enum ActionType {
        case feed, play, clean, discipline
    }
    
    // MARK: - Chat
    
    func sendChat(_ message: String) {
        Task {
            let response = await creatureAI.respond(to: message, stage: state.stage, state: state)
            if !response.isEmpty {
                showFeedback(emoji: state.stage.sprite, text: response)
            }
        }
    }
    
    // MARK: - Evolution
    
    private func checkEvolution() {
        guard let duration = state.stage.duration else { return }
        
        let timeInStage = Date().timeIntervalSince(state.stageStartDate)
        
        if timeInStage >= duration {
            evolve()
        }
    }
    
    private func evolve() {
        evolutionOldStage = state.stage
        evolutionNewStage = state.stage.nextStage(careHistory: state.careHistory)
        
        // Record in memory
        creatureAI.memoryManager.recordEvolution(from: evolutionOldStage, to: evolutionNewStage)
        creatureAI.memoryManager.updatePersonality(from: state.careHistory)
        
        showingEvolution = true
    }
    
    func completeEvolution() {
        state.stage = evolutionNewStage
        state.stageStartDate = Date()
        state.health = min(100, state.health + 20)
        state.happiness = min(100, state.happiness + 20)
        
        showingEvolution = false
        save()
    }
    
    // MARK: - Random Events
    
    private func checkForPoop() {
        if state.hunger < 80 && Double.random(in: 0...1) < 0.05 {
            state.poopCount += 1
            state.hygiene = max(0, state.hygiene - 10)
        }
    }
    
    private func checkForSickness() {
        guard !state.isSick else { return }
        
        var sickChance: Double = 0
        if state.hygiene < 20 { sickChance += 0.1 }
        if state.health < 30 { sickChance += 0.1 }
        if state.poopCount > 3 { sickChance += 0.15 }
        if state.hunger < 10 { sickChance += 0.05 }
        
        if Double.random(in: 0...1) < sickChance {
            state.isSick = true
            showFeedback(emoji: "🤢", text: "Sick!")
        }
    }
    
    // MARK: - Death & Revival
    
    private func checkDeath() {
        if state.health <= 0 {
            state.isDead = true
            
            if state.lives > 1 {
                showingDeath = true
            } else {
                showingGameOver = true
            }
        }
    }
    
    func revive() {
        guard state.lives > 1 else { return }
        
        state.lives -= 1
        state.isDead = false
        state.health = 50
        state.hunger = 50
        state.happiness = 50
        state.isSick = false
        
        showingDeath = false
        showFeedback(emoji: "💫", text: "Revived!")
        save()
    }
    
    func restart() {
        state = .new
        
        showingDeath = false
        showingGameOver = false
        showFeedback(emoji: "🆕", text: "New game!")
        
        Task {
            await persistence.deleteAllData()
            await creatureAI.memoryManager.reset()
        }
    }
    
    // MARK: - Feedback
    
    private func showFeedback(emoji: String, text: String) {
        feedbackDismissTask?.cancel()
        actionFeedback = (emoji, text)
        
        feedbackDismissTask = Task {
            try? await Task.sleep(nanoseconds: 3_000_000_000) // 3 seconds
            if !Task.isCancelled {
                actionFeedback = nil
            }
        }
    }
    
    func clearFeedback() {
        feedbackDismissTask?.cancel()
        actionFeedback = nil
        creatureAI.clearSpeech()
    }
    
    // MARK: - Computed Properties
    
    var currentMood: Mood {
        Mood.from(state: state)
    }
    
    var needsHungryIndicator: Bool {
        state.hunger < 30
    }
    
    var needsSleepyIndicator: Bool {
        !state.isSleeping && state.happiness < 40
    }
    
    var needsDirtyIndicator: Bool {
        state.hygiene < 30 || state.poopCount > 2
    }
    
    var needsSickIndicator: Bool {
        state.isSick
    }
}
