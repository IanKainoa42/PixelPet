import XCTest
@testable import PixelPet

final class PersonalityTests: XCTestCase {

    var traits: PersonalityTraits!
    var careHistory: CareHistory!

    override func setUp() {
        super.setUp()
        traits = PersonalityTraits()
        careHistory = CareHistory()
    }

    override func tearDown() {
        traits = nil
        careHistory = nil
        super.tearDown()
    }

    // MARK: - Adjust From Care Tests

    func testAdjustFromCare_HighHappiness() {
        // Initial state
        traits.affection = 0.5

        // Setup high happiness (> 70)
        careHistory.happinessSum = 7100
        careHistory.checkCount = 100 // avg = 71

        // Act
        traits.adjustFromCare(careHistory)

        // Assert
        XCTAssertEqual(traits.affection, 0.6, accuracy: 0.001)
    }

    func testAdjustFromCare_HighPlaytime() {
        // Initial state
        traits.playfulness = 0.5

        // Setup high playtime (> 20)
        careHistory.totalPlaytime = 21

        // Act
        traits.adjustFromCare(careHistory)

        // Assert
        XCTAssertEqual(traits.playfulness, 0.6, accuracy: 0.001)
    }

    func testAdjustFromCare_Neglect() {
        // Initial state
        traits.affection = 0.5
        traits.sass = 0.3

        // Setup neglect (> 10)
        careHistory.timesNeglected = 11

        // Act
        traits.adjustFromCare(careHistory)

        // Assert
        // Neglect decreases affection and increases sass
        XCTAssertEqual(traits.affection, 0.4, accuracy: 0.001)
        XCTAssertEqual(traits.sass, 0.4, accuracy: 0.001)
    }

    func testAdjustFromCare_Discipline() {
        // Initial state
        traits.sass = 0.3

        // Setup discipline (> 15)
        careHistory.disciplineActions = 16

        // Act
        traits.adjustFromCare(careHistory)

        // Assert
        // Discipline decreases sass
        XCTAssertEqual(traits.sass, 0.2, accuracy: 0.001)
    }

    func testAdjustFromCare_Clamping() {
        // Test Max Values
        traits.affection = 1.0
        traits.playfulness = 1.0
        traits.sass = 1.0

        careHistory.happinessSum = 10000
        careHistory.checkCount = 100 // avg 100
        careHistory.totalPlaytime = 100
        careHistory.timesNeglected = 100
        // disciplineActions = 0

        traits.adjustFromCare(careHistory)

        // Happiness bumps affection (capped at 1.0), then neglect lowers it to 0.9
        XCTAssertEqual(traits.affection, 0.9, accuracy: 0.001)
        XCTAssertEqual(traits.playfulness, 1.0, accuracy: 0.001)
        XCTAssertEqual(traits.sass, 1.0, accuracy: 0.001)

        // Test Min Values
        traits.affection = 0.0
        traits.sass = 0.0

        careHistory = CareHistory()
        careHistory.timesNeglected = 11 // Affection -0.1, Sass +0.1
        careHistory.disciplineActions = 16 // Sass -0.1

        traits.adjustFromCare(careHistory)

        // Affection already 0, -0.1 clamped to 0
        XCTAssertEqual(traits.affection, 0.0, accuracy: 0.001)

        // Sass 0 -> +0.1 -> -0.1 -> 0.0
        XCTAssertEqual(traits.sass, 0.0, accuracy: 0.001)
    }

    func testAdjustFromCare_NoChange() {
        // Initial
        traits.affection = 0.5
        traits.playfulness = 0.5
        traits.sass = 0.3

        // Below thresholds
        careHistory.happinessSum = 7000
        careHistory.checkCount = 100 // avg 70 (not > 70)
        careHistory.totalPlaytime = 20 // (not > 20)
        careHistory.timesNeglected = 10 // (not > 10)
        careHistory.disciplineActions = 15 // (not > 15)

        traits.adjustFromCare(careHistory)

        XCTAssertEqual(traits.affection, 0.5, accuracy: 0.001)
        XCTAssertEqual(traits.playfulness, 0.5, accuracy: 0.001)
        XCTAssertEqual(traits.sass, 0.3, accuracy: 0.001)
    }
}
