import XCTest
import SwiftUI
@testable import PixelPet

final class ContentViewTests: XCTestCase {
    @MainActor
    func testContentView_Initialization() {
        let view = ContentView()
        XCTAssertNotNil(view)
    }
}
