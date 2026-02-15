import XCTest
@testable import PixelPet

final class VocabularyFilterPerformanceTests: XCTestCase {

    // MARK: - Filter Performance Tests

    func testFilterPerformance_Child_Short() {
        let input = "Therefore, I am however hungry. Furthermore, I would like some food."
        measure {
            _ = VocabularyFilter.filter(input, for: .child)
        }
    }

    func testFilterPerformance_Child_Long() {
        // Create a long string with many replacements
        let complex = "Therefore however consequently furthermore nevertheless perhaps approximately certainly definitely absolutely unfortunately excellent wonderful fantastic magnificent"
        let input = String(repeating: complex + " ", count: 100)

        measure {
            _ = VocabularyFilter.filter(input, for: .child)
        }
    }

    func testFilterPerformance_Baby_Long() {
        // Create a long string with words needing babification
        let complex = "love hungry little please sorry really water"
        let input = String(repeating: complex + " ", count: 100)

        measure {
            _ = VocabularyFilter.filter(input, for: .baby)
        }
    }

    // MARK: - Babify Performance Tests

    func testBabifyPerformance_Long() {
        // Create a long string with words needing babification
        let complex = "love hungry little please sorry really water"
        let input = String(repeating: complex + " ", count: 100)

        measure {
            _ = VocabularyFilter.babify(input)
        }
    }
}
