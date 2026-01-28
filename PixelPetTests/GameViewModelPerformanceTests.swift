import XCTest
import Combine
@testable import PixelPet

@MainActor
final class GameViewModelPerformanceTests: XCTestCase {
    var viewModel: GameViewModel!
    var cancellables: Set<AnyCancellable>!

    override func setUp() async throws {
        try await super.setUp()
        // Ensure clean state
        UserDefaults.standard.removeObject(forKey: "pixelPetGameState")
        UserDefaults.standard.removeObject(forKey: "pixelPetCreatureMemory")

        viewModel = GameViewModel()
        cancellables = []

        // Wait for async initialization (loadGame)
        try await Task.sleep(nanoseconds: 100_000_000)
    }

    override func tearDown() async throws {
        viewModel = nil
        cancellables = nil
        UserDefaults.standard.removeObject(forKey: "pixelPetGameState")
        UserDefaults.standard.removeObject(forKey: "pixelPetCreatureMemory")
        try await super.tearDown()
    }

    func testTickEmissionsOptimized() {
        // Arrange
        // Set state to egg so no speech occurs (CreatureAI returns nil for egg)
        viewModel.state.stage = .egg
        viewModel.state.hunger = 50
        viewModel.state.isSleeping = false

        var emissionCount = 0
        viewModel.objectWillChange
            .sink { _ in
                emissionCount += 1
            }
            .store(in: &cancellables)

        // Act
        viewModel.tick()

        // Assert
        // We expect exactly 1 emission (state update).
        // Before fix: It was 2 (state = tempState, then state = tempState again).
        XCTAssertEqual(emissionCount, 1, "Tick should trigger exactly 1 emission when no speech occurs")

        // Verify functional correctness
        XCTAssertLessThan(viewModel.state.hunger, 50, "State should be updated (hunger decay)")
    }
}
