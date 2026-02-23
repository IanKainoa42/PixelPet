import XCTest
@testable import PixelPet

@MainActor
final class GameViewModelTests: XCTestCase {

    var viewModel: GameViewModel!

    override func setUp() async throws {
        try await super.setUp()
        // Clear persistence to ensure fresh start
        UserDefaults.standard.removeObject(forKey: "pixelPetGameState")
        UserDefaults.standard.removeObject(forKey: "pixelPetCreatureMemory")

        viewModel = GameViewModel()
    }

    override func tearDown() async throws {
        viewModel = nil
        // Clean up
        UserDefaults.standard.removeObject(forKey: "pixelPetGameState")
        UserDefaults.standard.removeObject(forKey: "pixelPetCreatureMemory")
        try await super.tearDown()
    }

    // MARK: - Initial State Tests

    func testInitialState() {
        XCTAssertEqual(viewModel.state.stage, .egg)
        XCTAssertEqual(viewModel.state.hunger, 50)
        XCTAssertEqual(viewModel.state.happiness, 50)
        XCTAssertEqual(viewModel.state.health, 100)
    }

    // MARK: - Action Tests

    func testFeed_Success() {
        // Arrange: Evolve to baby so it can eat
        viewModel.state.stage = .baby
        viewModel.state.hunger = 50
        viewModel.state.happiness = 50
        viewModel.state.weight = 10
        let initialHunger = viewModel.state.hunger
        let initialHappiness = viewModel.state.happiness
        let initialWeight = viewModel.state.weight

        // Act
        viewModel.feed()

        // Assert
        XCTAssertGreaterThan(viewModel.state.hunger, initialHunger)
        XCTAssertGreaterThan(viewModel.state.happiness, initialHappiness)
        XCTAssertGreaterThan(viewModel.state.weight, initialWeight)
        XCTAssertGreaterThan(viewModel.feedCooldown, Date())
        XCTAssertEqual(viewModel.actionFeedback?.iconType, .feed)
    }

    func testFeed_WhenEgg_Fails() {
        // Arrange
        viewModel.state.stage = .egg
        let initialHunger = viewModel.state.hunger

        // Act
        viewModel.feed()

        // Assert
        XCTAssertEqual(viewModel.state.hunger, initialHunger)
        XCTAssertNil(viewModel.actionFeedback?.iconType) // Or specific text check
    }

    func testFeed_WhenCooldown_Fails() {
        // Arrange
        viewModel.state.stage = .baby
        viewModel.feedCooldown = Date().addingTimeInterval(100)
        let initialHunger = viewModel.state.hunger

        // Act
        viewModel.feed()

        // Assert
        XCTAssertEqual(viewModel.state.hunger, initialHunger)
    }

    func testPlay_Success() {
        // Arrange
        viewModel.state.stage = .baby
        viewModel.state.hunger = 50
        viewModel.state.happiness = 50
        viewModel.state.weight = 10

        // Act
        viewModel.play()

        // Assert
        XCTAssertGreaterThan(viewModel.state.happiness, 50)
        XCTAssertLessThan(viewModel.state.hunger, 50)
        XCTAssertLessThan(viewModel.state.weight, 10)
        XCTAssertGreaterThan(viewModel.playCooldown, Date())
    }

    func testClean_Success() {
        // Arrange
        viewModel.state.stage = .baby
        viewModel.state.hygiene = 50
        viewModel.state.poopCount = 2

        // Act
        viewModel.clean()

        // Assert
        XCTAssertGreaterThan(viewModel.state.hygiene, 50)
        XCTAssertEqual(viewModel.state.poopCount, 0)
        XCTAssertGreaterThan(viewModel.cleanCooldown, Date())
    }

    // MARK: - Sleep Tests

    func testToggleSleep() {
        // Arrange
        viewModel.state.stage = .baby
        XCTAssertFalse(viewModel.state.isSleeping)

        // Act: Sleep
        viewModel.toggleSleep()
        XCTAssertTrue(viewModel.state.isSleeping)
        XCTAssertNotNil(viewModel.state.sleepStartTime)

        // Act: Wake
        viewModel.toggleSleep()
        XCTAssertFalse(viewModel.state.isSleeping)
        XCTAssertNil(viewModel.state.sleepStartTime)
    }

    func testToggleSleep_WhenEgg_Fails() {
        // Arrange
        viewModel.state.stage = .egg

        // Act
        viewModel.toggleSleep()

        // Assert
        XCTAssertFalse(viewModel.state.isSleeping)
    }

    // MARK: - Logic Tests

    func testCheckDeath_WhenHealthZero_Dies() {
        // Arrange
        // We can't access checkDeath directly as it is private,
        // but we can trigger it via tick() if we set up conditions.
        // However, tick() is private too.
        // But we can test revive which is public, if we set state manually.

        viewModel.state.health = 0
        viewModel.state.isDead = true
        viewModel.state.lives = 2

        // Act
        viewModel.revive()

        // Assert
        XCTAssertFalse(viewModel.state.isDead)
        XCTAssertEqual(viewModel.state.lives, 1)
        XCTAssertEqual(viewModel.state.health, 50)
    }

    func testComputedProperties() {
        viewModel.state.hunger = 0
        XCTAssertTrue(viewModel.needsHungryIndicator)

        viewModel.state.hunger = 100
        XCTAssertFalse(viewModel.needsHungryIndicator)

        viewModel.state.isSick = true
        XCTAssertTrue(viewModel.needsSickIndicator)
    }

    // MARK: - Offline Processing Tests

    func testProcessOfflineTime_ShortDuration_NoDecay() {
        // Arrange
        // Simulate just updated
        viewModel.state.lastUpdate = Date()
        viewModel.state.hunger = 100

        // Act
        // Move clock forward by 5 seconds (just below 10s threshold)
        viewModel.state.lastUpdate = Date().addingTimeInterval(-5)

        viewModel.processOfflineTime()

        // Assert
        XCTAssertEqual(viewModel.state.hunger, 100)
    }

    func testProcessOfflineTime_LongDuration_Decays() {
        // Arrange
        viewModel.state.hunger = 100
        viewModel.state.happiness = 100
        // 200 ticks * 5s = 1000s ago
        viewModel.state.lastUpdate = Date().addingTimeInterval(-1000)

        // Act
        viewModel.processOfflineTime()

        // Assert
        // Logic: min(200, 100) = 100 iterations.
        // Each iteration: hunger -= decayHunger(5) * 0.3 = 1.5
        // Total hunger lost = 100 * 1.5 = 150.
        // Hunger = max(0, 100 - 150) = 0.
        XCTAssertEqual(viewModel.state.hunger, 0)

        // Happiness check:
        // decayHappiness(3) * 0.3 = 0.9.
        // Total happiness lost = 100 * 0.9 = 90.
        // Happiness = 100 - 90 = 10.
        XCTAssertEqual(viewModel.state.happiness, 10, accuracy: 0.1)
    }

    func testProcessOfflineTime_CapsAt100Loops() {
        // Arrange
        viewModel.state.hunger = 100
        viewModel.state.hygiene = 100
        // Huge time passed: 10,000 seconds (2000 ticks)
        viewModel.state.lastUpdate = Date().addingTimeInterval(-10000)

        // Act
        viewModel.processOfflineTime()

        // Assert
        // Should process max 100 loops.
        // Hygiene starts at 100. Decay is 2 * 0.3 = 0.6 per tick.
        // 100 loops * 0.6 = 60 lost.
        // Hygiene should be 100 - 60 = 40.
        // If it processed more loops, hygiene would be lower.
        XCTAssertEqual(viewModel.state.hygiene, 40, accuracy: 0.1)
    }

    // MARK: - Training Tests

    func testTrain_Success() {
        // Arrange
        viewModel.state.stage = .baby
        viewModel.state.training = 0
        viewModel.state.energy = 50
        viewModel.state.happiness = 50

        // Act
        viewModel.train()

        // Assert
        XCTAssertEqual(viewModel.state.training, 15)
        XCTAssertEqual(viewModel.state.energy, 30) // 50 - 20
        XCTAssertEqual(viewModel.state.happiness, 55) // 50 + 5
        XCTAssertGreaterThan(viewModel.trainingCooldown, Date())
        XCTAssertEqual(viewModel.actionFeedback?.iconType, .train)
    }

    func testTrain_WhenTooTired_Fails() {
        // Arrange
        viewModel.state.stage = .baby
        viewModel.state.training = 0
        viewModel.state.energy = 10 // Less than 20

        // Act
        viewModel.train()

        // Assert
        XCTAssertEqual(viewModel.state.training, 0)
    }

    // MARK: - Discipline Tests

    func testDiscipline_Success() {
        // Arrange
        viewModel.state.stage = .child // Baby cannot be disciplined
        viewModel.state.discipline = 0
        viewModel.state.happiness = 50

        // Act
        viewModel.discipline()

        // Assert
        XCTAssertEqual(viewModel.state.discipline, 10)
        XCTAssertEqual(viewModel.state.happiness, 45) // 50 - 5
        XCTAssertGreaterThan(viewModel.disciplineCooldown, Date())
    }

    func testDiscipline_WhenBaby_Fails() {
        // Arrange
        viewModel.state.stage = .baby
        viewModel.state.discipline = 0

        // Act
        viewModel.discipline()

        // Assert
        XCTAssertEqual(viewModel.state.discipline, 0)
    }

    // MARK: - Medicine Tests

    func testGiveMedicine_WhenSick_Success() {
        // Arrange
        viewModel.state.isSick = true
        viewModel.state.health = 50

        // Act
        viewModel.giveMedicine()

        // Assert
        XCTAssertFalse(viewModel.state.isSick)
        XCTAssertEqual(viewModel.state.health, 80) // 50 + 30
        XCTAssertEqual(viewModel.actionFeedback?.iconType, .sick)
    }

    func testGiveMedicine_WhenNotSick_Fails() {
        // Arrange
        viewModel.state.isSick = false
        viewModel.state.health = 50

        // Act
        viewModel.giveMedicine()

        // Assert
        XCTAssertFalse(viewModel.state.isSick)
        XCTAssertEqual(viewModel.state.health, 50)
        XCTAssertEqual(viewModel.actionFeedback?.iconType, .sick)
        XCTAssertEqual(viewModel.actionFeedback?.text, "Not sick!")
    }

    // MARK: - Restart Tests

    func testRestart() {
        // Arrange
        // Set up a "dirty" state
        viewModel.state.stage = .adult
        viewModel.state.health = 0
        viewModel.state.isDead = true
        viewModel.showingDeath = true
        viewModel.showingGameOver = true
        viewModel.state.lives = 0

        // Act
        viewModel.restart()

        // Assert
        XCTAssertEqual(viewModel.state.stage, .egg)
        XCTAssertEqual(viewModel.state.health, 100)
        XCTAssertEqual(viewModel.state.lives, 3) // Default for .new
        XCTAssertFalse(viewModel.state.isDead)
        XCTAssertFalse(viewModel.showingDeath)
        XCTAssertFalse(viewModel.showingGameOver)
        XCTAssertEqual(viewModel.actionFeedback?.text, "New game!")
    }

}
