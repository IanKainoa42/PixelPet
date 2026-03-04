import XCTest
import SwiftUI
@testable import PixelPet

final class InlineChatViewTests: XCTestCase {

    // MARK: - State Tests
    func testInlineChatViewState() {
        let state = InlineChatViewState(stage: .baby)
        XCTAssertEqual(state.stage, .baby)
    }

    // MARK: - View Tests
    // Without ViewInspector, we can at least ensure we can instantiate the view
    // and its state is correctly assigned
    func testInlineChatView_Initialization() {
        let state = InlineChatViewState(stage: .teen)
        var sentMessage: String? = nil
        var closeCalled = false

        let view = InlineChatView(
            state: state,
            onSend: { msg in sentMessage = msg },
            onClose: { closeCalled = true }
        )

        XCTAssertEqual(view.state, state)
    }
}
