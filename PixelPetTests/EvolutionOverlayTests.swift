import XCTest
import SwiftUI
@testable import PixelPet

final class EvolutionOverlayTests: XCTestCase {
    func testEvolutionContentView_Equality() {
        let view1 = EvolutionContentView(oldStage: .egg, newStage: .baby, onContinue: {})
        let view2 = EvolutionContentView(oldStage: .egg, newStage: .baby, onContinue: {})
        XCTAssertTrue(view1 == view2)

        let view3 = EvolutionContentView(oldStage: .baby, newStage: .child, onContinue: {})
        XCTAssertFalse(view1 == view3)
    }
}
