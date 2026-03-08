import XCTest
import SwiftUI
@testable import PixelPet

final class EvolutionOverlayTests: XCTestCase {

    @MainActor
    func testEvolutionOverlay_Init() {
        // Simple initialization test
        let view = EvolutionOverlay(from: .baby, to: .child)
        XCTAssertEqual(view.from, .baby)
        XCTAssertEqual(view.to, .child)
    }
}
