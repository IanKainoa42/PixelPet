import XCTest
@testable import PixelPet

final class EvolutionTests: XCTestCase {

    // MARK: - CareHistory Tests

    func testCareHistory_Averages() {
        var history = CareHistory()

        // Initial state
        XCTAssertEqual(history.averageHappiness, 50)
        XCTAssertEqual(history.averageHunger, 50)

        // Record some stats
        history.recordStats(happiness: 100, hunger: 100)
        history.recordStats(happiness: 0, hunger: 0)

        // Average should be 50
        XCTAssertEqual(history.averageHappiness, 50)
        XCTAssertEqual(history.averageHunger, 50)
        XCTAssertEqual(history.checkCount, 2)

        // Add more
        history.recordStats(happiness: 100, hunger: 100)
        // Total: 200/3 = 66.66...

        XCTAssertEqual(history.averageHappiness, 200.0/3.0, accuracy: 0.001)
    }

    func testCareHistory_Mistakes() {
        var history = CareHistory()

        // Good stats, no mistake
        history.recordStats(happiness: 50, hunger: 50)
        XCTAssertEqual(history.mistakes, 0)

        // Bad stats, mistake
        history.recordStats(happiness: 10, hunger: 50)
        XCTAssertEqual(history.mistakes, 1)

        history.recordStats(happiness: 50, hunger: 10)
        XCTAssertEqual(history.mistakes, 2)

        // Neglect
        history.recordNeglect()
        XCTAssertEqual(history.mistakes, 3) // Neglect adds 1 to mistakes
        XCTAssertEqual(history.timesNeglected, 1)
    }

    // MARK: - Evolution Stage Tests

    func testEvolution_LinearStages() {
        // Egg -> Baby
        XCTAssertEqual(EvolutionStage.egg.nextStage(careHistory: CareHistory()), .baby)

        // Baby -> Child
        XCTAssertEqual(EvolutionStage.baby.nextStage(careHistory: CareHistory()), .child)

        // Child -> Teen
        XCTAssertEqual(EvolutionStage.child.nextStage(careHistory: CareHistory()), .teen)
    }

    func testEvolution_TeenToAdult_Happy() {
        var history = CareHistory()
        // High happiness, few mistakes
        for _ in 0..<10 {
            history.recordStats(happiness: 80, hunger: 80)
        }
        history.mistakes = 0

        let next = EvolutionStage.teen.nextStage(careHistory: history)
        XCTAssertEqual(next, .adultHappy)
    }

    func testEvolution_TeenToAdult_Strong() {
        var history = CareHistory()
        // High hunger (well fed), lots of discipline, maybe not super happy
        for _ in 0..<10 {
            history.recordStats(happiness: 60, hunger: 90)
        }
        history.mistakes = 0
        history.disciplineActions = 15 // > 10 required

        let next = EvolutionStage.teen.nextStage(careHistory: history)
        XCTAssertEqual(next, .adultStrong)
    }

    func testEvolution_TeenToAdult_Neglected() {
        var history = CareHistory()
        history.mistakes = 20 // > 15 required

        let next = EvolutionStage.teen.nextStage(careHistory: history)
        XCTAssertEqual(next, .adultNeglected)
    }

    func testEvolution_TeenToAdult_Normal() {
        var history = CareHistory()
        // Average stats, some mistakes but not too many
        for _ in 0..<10 {
            history.recordStats(happiness: 50, hunger: 50)
        }
        history.mistakes = 5
        history.disciplineActions = 0

        let next = EvolutionStage.teen.nextStage(careHistory: history)
        XCTAssertEqual(next, .adult)
    }

    func testEvolution_AdultsDoNotEvolve() {
        let history = CareHistory()
        XCTAssertEqual(EvolutionStage.adult.nextStage(careHistory: history), .adult)
        XCTAssertEqual(EvolutionStage.adultHappy.nextStage(careHistory: history), .adultHappy)
        XCTAssertEqual(EvolutionStage.adultStrong.nextStage(careHistory: history), .adultStrong)
        XCTAssertEqual(EvolutionStage.adultNeglected.nextStage(careHistory: history), .adultNeglected)
    }
}
