import XCTest
import SwiftUI
@testable import PixelPet

final class StatsOverlayTests: XCTestCase {
    func testStatsOverlayContentView_Equality() {
        let view1 = StatsOverlayContentView(
            stage: .baby, formattedAge: "1d", hunger: 50, happiness: 50, health: 100, hygiene: 50, discipline: 50, weight: 10, lives: 3, creatureName: nil, ownerName: nil, learnedWordsCount: 0, onClose: {}
        )
        let view2 = StatsOverlayContentView(
            stage: .baby, formattedAge: "1d", hunger: 50, happiness: 50, health: 100, hygiene: 50, discipline: 50, weight: 10, lives: 3, creatureName: nil, ownerName: nil, learnedWordsCount: 0, onClose: {}
        )
        XCTAssertTrue(view1 == view2)

        let view3 = StatsOverlayContentView(
            stage: .child, formattedAge: "1d", hunger: 50, happiness: 50, health: 100, hygiene: 50, discipline: 50, weight: 10, lives: 3, creatureName: nil, ownerName: nil, learnedWordsCount: 0, onClose: {}
        )
        XCTAssertFalse(view1 == view3)
    }
}
