import XCTest
import SwiftUI
@testable import PixelPet

final class EvolutionOverlayTests: XCTestCase {

    func testEvolutionContentView_Equatable() {
        let view1 = EvolutionContentView(
            oldStage: .baby,
            newStage: .child,
            onComplete: {}
        )

        let view2 = EvolutionContentView(
            oldStage: .baby,
            newStage: .child,
            onComplete: { print("complete") }
        )

        XCTAssertTrue(view1 == view2, "EvolutionContentView instances with same state should be equal regardless of closures")

        let view3 = EvolutionContentView(
            oldStage: .baby,
            newStage: .adult,
            onComplete: {}
        )

        XCTAssertFalse(view1 == view3, "Different newStage should not be equal")
    }
}
