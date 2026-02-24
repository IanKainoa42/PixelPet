import XCTest
@testable import PixelPet

final class PersistenceManagerTests: XCTestCase {

    var persistence: PersistenceManager!
    var defaults: UserDefaults!

    override func setUp() async throws {
        try await super.setUp()
        // Use a unique suite name for tests to avoid side effects
        guard let suite = UserDefaults(suiteName: "PixelPetTests") else {
            XCTFail("Failed to create UserDefaults suite")
            return
        }
        defaults = suite
        defaults.removePersistentDomain(forName: "PixelPetTests") // Ensure clean start
        persistence = PersistenceManager(userDefaults: defaults)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: "PixelPetTests")
        defaults = nil
        persistence = nil
        try await super.tearDown()
    }

    // MARK: - Game State Tests

    func testSaveAndLoadGameState() async {
        // Arrange
        var state = GameState.new
        state.happiness = 99
        state.hunger = 11

        // Act
        await persistence.saveGameState(state)
        let loadedState = await persistence.loadGameState()

        // Assert
        XCTAssertNotNil(loadedState)
        XCTAssertEqual(loadedState?.happiness, 99)
        XCTAssertEqual(loadedState?.hunger, 11)
    }

    func testLoadGameState_WhenEmpty_ReturnsNil() async {
        // Act
        let loadedState = await persistence.loadGameState()

        // Assert
        XCTAssertNil(loadedState)
    }

    func testDeleteGameState() async {
        // Arrange
        let state = GameState.new
        await persistence.saveGameState(state)

        // Act
        await persistence.deleteGameState()
        let loadedState = await persistence.loadGameState()

        // Assert
        XCTAssertNil(loadedState)
    }

    func testLoadGameState_CorruptedData_ReturnsNil() async {
        // Arrange
        let corruptedData = "invalid_json".data(using: .utf8)!
        // Accessing the key from persistence
        let key = await persistence.gameStateKey
        defaults.set(corruptedData, forKey: key)

        // Act
        let loadedState = await persistence.loadGameState()

        // Assert
        XCTAssertNil(loadedState)
    }

    // MARK: - Creature Memory Tests

    func testSaveAndLoadCreatureMemory() async {
        // Arrange
        var memory = CreatureMemory()
        memory.ownerName = "Jules"
        memory.setFavorite("Apple", category: "food")
        memory.learnWord("Hello")
        memory.learnWord("World")

        // Act
        await persistence.saveCreatureMemory(memory)
        let loadedMemory = await persistence.loadCreatureMemory()

        // Assert
        XCTAssertNotNil(loadedMemory)
        XCTAssertEqual(loadedMemory?.ownerName, "Jules")
        XCTAssertEqual(loadedMemory?.favorites["food"], "Apple")
        XCTAssertTrue(loadedMemory?.learnedWords.contains("hello") ?? false)
        XCTAssertTrue(loadedMemory?.learnedWords.contains("world") ?? false)
    }

    func testDeleteCreatureMemory() async {
        // Arrange
        var memory = CreatureMemory()
        memory.recordEvent("Test event")
        await persistence.saveCreatureMemory(memory)

        // Act
        await persistence.deleteCreatureMemory()
        let loadedMemory = await persistence.loadCreatureMemory()

        // Assert
        XCTAssertNil(loadedMemory)
    }

    func testLoadCreatureMemory_CorruptedData_ReturnsNil() async {
        // Arrange
        let corruptedData = "invalid_json".data(using: .utf8)!
        let key = await persistence.creatureMemoryKey
        defaults.set(corruptedData, forKey: key)

        // Act
        let loadedMemory = await persistence.loadCreatureMemory()

        // Assert
        XCTAssertNil(loadedMemory)
    }

    // MARK: - Full Reset Test

    func testDeleteAllData() async {
        // Arrange
        await persistence.saveGameState(.new)
        await persistence.saveCreatureMemory(CreatureMemory())

        // Act
        await persistence.deleteAllData()

        let loadedState = await persistence.loadGameState()
        let loadedMemory = await persistence.loadCreatureMemory()

        // Assert
        XCTAssertNil(loadedState)
        XCTAssertNil(loadedMemory)
    }
}
