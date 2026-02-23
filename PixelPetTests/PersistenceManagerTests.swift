import XCTest
@testable import PixelPet

final class PersistenceManagerTests: XCTestCase {

    var persistence: PersistenceManager!

    override func setUp() async throws {
        try await super.setUp()
        persistence = PersistenceManager()
        // Ensure clean state
        await persistence.deleteAllData()
    }

    override func tearDown() async throws {
        await persistence.deleteAllData()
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
        // learnedWords are lowercased by learnWord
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

    // MARK: - Error Handling Tests

    func testLoadGameState_CorruptedData() async {
        // Arrange
        let corruptedData = "Not JSON".data(using: .utf8)!
        UserDefaults.standard.set(corruptedData, forKey: "pixelPetGameState")

        // Act
        let loadedState = await persistence.loadGameState()

        // Assert
        XCTAssertNil(loadedState)
    }

    func testLoadCreatureMemory_CorruptedData() async {
        // Arrange
        let corruptedData = "Not JSON".data(using: .utf8)!
        UserDefaults.standard.set(corruptedData, forKey: "pixelPetCreatureMemory")

        // Act
        let loadedMemory = await persistence.loadCreatureMemory()

        // Assert
        XCTAssertNil(loadedMemory)
    }

    func testLoadGameState_InvalidJSON() async {
        // Arrange
        let invalidJSON = "{\"wrongKey\": \"value\"}".data(using: .utf8)!
        UserDefaults.standard.set(invalidJSON, forKey: "pixelPetGameState")

        // Act
        let loadedState = await persistence.loadGameState()

        // Assert
        XCTAssertNil(loadedState)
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
