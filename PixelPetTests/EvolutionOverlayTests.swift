import XCTest
import SwiftUI
@testable import PixelPet

final class EvolutionOverlayTests: XCTestCase {

    func testEvolutionOverlay_Initialization() {
        let oldStage = EvolutionStage.baby
        let newStage = EvolutionStage.child

        let view = EvolutionOverlay(oldStage: oldStage, newStage: newStage)

        XCTAssertEqual(view.oldStage, oldStage, "EvolutionOverlay should store oldStage correctly")
        XCTAssertEqual(view.newStage, newStage, "EvolutionOverlay should store newStage correctly")
    }
}
