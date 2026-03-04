import XCTest
import SwiftUI
@testable import PixelPet

final class CreatureViewTests: XCTestCase {

    func testCreatureViewState_Equality() {
        let state1 = CreatureViewState(
            speech: "Hi", stage: .baby, mood: .happy, isSleeping: false, isDead: false, isSick: false
        )
        let state2 = CreatureViewState(
            speech: "Hi", stage: .baby, mood: .happy, isSleeping: false, isDead: false, isSick: false
        )
        let state3 = CreatureViewState(
            speech: "Hello", stage: .baby, mood: .happy, isSleeping: false, isDead: false, isSick: false
        )

        XCTAssertEqual(state1, state2)
        XCTAssertNotEqual(state1, state3)
    }

    func testCreatureView_InitializationAndEquality() {
        let viewModel1 = GameViewModel()
        let viewModel2 = GameViewModel()

        let state = CreatureViewState(
            speech: nil, stage: .child, mood: .neutral, isSleeping: true, isDead: false, isSick: false
        )

        let view1 = CreatureView(viewModel: viewModel1, state: state)
        let view2 = CreatureView(viewModel: viewModel1, state: state)
        let view3 = CreatureView(viewModel: viewModel2, state: state)

        // Equal if same view model and state
        XCTAssertTrue(view1 == view2)

        // Not equal if different view model
        XCTAssertFalse(view1 == view3)
    }
}
