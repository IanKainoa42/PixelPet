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

        // Identical
        XCTAssertEqual(state1, state2, "States with identical properties should be equal")

        // Differences
        let diffSpeech = CreatureViewState(speech: "Hello", stage: .baby, mood: .happy, isSleeping: false, isDead: false, isSick: false)
        let diffStage = CreatureViewState(speech: "Hi", stage: .child, mood: .happy, isSleeping: false, isDead: false, isSick: false)
        let diffMood = CreatureViewState(speech: "Hi", stage: .baby, mood: .sad, isSleeping: false, isDead: false, isSick: false)
        let diffSleeping = CreatureViewState(speech: "Hi", stage: .baby, mood: .happy, isSleeping: true, isDead: false, isSick: false)
        let diffDead = CreatureViewState(speech: "Hi", stage: .baby, mood: .happy, isSleeping: false, isDead: true, isSick: false)
        let diffSick = CreatureViewState(speech: "Hi", stage: .baby, mood: .happy, isSleeping: false, isDead: false, isSick: true)

        XCTAssertNotEqual(state1, diffSpeech, "States with different speech should not be equal")
        XCTAssertNotEqual(state1, diffStage, "States with different stage should not be equal")
        XCTAssertNotEqual(state1, diffMood, "States with different mood should not be equal")
        XCTAssertNotEqual(state1, diffSleeping, "States with different sleeping state should not be equal")
        XCTAssertNotEqual(state1, diffDead, "States with different death state should not be equal")
        XCTAssertNotEqual(state1, diffSick, "States with different sick state should not be equal")
    }

    func testCreatureView_Equality() {
        let viewModel1 = GameViewModel()
        let viewModel2 = GameViewModel()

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
        let state3 = CreatureViewState(
            speech: "Hello",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )

        // Same ViewModel, same state
        let view1 = CreatureView(viewModel: viewModel1, state: state1)
        let view2 = CreatureView(viewModel: viewModel1, state: state2)
        XCTAssertTrue(view1 == view2, "CreatureViews with the identical ViewModel and equal state should be equal")

        // Different ViewModel, same state
        let view3 = CreatureView(viewModel: viewModel2, state: state1)
        XCTAssertFalse(view1 == view3, "CreatureViews with different ViewModels should not be equal even if state is equal")

        // Same ViewModel, different state
        let view4 = CreatureView(viewModel: viewModel1, state: state3)
        XCTAssertFalse(view1 == view4, "CreatureViews with identical ViewModels but different state should not be equal")
    }
}
