import XCTest
@testable import PixelPet

@MainActor
final class GameViewModelTickTests: XCTestCase {
    var viewModel: GameViewModel!

    override func setUp() async throws {
        try await super.setUp()
        // Clear persistence to ensure fresh start
        UserDefaults.standard.removeObject(forKey: "pixelPetGameState")
        UserDefaults.standard.removeObject(forKey: "pixelPetCreatureMemory")
        viewModel = GameViewModel()
    }

    override func tearDown() async throws {
        viewModel = nil
        UserDefaults.standard.removeObject(forKey: "pixelPetGameState")
        UserDefaults.standard.removeObject(forKey: "pixelPetCreatureMemory")
        try await super.tearDown()
    }

    // MARK: - Decay Tests

    func testTick_DecaysStatsCorrectly() {
        // Arrange
        viewModel.state.hunger = 100
        viewModel.state.happiness = 100
        viewModel.state.hygiene = 100
        viewModel.state.energy = 100
        viewModel.state.training = 100
        viewModel.state.health = 100 // Should remain 100 as stats are high

        // Act
        viewModel.tick()

        // Assert
        // Constants from AppTheme.GameTiming:
        // hunger: 5, happiness: 3, hygiene: 2, energy: 1, training: 0.5
        XCTAssertEqual(viewModel.state.hunger, 95, "Hunger should decay by 5")
        XCTAssertEqual(viewModel.state.happiness, 97, "Happiness should decay by 3")
        XCTAssertEqual(viewModel.state.hygiene, 98, "Hygiene should decay by 2")
        XCTAssertEqual(viewModel.state.energy, 99, "Energy should decay by 1")
        XCTAssertEqual(viewModel.state.training, 99.5, "Training should decay by 0.5")

        // Health check: Should not drain because all stats > 20 and not sick
        XCTAssertEqual(viewModel.state.health, 100, "Health should not drain when stats are good")
    }

    func testTick_ClampsStatsAtZero() {
        // Arrange: Set stats very low so decay would push them negative
        viewModel.state.hunger = 1
        viewModel.state.happiness = 1
        viewModel.state.hygiene = 1
        viewModel.state.energy = 0.5
        viewModel.state.training = 0.1

        // Act
        viewModel.tick()

        // Assert
        XCTAssertEqual(viewModel.state.hunger, 0)
        XCTAssertEqual(viewModel.state.happiness, 0)
        XCTAssertEqual(viewModel.state.hygiene, 0)
        XCTAssertEqual(viewModel.state.energy, 0)
        XCTAssertEqual(viewModel.state.training, 0)
    }

    // MARK: - Health Drain Tests

    func testTick_HealthDrains_WhenHungry() {
        // Arrange
        viewModel.state.hunger = 19 // < 20
        viewModel.state.health = 100
        // Ensure other stats are safe
        viewModel.state.hygiene = 50
        viewModel.state.energy = 50
        viewModel.state.isSick = false

        // Act
        viewModel.tick()

        // Assert
        // healthDrain is 2
        XCTAssertEqual(viewModel.state.health, 98, "Health should drain when hungry")
    }

    func testTick_HealthDrains_WhenDirty() {
        // Arrange
        viewModel.state.hygiene = 19 // < 20
        viewModel.state.health = 100
        // Ensure other stats are safe
        viewModel.state.hunger = 50
        viewModel.state.energy = 50
        viewModel.state.isSick = false

        // Act
        viewModel.tick()

        // Assert
        XCTAssertEqual(viewModel.state.health, 98, "Health should drain when dirty")
    }

    func testTick_HealthDrains_WhenTired() {
        // Arrange
        viewModel.state.energy = 19 // < 20
        viewModel.state.health = 100
        // Ensure other stats are safe
        viewModel.state.hunger = 50
        viewModel.state.hygiene = 50
        viewModel.state.isSick = false

        // Act
        viewModel.tick()

        // Assert
        XCTAssertEqual(viewModel.state.health, 98, "Health should drain when tired")
    }

    func testTick_HealthDrains_WhenSick() {
        // Arrange
        viewModel.state.isSick = true
        viewModel.state.health = 100
        // Ensure other stats are safe
        viewModel.state.hunger = 50
        viewModel.state.hygiene = 50
        viewModel.state.energy = 50

        // Act
        viewModel.tick()

        // Assert
        XCTAssertEqual(viewModel.state.health, 98, "Health should drain when sick")
    }

    func testTick_HealthDrain_DoesNotStack() {
        // Arrange: Trigger all drain conditions
        viewModel.state.hunger = 10
        viewModel.state.hygiene = 10
        viewModel.state.energy = 10
        viewModel.state.isSick = true
        viewModel.state.health = 100

        // Act
        viewModel.tick()

        // Assert
        // Should still only drain 2, not 8
        XCTAssertEqual(viewModel.state.health, 98, "Health drain should not stack")
    }

    // MARK: - Death Test

    func testTick_DeathCondition() {
        // Arrange
        viewModel.state.health = 1 // Just above 0
        viewModel.state.isSick = true // Ensure it drains
        // Default lives is 3, so should show death, not game over

        // Act
        viewModel.tick()

        // Assert
        XCTAssertEqual(viewModel.state.health, 0)
        XCTAssertTrue(viewModel.state.isDead)
        XCTAssertTrue(viewModel.showingDeath)
        XCTAssertFalse(viewModel.showingGameOver)
    }

    // MARK: - Evolution Test

    func testTick_TriggersEvolution() {
        // Arrange
        viewModel.state.stage = .egg
        // Egg duration is 30 seconds.
        // Set stageStartDate to 31 seconds ago
        viewModel.state.stageStartDate = Date().addingTimeInterval(-31)

        XCTAssertFalse(viewModel.showingEvolution)

        // Act
        viewModel.tick()

        // Assert
        XCTAssertTrue(viewModel.showingEvolution)

        // Verify evolution state preparation
        XCTAssertEqual(viewModel.evolutionOldStage, .egg)
        XCTAssertEqual(viewModel.evolutionNewStage, .baby)
        XCTAssertEqual(viewModel.state.stage, .egg, "Stage should not update until evolution is completed")
    }
}
