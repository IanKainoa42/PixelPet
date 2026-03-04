import XCTest
import SwiftUI
@testable import PixelPet

final class ChatOverlayTests: XCTestCase {

    func testChatOverlay_Initialization() {
        let viewModel = GameViewModel()
        let view = ChatOverlay().environmentObject(viewModel)

        XCTAssertNotNil(view)
    }
}
