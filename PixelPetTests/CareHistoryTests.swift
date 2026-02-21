import XCTest
@testable import PixelPet

final class CareHistoryTests: XCTestCase {

    var careHistory: CareHistory!

    override func setUp() {
        super.setUp()
        careHistory = CareHistory()
    }

    override func tearDown() {
        careHistory = nil
        super.tearDown()
    }

    // MARK: - Stats Recording Tests

    func testRecordStats() {
        // Initial state
        XCTAssertEqual(careHistory.happinessSum, 0)
        XCTAssertEqual(careHistory.hungerSum, 0)
        XCTAssertEqual(careHistory.checkCount, 0)

        // Record one check
        careHistory.recordStats(happiness: 80, hunger: 90)
        XCTAssertEqual(careHistory.happinessSum, 80)
        XCTAssertEqual(careHistory.hungerSum, 90)
        XCTAssertEqual(careHistory.checkCount, 1)
        XCTAssertEqual(careHistory.mistakes, 0)

        // Record another check
        careHistory.recordStats(happiness: 70, hunger: 60)
        XCTAssertEqual(careHistory.happinessSum, 150)
        XCTAssertEqual(careHistory.hungerSum, 150)
        XCTAssertEqual(careHistory.checkCount, 2)
    }

    func testRecordStats_Mistake() {
        // Record stats that should trigger a mistake (low happiness)
        careHistory.recordStats(happiness: 10, hunger: 50)
        XCTAssertEqual(careHistory.mistakes, 1)

        // Record stats that should trigger a mistake (low hunger)
        careHistory.recordStats(happiness: 50, hunger: 10)
        XCTAssertEqual(careHistory.mistakes, 2)

        // Record stats that should trigger a mistake (both low)
        careHistory.recordStats(happiness: 10, hunger: 10)
        XCTAssertEqual(careHistory.mistakes, 3)
    }

    // MARK: - Action Recording Tests

    func testActionRecording() {
        careHistory.recordFeeding()
        XCTAssertEqual(careHistory.totalFeedings, 1)

        careHistory.recordPlay()
        XCTAssertEqual(careHistory.totalPlaytime, 1)

        careHistory.recordCleaning()
        XCTAssertEqual(careHistory.totalCleanings, 1)

        careHistory.recordDiscipline()
        XCTAssertEqual(careHistory.disciplineActions, 1)

        careHistory.recordTraining()
        XCTAssertEqual(careHistory.totalTrainings, 1)

        careHistory.recordLove()
        XCTAssertEqual(careHistory.timesLoved, 1)
    }

    func testRecordNeglect() {
        careHistory.recordNeglect()
        XCTAssertEqual(careHistory.timesNeglected, 1)
        XCTAssertEqual(careHistory.mistakes, 1)

        careHistory.recordNeglect()
        XCTAssertEqual(careHistory.timesNeglected, 2)
        XCTAssertEqual(careHistory.mistakes, 2)
    }

    // MARK: - Computed Properties Tests

    func testAverageStats() {
        // No checks yet (Division by zero check)
        XCTAssertEqual(careHistory.checkCount, 0)
        XCTAssertEqual(careHistory.averageHappiness, 50) // Default fallback
        XCTAssertEqual(careHistory.averageHunger, 50) // Default fallback

        // One check
        careHistory.recordStats(happiness: 100, hunger: 100)
        XCTAssertEqual(careHistory.averageHappiness, 100)
        XCTAssertEqual(careHistory.averageHunger, 100)

        // Two checks
        careHistory.recordStats(happiness: 0, hunger: 0)
        XCTAssertEqual(careHistory.averageHappiness, 50)
        XCTAssertEqual(careHistory.averageHunger, 50)
    }

    func testAverageStats_Precision() {
        // Test precision with non-integer averages
        // 100 + 0 + 0 = 100. Count = 3. Avg = 33.333...
        careHistory.recordStats(happiness: 100, hunger: 100)
        careHistory.recordStats(happiness: 0, hunger: 0)
        careHistory.recordStats(happiness: 0, hunger: 0)

        XCTAssertEqual(careHistory.checkCount, 3)
        XCTAssertEqual(careHistory.averageHappiness, 100.0/3.0, accuracy: 0.0001)
        XCTAssertEqual(careHistory.averageHunger, 100.0/3.0, accuracy: 0.0001)
    }

    // MARK: - Care Quality Tests

    func testCareQuality_Excellent() {
        // Mistakes < 5 and Average Happiness > 70
        careHistory.recordStats(happiness: 80, hunger: 80)
        // Ensure no mistakes
        XCTAssertEqual(careHistory.mistakes, 0)
        XCTAssertGreaterThan(careHistory.averageHappiness, 70)

        XCTAssertEqual(careHistory.careQuality, .excellent)
    }

    func testCareQuality_Good() {
        // Case 1: Mistakes < 15, Average Happiness > 50, but Happiness <= 70
        careHistory.recordStats(happiness: 60, hunger: 60)
        XCTAssertEqual(careHistory.mistakes, 0)
        XCTAssertGreaterThan(careHistory.averageHappiness, 50)
        XCTAssertLessThanOrEqual(careHistory.averageHappiness, 70)
        XCTAssertEqual(careHistory.careQuality, .good)

        // Case 2: Mistakes >= 5, Mistakes < 15, Average Happiness > 70
        // Need to accumulate mistakes without dragging happiness down too much?
        // Or just force mistakes.
        careHistory = CareHistory()
        // Create 5 mistakes via neglect
        for _ in 0..<5 {
            careHistory.recordNeglect()
        }
        // Boost happiness average
        for _ in 0..<100 {
            careHistory.recordStats(happiness: 100, hunger: 100)
        }
        XCTAssertEqual(careHistory.mistakes, 5)
        XCTAssertGreaterThan(careHistory.averageHappiness, 70)

        // Since mistakes >= 5, it cannot be excellent. Should be good if > 50 happiness
        XCTAssertEqual(careHistory.careQuality, .good)
    }

    func testCareQuality_Fair() {
        // Case 1: Mistakes < 25, but happiness <= 50
        careHistory.recordStats(happiness: 40, hunger: 80)
        XCTAssertEqual(careHistory.mistakes, 0)
        XCTAssertLessThanOrEqual(careHistory.averageHappiness, 50)
        XCTAssertEqual(careHistory.careQuality, .fair)

        // Case 2: Mistakes >= 15, Mistakes < 25
        careHistory = CareHistory()
        for _ in 0..<15 {
            careHistory.recordNeglect()
        }
        XCTAssertEqual(careHistory.mistakes, 15)
        // Even with high happiness
        for _ in 0..<100 {
             careHistory.recordStats(happiness: 100, hunger: 100)
        }
        XCTAssertEqual(careHistory.careQuality, .fair)
    }

    func testCareQuality_Poor() {
        // Mistakes >= 25
        for _ in 0..<25 {
            careHistory.recordNeglect()
        }
        XCTAssertEqual(careHistory.mistakes, 25)
        XCTAssertEqual(careHistory.careQuality, .poor)
    }

    func testCareQuality_Boundary() {
        // Boundary: Happiness exactly 70.
        // Excellent requires > 70. So 70 should be Good (if mistakes < 15 and > 50).
        careHistory.recordStats(happiness: 70, hunger: 70)
        XCTAssertEqual(careHistory.averageHappiness, 70)
        XCTAssertEqual(careHistory.mistakes, 0)
        XCTAssertEqual(careHistory.careQuality, .good)

        // Boundary: Happiness exactly 50.
        // Good requires > 50. So 50 should be Fair (if mistakes < 25).
        careHistory = CareHistory()
        careHistory.recordStats(happiness: 50, hunger: 50)
        XCTAssertEqual(careHistory.averageHappiness, 50)
        XCTAssertEqual(careHistory.careQuality, .fair)

        // Boundary: Mistakes exactly 5.
        // Excellent requires < 5. So 5 should be Good (assuming happiness > 50).
        careHistory = CareHistory()
        // 5 mistakes, keep happiness high
        for _ in 0..<5 { careHistory.recordNeglect() } // mistakes=5
        // Boost happiness average back up
        for _ in 0..<100 { careHistory.recordStats(happiness: 100, hunger: 100) }

        XCTAssertEqual(careHistory.mistakes, 5)
        XCTAssertGreaterThan(careHistory.averageHappiness, 70)
        XCTAssertEqual(careHistory.careQuality, .good)

        // Boundary: Mistakes exactly 15.
        // Good requires < 15. So 15 should be Fair.
        careHistory = CareHistory()
        for _ in 0..<15 { careHistory.recordNeglect() }
        for _ in 0..<100 { careHistory.recordStats(happiness: 100, hunger: 100) }

        XCTAssertEqual(careHistory.mistakes, 15)
        XCTAssertEqual(careHistory.careQuality, .fair)

        // Boundary: Mistakes exactly 25.
        // Fair requires < 25. So 25 should be Poor.
        careHistory = CareHistory()
        for _ in 0..<25 { careHistory.recordNeglect() }
        for _ in 0..<100 { careHistory.recordStats(happiness: 100, hunger: 100) }

        XCTAssertEqual(careHistory.mistakes, 25)
        XCTAssertEqual(careHistory.careQuality, .poor)
    }
}
