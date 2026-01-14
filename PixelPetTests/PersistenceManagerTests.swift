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
        state.name = "TestPet"

        // Act
        await persistence.saveGameState(state)
        let loadedState = await persistence.loadGameState()

        // Assert
        XCTAssertNotNil(loadedState)
        XCTAssertEqual(loadedState?.happiness, 99)
        XCTAssertEqual(loadedState?.hunger, 11)
        XCTAssertEqual(loadedState?.name, "TestPet")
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
        let memory = CreatureMemory(
            interactions: 5,
            favoriteFood: "Apple",
            learnedWords: ["Hello", "World"]
        )

        // Act
        await persistence.saveCreatureMemory(memory)
        let loadedMemory = await persistence.loadCreatureMemory()

        // Assert
        XCTAssertNotNil(loadedMemory)
        XCTAssertEqual(loadedMemory?.interactions, 5)
        XCTAssertEqual(loadedMemory?.favoriteFood, "Apple")
        XCTAssertEqual(loadedMemory?.learnedWords, ["Hello", "World"])
    }

    func testDeleteCreatureMemory() async {
        // Arrange
        let memory = CreatureMemory(interactions: 1)
        await persistence.saveCreatureMemory(memory)

        // Act
        await persistence.deleteCreatureMemory()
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
