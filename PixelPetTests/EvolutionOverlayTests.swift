import XCTest
@testable import PixelPet

final class EvolutionOverlayTests: XCTestCase {

    func testEvolutionContentViewEquatable() {
        let view1 = EvolutionContentView(oldStage: .egg, newStage: .baby, onComplete: {})
        let view2 = EvolutionContentView(oldStage: .egg, newStage: .baby, onComplete: {})

        let view3 = EvolutionContentView(oldStage: .baby, newStage: .child, onComplete: {})

        XCTAssertEqual(view1, view2)
        XCTAssertNotEqual(view1, view3)
    }

    func testEvolutionContentViewInitialization() {
        let view = EvolutionContentView(oldStage: .egg, newStage: .baby, onComplete: {})
        XCTAssertEqual(view.oldStage, .egg)
        XCTAssertEqual(view.newStage, .baby)
    }
}
