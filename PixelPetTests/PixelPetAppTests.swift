import XCTest
import SwiftUI
@testable import PixelPet

final class PixelPetAppTests: XCTestCase {
    @MainActor
    func testPixelPetApp_Initialization() {
        let app = PixelPetApp()
        XCTAssertNotNil(app)
    }
}
