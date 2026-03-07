import XCTest
import SwiftUI
@testable import PixelPet

final class CreatureViewTests: XCTestCase {
    // Basic test to verify struct init and properties
    @MainActor
    func testCreatureView_Initialization() {
        let viewModel = GameViewModel()
        let state = CreatureViewState(
            speech: "Hello!",
            stage: .baby,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false
        )
        let view = CreatureView(viewModel: viewModel, state: state)
        XCTAssertNotNil(view)
        XCTAssertEqual(view.state.speech, "Hello!")
        XCTAssertEqual(view.state.stage, .baby)
        XCTAssertEqual(view.state.mood, .happy)
        XCTAssertEqual(view.state.isSleeping, false)
        XCTAssertEqual(view.state.isDead, false)
        XCTAssertEqual(view.state.isSick, false)
    }
}
