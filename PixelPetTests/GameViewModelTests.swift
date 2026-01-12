import XCTest
@testable import PixelPet

@MainActor
final class GameViewModelTests: XCTestCase {

    var viewModel: GameViewModel!

    override func setUp() async throws {
        // Clear UserDefaults before each test to ensure fresh state
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: "pixelPetGameState")
        defaults.removeObject(forKey: "pixelPetCreatureMemory")

        viewModel = GameViewModel()
        // Wait for async init to potentially finish loading (though it should be empty/default)
        try? await Task.sleep(nanoseconds: 100_000_000)
    }

    override func tearDown() {
        viewModel = nil
    }

    // MARK: - Initialization

    func testInitialization() {
        XCTAssertEqual(viewModel.state.health, 100)
        XCTAssertEqual(viewModel.state.hunger, 100)
        XCTAssertEqual(viewModel.state.happiness, 100)
        XCTAssertEqual(viewModel.state.stage, .egg)
        XCTAssertFalse(viewModel.state.isDead)
    }

    // MARK: - Actions

    func testFeedAction() {
        // Set initial state to allow feeding (needs to be hatched and hungry)
        viewModel.state.stage = .baby
        viewModel.state.hunger = 50
        viewModel.state.weight = 5.0

        let initialHunger = viewModel.state.hunger
        let initialWeight = viewModel.state.weight

        viewModel.feed()

        XCTAssertGreaterThan(viewModel.state.hunger, initialHunger)
        XCTAssertGreaterThan(viewModel.state.weight, initialWeight)
        XCTAssertTrue(viewModel.feedCooldown > Date())
    }

    func testPlayAction() {
        // Set initial state
        viewModel.state.stage = .baby
        viewModel.state.happiness = 50
        viewModel.state.hunger = 50 // Need hunger > 10
        viewModel.state.energy = 50

        let initialHappiness = viewModel.state.happiness
        let initialHunger = viewModel.state.hunger

        viewModel.play()

        XCTAssertGreaterThan(viewModel.state.happiness, initialHappiness)
        XCTAssertLessThan(viewModel.state.hunger, initialHunger)
        XCTAssertTrue(viewModel.playCooldown > Date())
    }

    func testCleanAction() {
        // Cleaning only works if not egg
        viewModel.state.stage = .baby
        viewModel.state.hygiene = 50
        viewModel.state.poopCount = 2

        viewModel.clean()

        XCTAssertGreaterThan(viewModel.state.hygiene, 50)
        XCTAssertEqual(viewModel.state.poopCount, 0)
        XCTAssertTrue(viewModel.cleanCooldown > Date())
    }

    func testToggleSleep() {
        // Cannot sleep as egg
        viewModel.state.stage = .baby
        viewModel.state.isSleeping = false

        viewModel.toggleSleep()
        XCTAssertTrue(viewModel.state.isSleeping)
        XCTAssertNotNil(viewModel.state.sleepStartTime)

        // Toggle back to wake up
        viewModel.toggleSleep()
        XCTAssertFalse(viewModel.state.isSleeping)
        XCTAssertNil(viewModel.state.sleepStartTime)
    }

    // MARK: - Tick / Game Loop

    func testTickDecay() {
        viewModel.state.stage = .baby
        viewModel.state.hunger = 100

        // Run a tick
        viewModel.tick()

        // Should have decayed slightly
        XCTAssertLessThan(viewModel.state.hunger, 100)
    }

    func testTickWhileSleeping() {
        viewModel.state.stage = .baby
        viewModel.state.hunger = 100
        viewModel.state.isSleeping = true

        viewModel.tick()

        // Should NOT decay while sleeping (tick returns early)
        XCTAssertEqual(viewModel.state.hunger, 100)
    }

    // MARK: - Offline Processing (Optimization Check)

    func testProcessOfflineTime() {
        viewModel.state.stage = .baby
        viewModel.state.hunger = 100
        viewModel.state.lastUpdate = Date().addingTimeInterval(-3600) // 1 hour ago

        // This should trigger the batch update optimization
        viewModel.processOfflineTime()

        // Hunger should be significantly reduced
        XCTAssertLessThan(viewModel.state.hunger, 90)
        // Age should have increased by ~3600 seconds
        XCTAssertGreaterThanOrEqual(viewModel.state.age, 3600)
    }

    func testProcessOfflineTimeCap() {
        // Simulate massive time gap (e.g. 1 year)
        viewModel.state.stage = .baby
        viewModel.state.hunger = 100
        viewModel.state.lastUpdate = Date().addingTimeInterval(-31_536_000)

        viewModel.processOfflineTime()

        // Even with huge time gap, hunger shouldn't wrap or go weird (clamped to 0)
        XCTAssertEqual(viewModel.state.hunger, 0)
        // And age should be huge
        XCTAssertGreaterThan(viewModel.state.age, 31_000_000)
    }
}
