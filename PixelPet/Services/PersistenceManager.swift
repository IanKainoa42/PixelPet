import Foundation

/// Handles saving and loading game state to UserDefaults
actor PersistenceManager {
    private let userDefaults = UserDefaults.standard
    private let gameStateKey = "pixelPetGameState"
    private let creatureMemoryKey = "pixelPetCreatureMemory"
    
    // Reuse encoder/decoder for performance
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    // MARK: - Game State
    
    func saveGameState(_ state: GameState) {
        do {
            let data = try encoder.encode(state)
            userDefaults.set(data, forKey: gameStateKey)
        } catch {
            print("Failed to save game state: \(error)")
        }
    }
    
    func loadGameState() -> GameState? {
        guard let data = userDefaults.data(forKey: gameStateKey) else {
            return nil
        }
        
        do {
            return try decoder.decode(GameState.self, from: data)
        } catch {
            print("Failed to load game state: \(error)")
            return nil
        }
    }
    
    func deleteGameState() {
        userDefaults.removeObject(forKey: gameStateKey)
    }
    
    // MARK: - Creature Memory
    
    func saveCreatureMemory(_ memory: CreatureMemory) {
        do {
            let data = try encoder.encode(memory)
            userDefaults.set(data, forKey: creatureMemoryKey)
        } catch {
            print("Failed to save creature memory: \(error)")
        }
    }
    
    func loadCreatureMemory() -> CreatureMemory? {
        guard let data = userDefaults.data(forKey: creatureMemoryKey) else {
            return nil
        }
        
        do {
            return try decoder.decode(CreatureMemory.self, from: data)
        } catch {
            print("Failed to load creature memory: \(error)")
            return nil
        }
    }
    
    func deleteCreatureMemory() {
        userDefaults.removeObject(forKey: creatureMemoryKey)
    }
    
    // MARK: - Full Reset
    
    func deleteAllData() {
        deleteGameState()
        deleteCreatureMemory()
    }
}
