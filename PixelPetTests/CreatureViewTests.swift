import XCTest
import SwiftUI
@testable import PixelPet

final class CreatureViewTests: XCTestCase {
    func testCreatureViewStateEquatable() {
        let state1 = CreatureViewState(speech: "Hello", stage: .baby, mood: .happy, isSleeping: false, isDead: false, isSick: false)
        let state2 = CreatureViewState(speech: "Hello", stage: .baby, mood: .happy, isSleeping: false, isDead: false, isSick: false)
        let state3 = CreatureViewState(speech: "Hi", stage: .baby, mood: .happy, isSleeping: false, isDead: false, isSick: false)
        let state4 = CreatureViewState(speech: "Hello", stage: .child, mood: .happy, isSleeping: false, isDead: false, isSick: false)

        XCTAssertEqual(state1, state2, "Identical states should be equal")
        XCTAssertNotEqual(state1, state3, "States with different speech should not be equal")
        XCTAssertNotEqual(state1, state4, "States with different stage should not be equal")
    }

    func testCreatureViewEquatable() {
        let viewModel1 = GameViewModel()
        let viewModel2 = GameViewModel()

        let state1 = CreatureViewState(speech: "Hello", stage: .baby, mood: .happy, isSleeping: false, isDead: false, isSick: false)
        let state2 = CreatureViewState(speech: "Hello", stage: .baby, mood: .happy, isSleeping: false, isDead: false, isSick: false)
        let state3 = CreatureViewState(speech: "Hi", stage: .baby, mood: .happy, isSleeping: false, isDead: false, isSick: false)

        let view1 = CreatureView(viewModel: viewModel1, state: state1)
        let view2 = CreatureView(viewModel: viewModel1, state: state2)
        let view3 = CreatureView(viewModel: viewModel1, state: state3)
        let view4 = CreatureView(viewModel: viewModel2, state: state1)

        XCTAssertEqual(view1, view2, "Views with same view model and state should be equal")
        XCTAssertNotEqual(view1, view3, "Views with same view model but different state should not be equal")
        XCTAssertNotEqual(view1, view4, "Views with different view models should not be equal")
    }
}
