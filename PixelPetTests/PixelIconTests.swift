import XCTest
import SwiftUI
@testable import PixelPet

final class PixelIconTests: XCTestCase {

    // MARK: - PixelIcon Initialization Tests

    func testPixelIcon_Initialization() {
        let icon = PixelIcon(type: .feed, size: 24, color: .red)

        XCTAssertEqual(icon.type, .feed)
        XCTAssertEqual(icon.size, 24)
        XCTAssertEqual(icon.color, .red)
    }

    func testPixelIcon_DefaultValues() {
        // Assuming default values from the struct definition: size = 20, color = lcdDark
        let icon = PixelIcon(type: .play)

        XCTAssertEqual(icon.type, .play)
        XCTAssertEqual(icon.size, 20)
        XCTAssertEqual(icon.color, AppTheme.Colors.lcdDark)
    }

    // MARK: - PixelIcon Equality Tests

    func testPixelIcon_Equality() {
        let icon1 = PixelIcon(type: .feed, size: 20, color: .black)
        let icon2 = PixelIcon(type: .feed, size: 20, color: .black)

        // Identical
        XCTAssertEqual(icon1, icon2)

        // Different Type
        let icon3 = PixelIcon(type: .clean, size: 20, color: .black)
        XCTAssertNotEqual(icon1, icon3)

        // Different Size
        let icon4 = PixelIcon(type: .feed, size: 24, color: .black)
        XCTAssertNotEqual(icon1, icon4)

        // Different Color
        let icon5 = PixelIcon(type: .feed, size: 20, color: .red)
        XCTAssertNotEqual(icon1, icon5)
    }

    // MARK: - PixelIconType Tests

    func testPixelIconType_RawValues() {
        // Verify raw values match asset names
        XCTAssertEqual(PixelIconType.feed.rawValue, "icon-feed")
        XCTAssertEqual(PixelIconType.play.rawValue, "icon-play")
        XCTAssertEqual(PixelIconType.clean.rawValue, "icon-clean")
        XCTAssertEqual(PixelIconType.sleep.rawValue, "icon-sleep")
        XCTAssertEqual(PixelIconType.wake.rawValue, "icon-wake")
        XCTAssertEqual(PixelIconType.train.rawValue, "icon-train")
        XCTAssertEqual(PixelIconType.hunger.rawValue, "icon-hunger")
        XCTAssertEqual(PixelIconType.health.rawValue, "icon-health")
        XCTAssertEqual(PixelIconType.menu.rawValue, "icon-menu")
        XCTAssertEqual(PixelIconType.info.rawValue, "icon-info")
        XCTAssertEqual(PixelIconType.dirty.rawValue, "icon-dirty")
        XCTAssertEqual(PixelIconType.sick.rawValue, "icon-sick")
        XCTAssertEqual(PixelIconType.timer.rawValue, "icon-timer")
        XCTAssertEqual(PixelIconType.chat.rawValue, "icon-chat")
    }

    func testPixelIconType_AllCases() {
        // Ensure all cases are iterable
        let allCases = PixelIconType.allCases
        XCTAssertEqual(allCases.count, 14) // Should match the number of cases

        XCTAssertTrue(allCases.contains(.feed))
        XCTAssertTrue(allCases.contains(.play))
        XCTAssertTrue(allCases.contains(.clean))
        XCTAssertTrue(allCases.contains(.sleep))
        XCTAssertTrue(allCases.contains(.wake))
        XCTAssertTrue(allCases.contains(.train))
        XCTAssertTrue(allCases.contains(.hunger))
        XCTAssertTrue(allCases.contains(.health))
        XCTAssertTrue(allCases.contains(.menu))
        XCTAssertTrue(allCases.contains(.info))
        XCTAssertTrue(allCases.contains(.dirty))
        XCTAssertTrue(allCases.contains(.sick))
        XCTAssertTrue(allCases.contains(.timer))
        XCTAssertTrue(allCases.contains(.chat))
    }
}
