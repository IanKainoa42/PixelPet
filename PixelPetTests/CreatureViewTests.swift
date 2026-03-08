import XCTest
import SwiftUI
@testable import PixelPet

final class CreatureViewTests: XCTestCase {

    @MainActor
    func testCreatureView_Equality() {
        let viewModel1 = GameViewModel()
        let viewModel2 = GameViewModel()

        let state = CreatureViewState(
            speech: "Hello",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )

        let view1 = CreatureView(viewModel: viewModel1, state: state)
        let view2 = CreatureView(viewModel: viewModel1, state: state)

        // Same ViewModel, same state -> Equal
        XCTAssertTrue(view1 == view2)

        // Different ViewModel -> Not Equal (reference check)
        let view3 = CreatureView(viewModel: viewModel2, state: state)
        XCTAssertFalse(view1 == view3)

        // Different State -> Not Equal
        let diffState = CreatureViewState(
            speech: "Hi",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )
        let view4 = CreatureView(viewModel: viewModel1, state: diffState)
        XCTAssertFalse(view1 == view4)
    }
}
