import XCTest
import SwiftUI
@testable import PixelPet

final class CreatureViewTests: XCTestCase {

    func testCreatureViewState_Equality() {
        let state1 = CreatureViewState(
            speech: "Hi",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )
        let state2 = CreatureViewState(
            speech: "Hi",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )
        XCTAssertEqual(state1, state2, "Identical states should be equal")

        let state3 = CreatureViewState(
            speech: "Hello",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )
        XCTAssertNotEqual(state1, state3, "States with different speech should not be equal")

        let state4 = CreatureViewState(
            speech: "Hi",
            stage: .adult,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )
        XCTAssertNotEqual(state1, state4, "States with different stages should not be equal")

        let state5 = CreatureViewState(
            speech: "Hi",
            stage: .baby,
            mood: .sad,
            isSleeping: false,
            isDead: false,
            isSick: false
        )
        XCTAssertNotEqual(state1, state5, "States with different moods should not be equal")
    }

    func testCreatureView_Equality() {
        let viewModel1 = GameViewModel()
        let viewModel2 = GameViewModel()

        let state = CreatureViewState(
            speech: "Hi",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )

        let view1 = CreatureView(viewModel: viewModel1, state: state)
        let view2 = CreatureView(viewModel: viewModel1, state: state)

        XCTAssertTrue(view1 == view2, "Views with same state and same viewModel instance should be equal")

        let view3 = CreatureView(viewModel: viewModel2, state: state)
        XCTAssertFalse(view1 == view3, "Views with same state but different viewModel instances should not be equal")

        let differentState = CreatureViewState(
            speech: "Bye",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )
        let view4 = CreatureView(viewModel: viewModel1, state: differentState)
        XCTAssertFalse(view1 == view4, "Views with different states should not be equal")
    }
}
