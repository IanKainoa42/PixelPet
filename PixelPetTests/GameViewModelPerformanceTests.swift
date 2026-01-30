import XCTest
import Combine
@testable import PixelPet

@MainActor
final class GameViewModelPerformanceTests: XCTestCase {
    var viewModel: GameViewModel!
    var cancellables: Set<AnyCancellable>!

    override func setUp() async throws {
        try await super.setUp()
        // Clear persistence
        UserDefaults.standard.removeObject(forKey: "pixelPetGameState")
        UserDefaults.standard.removeObject(forKey: "pixelPetCreatureMemory")

        viewModel = GameViewModel()
        cancellables = []

        // Ensure deterministic state (Egg stage) so spontaneousSpeech returns nil
        viewModel.state.stage = .egg
        viewModel.state.isSleeping = false
        viewModel.state.isDead = false
        viewModel.showingEvolution = false
    }

    override func tearDown() async throws {
        viewModel = nil
        cancellables = nil
        UserDefaults.standard.removeObject(forKey: "pixelPetGameState")
        UserDefaults.standard.removeObject(forKey: "pixelPetCreatureMemory")
        try await super.tearDown()
    }

    func testTickEmitsObjectWillChangeOnce_WhenNoSpeech() {
        // Arrange
        var emissionCount = 0
        viewModel.objectWillChange
            .sink { _ in
                emissionCount += 1
            }
            .store(in: &cancellables)

        // Act
        viewModel.tick()

        // Assert
        // Prior to fix: 2 emissions (intermediate update + final update)
        // After fix: 1 emission (final update only)
        XCTAssertEqual(emissionCount, 1, "tick() should trigger objectWillChange exactly once when no speech occurs")
    }
}
