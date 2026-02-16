import XCTest
import SwiftUI
@testable import PixelPet

@MainActor
final class ControlsViewTests: XCTestCase {

    var viewModel: GameViewModel!

    override func setUp() async throws {
        try await super.setUp()
        // Clear persistence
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

    func testControlsView_Equality_Identical() {
        let state = ControlsViewState(
            isSleeping: false,
            feedCooldown: .distantPast,
            playCooldown: .distantPast,
            cleanCooldown: .distantPast,
            trainingCooldown: .distantPast,
            disciplineCooldown: .distantPast
        )

        let view1 = ControlsView(viewModel: viewModel, state: state)
        let view2 = ControlsView(viewModel: viewModel, state: state)

        XCTAssertTrue(view1 == view2, "ControlsView instances with same state and viewModel should be equal")
    }

    func testControlsView_Equality_DifferentViewModel() {
        let state = ControlsViewState(
            isSleeping: false,
            feedCooldown: .distantPast,
            playCooldown: .distantPast,
            cleanCooldown: .distantPast,
            trainingCooldown: .distantPast,
            disciplineCooldown: .distantPast
        )

        let otherViewModel = GameViewModel()

        let view1 = ControlsView(viewModel: viewModel, state: state)
        let view2 = ControlsView(viewModel: otherViewModel, state: state)

        XCTAssertFalse(view1 == view2, "ControlsView instances with different viewModel identity should not be equal")
    }

    func testControlsView_Equality_DifferentState() {
        let state1 = ControlsViewState(
            isSleeping: false,
            feedCooldown: .distantPast,
            playCooldown: .distantPast,
            cleanCooldown: .distantPast,
            trainingCooldown: .distantPast,
            disciplineCooldown: .distantPast
        )

        let state2 = ControlsViewState(
            isSleeping: true, // Different
            feedCooldown: .distantPast,
            playCooldown: .distantPast,
            cleanCooldown: .distantPast,
            trainingCooldown: .distantPast,
            disciplineCooldown: .distantPast
        )

        let view1 = ControlsView(viewModel: viewModel, state: state1)
        let view2 = ControlsView(viewModel: viewModel, state: state2)

        XCTAssertFalse(view1 == view2, "ControlsView instances with different state should not be equal")
    }

    func testControlsView_Equality_DifferentCooldown() {
        let now = Date()
        let later = now.addingTimeInterval(10)

        let state1 = ControlsViewState(
            isSleeping: false,
            feedCooldown: now,
            playCooldown: .distantPast,
            cleanCooldown: .distantPast,
            trainingCooldown: .distantPast,
            disciplineCooldown: .distantPast
        )

        let state2 = ControlsViewState(
            isSleeping: false,
            feedCooldown: later, // Different
            playCooldown: .distantPast,
            cleanCooldown: .distantPast,
            trainingCooldown: .distantPast,
            disciplineCooldown: .distantPast
        )

        let view1 = ControlsView(viewModel: viewModel, state: state1)
        let view2 = ControlsView(viewModel: viewModel, state: state2)

        XCTAssertFalse(view1 == view2, "ControlsView instances with different cooldown should not be equal")
    }
}
