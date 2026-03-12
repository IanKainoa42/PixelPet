import XCTest
@testable import PixelPet

final class EvolutionOverlayTests: XCTestCase {

    // Test basic Equatable conformance for EvolutionContentView
    func testEvolutionContentView_Equatable() {
        let view1 = EvolutionContentView(oldStage: .baby, newStage: .child, onComplete: {})
        let view2 = EvolutionContentView(oldStage: .baby, newStage: .child, onComplete: {})

        let view3 = EvolutionContentView(oldStage: .baby, newStage: .teen, onComplete: {})
        let view4 = EvolutionContentView(oldStage: .egg, newStage: .baby, onComplete: {})

        XCTAssertEqual(view1, view2)
        XCTAssertNotEqual(view1, view3)
        XCTAssertNotEqual(view1, view4)
    }
}
