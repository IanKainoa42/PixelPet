import XCTest
@testable import PixelPet
import SwiftUI

final class ProgressBarViewTests: XCTestCase {

    // MARK: - ProgressBarView Equatable Tests

    func testProgressBarView_Equality() {
        // Same values, same segments
        let view1 = ProgressBarView(iconType: .hunger, value: 75)
        let view2 = ProgressBarView(iconType: .hunger, value: 75)
        XCTAssertEqual(view1, view2)

        // Different icon type
        let view3 = ProgressBarView(iconType: .sleep, value: 75)
        XCTAssertNotEqual(view1, view3)

        // Different segments
        let view4 = ProgressBarView(iconType: .hunger, value: 75, segments: 20)
        XCTAssertNotEqual(view1, view4)
    }

    func testProgressBarView_VisualEquality() {
        // Segments: 10
        // Thresholds: 10, 20, 30, ..., 100

        // Value 75: 7 segments filled (thresholds 10..70 passed)
        // Value 74: 7 segments filled (thresholds 10..70 passed)
        // Value 71: 7 segments filled (thresholds 10..70 passed)
        // Value 70: 7 segments filled (thresholds 10..70 passed)
        // Value 69: 6 segments filled (threshold 70 not passed)

        let baseView = ProgressBarView(iconType: .hunger, value: 75) // 7 segments filled

        let sameVisual = ProgressBarView(iconType: .hunger, value: 71) // 7 segments filled
        XCTAssertEqual(baseView, sameVisual, "Should be equal if filled segments count is the same")

        let differentVisual = ProgressBarView(iconType: .hunger, value: 69) // 6 segments filled
        XCTAssertNotEqual(baseView, differentVisual, "Should not be equal if filled segments count differs")

        // Edge case: exactly on threshold
        let thresholdView = ProgressBarView(iconType: .hunger, value: 70) // 7 segments filled (70 >= 70 is True)
        XCTAssertEqual(baseView, thresholdView)

        let belowThresholdView = ProgressBarView(iconType: .hunger, value: 69.9) // 6 segments filled (69.9 >= 70 is False)
        XCTAssertNotEqual(baseView, belowThresholdView)
    }

    func testProgressBarView_SegmentsLogic() {
        // 5 segments
        // Thresholds: 20, 40, 60, 80, 100

        let view5 = ProgressBarView(iconType: .clean, value: 50, segments: 5) // 2 segments filled (20, 40 passed)
        let view6 = ProgressBarView(iconType: .clean, value: 59, segments: 5) // 2 segments filled

        XCTAssertEqual(view5, view6)

        let view7 = ProgressBarView(iconType: .clean, value: 60, segments: 5) // 3 segments filled (60 passed)
        XCTAssertNotEqual(view5, view7)
    }
}
