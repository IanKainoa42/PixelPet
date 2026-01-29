import XCTest
import Combine
@testable import PixelPet

final class GameViewModelPerformanceTests: XCTestCase {
    var viewModel: GameViewModel!
    var cancellables: Set<AnyCancellable>!

    override func setUp() {
        super.setUp()
        viewModel = GameViewModel()
        cancellables = []
    }

    override func tearDown() {
        viewModel = nil
        cancellables = nil
        super.tearDown()
    }

    func testTick_BatchesUpdates() {
        // Given
        let expectation = XCTestExpectation(description: "Tick should trigger minimal updates")
        var updateCount = 0

        viewModel.objectWillChange
            .sink { _ in
                updateCount += 1
            }
            .store(in: &cancellables)

        // When
        viewModel.tick()

        // Then
        // Expected behavior after optimization:
        // 1. state update (via state = tempState)
        // 2. Optional: actionFeedback update (via showFeedback)
        // 3. Optional: showingEvolution update
        // 4. Optional: showingDeath update

        // Before optimization, `state = tempState` was called twice, guaranteeing at least 2 updates (plus potential feedback).
        // After optimization, `state = tempState` is called once.

        // Since we can't easily control random events in this test setup,
        // we assert a reasonable upper bound.
        // If no events occur: 1 update.
        // If feedback occurs: 2 updates.
        // If evolution/death occurs: +1 update.

        // Ideally we want to verify it's NOT 3+ for a simple tick.

        // Note: XCTest runs synchronously, so by the time tick() returns, updates should have fired.

        XCTAssertLessThanOrEqual(updateCount, 2, "GameViewModel.tick() should batch state updates (expected <= 2 updates, got \(updateCount))")

        expectation.fulfill()
    }
}
