import XCTest
import SwiftUI
@testable import PixelPet

final class ChatOverlayTests: XCTestCase {

    @MainActor
    func testChatOverlay_Initialization_And_ViewModelInteraction() {
        let viewModel = GameViewModel()
        let initialSpeech = viewModel.creatureAI.currentSpeech
        XCTAssertNil(initialSpeech, "Creature should not be speaking initially")

        let view = ChatOverlay()
            .environmentObject(viewModel)

        // Test basic interaction with ViewModel logic that the view relies on
        viewModel.sendChat("Hello")

        // Simulating the view's action
        XCTAssertTrue(viewModel.creatureAI.isThinking, "Creature should be thinking after chat is sent")

        // Wait for LLM to mock response
        let expectation = XCTestExpectation(description: "LLM Response")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            XCTAssertNotNil(viewModel.creatureAI.currentSpeech, "Creature should speak after processing")
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 1.0)
    }

    @MainActor
    func testChatOverlay_QuickPhrasesLogic() {
        // We can test the view model stage changes which control quick phrases,
        // and ensure the properties align properly.
        let viewModel = GameViewModel()
        viewModel.state.stage = .baby

        // Simulating a tap on a quick phrase
        viewModel.sendChat("Hi!")
        XCTAssertTrue(viewModel.creatureAI.isThinking, "Quick phrase should trigger chat processing")
    }
}

extension ChatOverlayTests {
    func testChatOverlayContentView_Equality() {
        let view1 = ChatOverlayContentView(
            stage: .baby, isLLMAvailable: true, currentSpeech: nil, isThinking: false, onSend: { _ in }, onClose: {}
        )
        let view2 = ChatOverlayContentView(
            stage: .baby, isLLMAvailable: true, currentSpeech: nil, isThinking: false, onSend: { _ in }, onClose: {}
        )
        XCTAssertTrue(view1 == view2)

        let view3 = ChatOverlayContentView(
            stage: .child, isLLMAvailable: true, currentSpeech: nil, isThinking: false, onSend: { _ in }, onClose: {}
        )
        XCTAssertFalse(view1 == view3)
    }
}
