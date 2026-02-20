import XCTest
import SwiftUI
@testable import PixelPet

final class ControlsViewTests: XCTestCase {

    @MainActor
    func testControlsView_Equality() {
        let viewModel1 = GameViewModel()
        let viewModel2 = GameViewModel()

        let date1 = Date(timeIntervalSince1970: 1000)
        let state1 = ControlsViewState(
            isSleeping: false,
            feedCooldown: date1,
            playCooldown: date1,
            cleanCooldown: date1,
            trainingCooldown: date1,
            disciplineCooldown: date1
        )

        // Identical
        let view1 = ControlsView(viewModel: viewModel1, state: state1)
        let view2 = ControlsView(viewModel: viewModel1, state: state1)
        XCTAssertTrue(view1 == view2)

        // Different State
        let state2 = ControlsViewState(
            isSleeping: true,
            feedCooldown: date1,
            playCooldown: date1,
            cleanCooldown: date1,
            trainingCooldown: date1,
            disciplineCooldown: date1
        )
        let view3 = ControlsView(viewModel: viewModel1, state: state2)
        XCTAssertFalse(view1 == view3)

        // Different ViewModel
        let view4 = ControlsView(viewModel: viewModel2, state: state1)
        XCTAssertFalse(view1 == view4)
    }
}
