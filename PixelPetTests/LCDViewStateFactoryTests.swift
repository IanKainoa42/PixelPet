import XCTest
@testable import PixelPet

@MainActor
final class LCDViewStateFactoryTests: XCTestCase {

    var viewModel: GameViewModel!

    override func setUp() async throws {
        try await super.setUp()
        // Clear persistence
        UserDefaults.standard.removeObject(forKey: "pixelPetGameState")
        UserDefaults.standard.removeObject(forKey: "pixelPetCreatureMemory")

        viewModel = GameViewModel()
    }

    override func tearDown() async throws {
        viewModel = nil
        UserDefaults.standard.removeObject(forKey: "pixelPetGameState")
        UserDefaults.standard.removeObject(forKey: "pixelPetCreatureMemory")
        try await super.tearDown()
    }

    func testMapping_DefaultState() {
        // Arrange
        // Default state: egg, 50/50/50, not sick/dead/sleeping

        // Act
        let state = LCDViewState(viewModel: viewModel)

        // Assert
        XCTAssertEqual(state.stats.lives, 3)
        XCTAssertEqual(state.stats.energy, 50)
        XCTAssertEqual(state.stats.training, 0)
        XCTAssertEqual(state.stats.health, 100)

        XCTAssertEqual(state.hunger, 50)
        XCTAssertEqual(state.hygiene, 50)

        XCTAssertEqual(state.creature.stage, .egg)
        XCTAssertFalse(state.creature.isSleeping)
        XCTAssertFalse(state.creature.isDead)
        XCTAssertFalse(state.creature.isSick)

        // Indicators check
        XCTAssertFalse(state.indicators.needsHungryIndicator)
        XCTAssertFalse(state.indicators.needsDirtyIndicator)
        XCTAssertFalse(state.indicators.needsSleepyIndicator)
        XCTAssertFalse(state.indicators.needsSickIndicator)

        XCTAssertNil(state.actionFeedback)
        XCTAssertFalse(state.showingChat)
    }

    func testMapping_LowStats_Indicators() {
        // Arrange
        viewModel.state.hunger = 0 // Hungry
        viewModel.state.hygiene = 0 // Dirty
        viewModel.state.energy = 0 // Sleepy/Tired
        viewModel.state.isSick = true // Sick

        // Act
        let state = LCDViewState(viewModel: viewModel)

        // Assert
        XCTAssertTrue(state.indicators.needsHungryIndicator)
        XCTAssertTrue(state.indicators.needsDirtyIndicator)
        XCTAssertTrue(state.indicators.needsSickIndicator)
        // Note: needsSleepyIndicator relies on `!isSleeping && energy < 40`
        // In default GameViewModel logic, needsSleepyIndicator is based on energy < 40
        XCTAssertTrue(state.indicators.needsSleepyIndicator)
    }

    func testMapping_Sleeping() {
        // Arrange
        viewModel.state.isSleeping = true

        // Act
        let state = LCDViewState(viewModel: viewModel)

        // Assert
        XCTAssertTrue(state.creature.isSleeping)
        // If sleeping, sleepy indicator might be false (depending on implementation: `!state.isSleeping && state.energy < 40`)
        XCTAssertFalse(state.indicators.needsSleepyIndicator)
    }

    func testMapping_ActionFeedback() {
        // Arrange
        // We can't set actionFeedback directly as it's published and private-ish setter logic?
        // Wait, actionFeedback property in ViewModel is @Published var actionFeedback: ActionFeedback?
        // It is accessible.
        viewModel.actionFeedback = GameViewModel.ActionFeedback(iconType: .feed, text: "Yummy")

        // Act
        let state = LCDViewState(viewModel: viewModel)

        // Assert
        XCTAssertNotNil(state.actionFeedback)
        XCTAssertEqual(state.actionFeedback?.iconType, .feed)
        XCTAssertEqual(state.actionFeedback?.text, "Yummy")
    }

    func testMapping_Chat() {
        // Arrange
        viewModel.showingChat = true
        viewModel.creatureAI.currentSpeech = "Hello"

        // Act
        let state = LCDViewState(viewModel: viewModel)

        // Assert
        XCTAssertTrue(state.showingChat)
        XCTAssertEqual(state.creature.speech, "Hello")
    }
}
