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

    func testTickUpdatesState() {
        // Arrange
        // Set initial hunger to 100
        viewModel.state.hunger = 100
        // Set decay to known value via constants
        // AppTheme.GameTiming.decayHunger is 5.

        // Act
        viewModel.tick()

        // Assert
        // If state is updated, hunger should be less than 100
        XCTAssertLessThan(viewModel.state.hunger, 100, "Hunger should decrease after tick")
    }
}
