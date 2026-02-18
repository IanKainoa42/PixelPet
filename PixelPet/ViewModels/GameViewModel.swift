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
    
    struct ActionFeedback: Equatable {
        let iconType: PixelIconType?
        let text: String
    }

    @Published var actionFeedback: ActionFeedback?
    
    // MARK: - AI
    
    let creatureAI = CreatureAI()
    
    // MARK: - Cooldowns
    
    @Published var feedCooldown: Date = .distantPast
    @Published var playCooldown: Date = .distantPast
    @Published var cleanCooldown: Date = .distantPast
    @Published var disciplineCooldown: Date = .distantPast
    @Published var trainingCooldown: Date = .distantPast
    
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
        // Optimization: Create a local copy with the updated timestamp to avoid
        // triggering an unnecessary view re-render via @Published state.
        var stateToSave = state
        stateToSave.lastUpdate = Date()

        Task {
            await persistence.saveGameState(stateToSave)
        }
    }
    
    func processOfflineTime() {
        let elapsed = Date().timeIntervalSince(state.lastUpdate)
        guard elapsed > 10 else { return }
        
        // Apply reduced decay for offline time
        let ticks = Int(elapsed / AppTheme.GameTiming.tickInterval)

        // Optimization: Batch updates to prevent excessive view refreshes
        var tempState = state

        for _ in 0..<min(ticks, 100) { // Cap to prevent huge catch-up
            applyDecay(to: &tempState, multiplier: 0.3)
        }
        
        tempState.age += elapsed
        state = tempState

        checkEvolution(state: state)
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
    
    func tick() {
        guard !state.isDead && !state.isSleeping && !showingEvolution else { return }
        
        var tempState = state

        // Update entropy for stable mood rendering until next tick
        tempState.moodEntropy = Double.random(in: 0...1)

        tempState.age += AppTheme.GameTiming.tickInterval
        applyDecay(to: &tempState, multiplier: 1.0)
        
        // Track care history
        tempState.careHistory.recordStats(happiness: tempState.happiness, hunger: tempState.hunger)
        
        // Random events
        checkForPoop(state: &tempState)
        checkForSickness(state: &tempState)
        
        // Check evolution
        checkEvolution(state: tempState)
        
        // Check death
        checkDeath(state: &tempState)

        // Spontaneous speech
        let speech = creatureAI.spontaneousSpeech(for: tempState)

        if let speech = speech {
            showFeedback(iconType: nil, text: speech)
        }

        // Apply batched updates
        state = tempState
    }
    
    private func applyDecay(to state: inout GameState, multiplier: Double) {
        state.hunger = max(0, state.hunger - AppTheme.GameTiming.decayHunger * multiplier)
        state.happiness = max(0, state.happiness - AppTheme.GameTiming.decayHappiness * multiplier)
        state.hygiene = max(0, state.hygiene - AppTheme.GameTiming.decayHygiene * multiplier)
        state.energy = max(0, state.energy - AppTheme.GameTiming.decayEnergy * multiplier)
        state.training = max(0, state.training - AppTheme.GameTiming.decayTraining * multiplier)
        
        // Health drains when hungry, dirty, or exhausted
        if state.hunger < 20 || state.hygiene < 20 || state.energy < 20 || state.isSick {
            state.health = max(0, state.health - AppTheme.GameTiming.healthDrain * multiplier)
        }
    }
    
    // MARK: - Actions
    
    func feed() {
        guard canPerformAction(.feed) else { return }
        guard state.stage.canEat && !state.isSleeping else {
            showFeedback(iconType: nil, text: state.isSleeping ? "Sleeping!" : "Can't eat yet!")
            return
        }
        
        var tempState = state
        tempState.hunger = min(100, tempState.hunger + AppTheme.ActionEffects.feedHungerGain)
        tempState.weight += AppTheme.ActionEffects.feedWeightGain
        tempState.happiness = min(100, tempState.happiness + AppTheme.ActionEffects.feedHappinessGain)
        tempState.careHistory.recordFeeding()
        state = tempState
        
        feedCooldown = Date().addingTimeInterval(AppTheme.Cooldowns.feed)
        showFeedback(iconType: .feed, text: "+\(Int(AppTheme.ActionEffects.feedHungerGain))")
        save()
    }
    
    func play() {
        guard canPerformAction(.play) else { return }
        guard state.stage.canPlay && !state.isSleeping else {
            showFeedback(iconType: nil, text: state.isSleeping ? "Sleeping!" : "Can't play yet!")
            return
        }
        
        if state.hunger < 10 {
            showFeedback(iconType: nil, text: "Too hungry!")
            return
        }
        
        var tempState = state
        tempState.happiness = min(100, tempState.happiness + AppTheme.ActionEffects.playHappinessGain)
        tempState.hunger = max(0, tempState.hunger - AppTheme.ActionEffects.playHungerLoss)
        tempState.weight = max(1, tempState.weight - AppTheme.ActionEffects.playWeightLoss)
        tempState.careHistory.recordPlay()
        state = tempState
        
        playCooldown = Date().addingTimeInterval(AppTheme.Cooldowns.play)
        showFeedback(iconType: .play, text: "+\(Int(AppTheme.ActionEffects.playHappinessGain))")
        save()
    }
    
    func clean() {
        guard canPerformAction(.clean) else { return }
        guard state.stage != .egg else {
            showFeedback(iconType: nil, text: "Can't clean yet!")
            return
        }
        
        var tempState = state
        tempState.hygiene = min(100, tempState.hygiene + AppTheme.ActionEffects.cleanHygieneGain)
        tempState.happiness = min(100, tempState.happiness + AppTheme.ActionEffects.cleanHappinessGain)
        tempState.poopCount = 0
        tempState.careHistory.recordCleaning()
        state = tempState
        
        cleanCooldown = Date().addingTimeInterval(AppTheme.Cooldowns.clean)
        showFeedback(iconType: .clean, text: "Clean!")
        save()
    }
    
    func toggleSleep() {
        guard state.stage != .egg else {
            showFeedback(iconType: nil, text: "Can't sleep yet!")
            return
        }
        
        var tempState = state
        tempState.isSleeping.toggle()
        
        if tempState.isSleeping {
            tempState.sleepStartTime = Date()
            showFeedback(iconType: .sleep, text: "Good night!")
        } else {
            // Calculate health and energy restored during sleep
            if let sleepStart = tempState.sleepStartTime {
                let duration = Date().timeIntervalSince(sleepStart)
                let ticks = duration / AppTheme.GameTiming.tickInterval
                let healthRestored = ticks * AppTheme.ActionEffects.sleepHealthGain
                let energyRestored = ticks * AppTheme.ActionEffects.sleepEnergyGain
                tempState.health = min(100, tempState.health + healthRestored)
                tempState.energy = min(100, tempState.energy + energyRestored)
            }
            tempState.sleepStartTime = nil
            showFeedback(iconType: .wake, text: "Good morning!")
        }
        state = tempState
        
        save()
    }
    
    func train() {
        guard canPerformAction(.training) else { return }
        guard state.stage.canPlay && !state.isSleeping else {
            showFeedback(iconType: nil, text: state.isSleeping ? "Sleeping!" : "Can't train yet!")
            return
        }
        
        if state.energy < 20 {
            showFeedback(iconType: nil, text: "Too tired!")
            return
        }
        
        var tempState = state
        tempState.training = min(100, tempState.training + AppTheme.ActionEffects.trainingGain)
        tempState.energy = max(0, tempState.energy - AppTheme.ActionEffects.trainingEnergyLoss)
        tempState.happiness = min(100, tempState.happiness + AppTheme.ActionEffects.trainingHappinessGain)
        tempState.careHistory.recordTraining()
        state = tempState
        
        trainingCooldown = Date().addingTimeInterval(AppTheme.Cooldowns.training)
        showFeedback(iconType: .train, text: "+\(Int(AppTheme.ActionEffects.trainingGain))")
        save()
    }
    
    func discipline() {
        guard canPerformAction(.discipline) else { return }
        guard state.stage.canBeDisciplined && !state.isSleeping else {
            showFeedback(iconType: nil, text: state.isSleeping ? "Sleeping!" : "Too young!")
            return
        }
        
        var tempState = state
        tempState.discipline = min(100, tempState.discipline + AppTheme.ActionEffects.disciplineGain)
        tempState.happiness = max(0, tempState.happiness - AppTheme.ActionEffects.disciplineHappinessLoss)
        tempState.careHistory.recordDiscipline()
        state = tempState
        
        disciplineCooldown = Date().addingTimeInterval(AppTheme.Cooldowns.discipline)
        showFeedback(iconType: nil, text: "+Discipline")
        save()
    }
    
    func giveMedicine() {
        guard state.isSick else {
            showFeedback(iconType: .sick, text: "Not sick!")
            return
        }
        
        var tempState = state
        tempState.isSick = false
        tempState.health = min(100, tempState.health + 30)
        state = tempState

        showFeedback(iconType: .sick, text: "Cured!")
        save()
    }
    
    private func canPerformAction(_ action: ActionType) -> Bool {
        let cooldown: Date
        switch action {
        case .feed: cooldown = feedCooldown
        case .play: cooldown = playCooldown
        case .clean: cooldown = cleanCooldown
        case .discipline: cooldown = disciplineCooldown
        case .training: cooldown = trainingCooldown
        }
        
        if Date() < cooldown {
            showFeedback(iconType: nil, text: "Wait!")
            return false
        }
        
        return true
    }
    
    enum ActionType {
        case feed, play, clean, discipline, training
    }
    
    // MARK: - Chat
    
    func sendChat(_ message: String) {
        Task {
            let response = await creatureAI.respond(to: message, stage: state.stage, state: state)
            if !response.isEmpty {
                showFeedback(iconType: nil, text: response)
            }
        }
    }
    
    // MARK: - Evolution
    
    private func checkEvolution(state: GameState) {
        guard let duration = state.stage.duration else { return }
        
        let timeInStage = Date().timeIntervalSince(state.stageStartDate)
        
        if timeInStage >= duration {
            evolve(from: state)
        }
    }
    
    private func evolve(from currentState: GameState) {
        evolutionOldStage = currentState.stage
        evolutionNewStage = currentState.stage.nextStage(careHistory: currentState.careHistory)
        
        // Record in memory
        creatureAI.memoryManager.recordEvolution(from: evolutionOldStage, to: evolutionNewStage, saveImmediately: false)
        creatureAI.memoryManager.updatePersonality(from: currentState.careHistory)
        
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
    
    private func checkForPoop(state: inout GameState) {
        if state.hunger < 80 && Double.random(in: 0...1) < 0.05 {
            state.poopCount += 1
            state.hygiene = max(0, state.hygiene - 10)
        }
    }
    
    private func checkForSickness(state: inout GameState) {
        guard !state.isSick else { return }
        
        var sickChance: Double = 0
        if state.hygiene < 20 { sickChance += 0.1 }
        if state.health < 30 { sickChance += 0.1 }
        if state.poopCount > 3 { sickChance += 0.15 }
        if state.hunger < 10 { sickChance += 0.05 }
        
        if Double.random(in: 0...1) < sickChance {
            state.isSick = true
            showFeedback(iconType: .sick, text: "Sick!")
        }
    }
    
    // MARK: - Death & Revival
    
    private func checkDeath(state: inout GameState) {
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
        
        var tempState = state
        tempState.lives -= 1
        tempState.isDead = false
        tempState.health = 50
        tempState.hunger = 50
        tempState.happiness = 50
        tempState.isSick = false
        state = tempState
        
        showingDeath = false
        showFeedback(iconType: nil, text: "Revived!")
        save()
    }
    
    func restart() {
        state = .new
        
        showingDeath = false
        showingGameOver = false
        showFeedback(iconType: nil, text: "New game!")
        
        Task {
            await persistence.deleteAllData()
            await creatureAI.memoryManager.reset()
        }
    }
    
    // MARK: - Feedback
    
    private func showFeedback(iconType: PixelIconType?, text: String) {
        feedbackDismissTask?.cancel()
        actionFeedback = ActionFeedback(iconType: iconType, text: text)
        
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
        !state.isSleeping && state.energy < 40
    }
    
    var needsDirtyIndicator: Bool {
        state.hygiene < 30 || state.poopCount > 2
    }
    
    var needsSickIndicator: Bool {
        state.isSick
    }
    
    var needsTiredIndicator: Bool {
        state.energy < 30
    }
}
