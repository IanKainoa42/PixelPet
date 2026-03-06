import XCTest
import SwiftUI
@testable import PixelPet

final class GameViewTests: XCTestCase {

    @MainActor
    func testGameView_Initialization() {
        // Instantiate the view to ensure no fatal errors or missing dependencies
        // cause a crash at initialization time.
        let viewModel = GameViewModel()
        let view = GameView()
            .environmentObject(viewModel)

        XCTAssertNotNil(view, "GameView should initialize successfully.")
    }
}
