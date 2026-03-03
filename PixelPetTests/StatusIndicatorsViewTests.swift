import XCTest
import SwiftUI
@testable import PixelPet

final class StatusIndicatorsViewTests: XCTestCase {

    // MARK: - StatusIndicatorsViewState Tests

    func testStatusIndicatorsViewState_Equality() {
        // Arrange
        let state1 = StatusIndicatorsViewState(
            needsHungryIndicator: true,
            needsSleepyIndicator: false,
            needsDirtyIndicator: true,
            needsSickIndicator: false
        )

        let state2 = StatusIndicatorsViewState(
            needsHungryIndicator: true,
            needsSleepyIndicator: false,
            needsDirtyIndicator: true,
            needsSickIndicator: false
        )

        // Assert
        XCTAssertEqual(state1, state2, "States with identical properties should be equal")
    }

    func testStatusIndicatorsViewState_Inequality() {
        // Arrange
        let state1 = StatusIndicatorsViewState(
            needsHungryIndicator: true,
            needsSleepyIndicator: false,
            needsDirtyIndicator: true,
            needsSickIndicator: false
        )

        let state2 = StatusIndicatorsViewState(
            needsHungryIndicator: false, // Difference here
            needsSleepyIndicator: false,
            needsDirtyIndicator: true,
            needsSickIndicator: false
        )

        // Assert
        XCTAssertNotEqual(state1, state2, "States with different properties should not be equal")
    }

    // MARK: - StatusIndicatorsView Tests

    func testStatusIndicatorsView_Initialization() {
        // Arrange
        let state = StatusIndicatorsViewState(
            needsHungryIndicator: true,
            needsSleepyIndicator: true,
            needsDirtyIndicator: true,
            needsSickIndicator: true
        )

        // Act
        let view = StatusIndicatorsView(state: state)

        // Assert
        XCTAssertEqual(view.state, state, "View should hold the correct state")
    }
}
