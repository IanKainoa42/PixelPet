import XCTest
import SwiftUI
@testable import PixelPet

final class GameViewTests: XCTestCase {

    // MARK: - View Tests
    // Without ViewInspector, we can at least ensure we can instantiate the view
    // and its environment object
    func testGameView_Initialization() {
        let viewModel = GameViewModel()
        let view = GameView().environmentObject(viewModel)

        // This test ensures the view structure initializes without crashing
        XCTAssertNotNil(view)
    }
}
