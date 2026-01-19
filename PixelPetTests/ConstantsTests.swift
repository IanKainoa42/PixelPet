import XCTest
@testable import PixelPet

final class ConstantsTests: XCTestCase {

    // MARK: - Game Timing Tests

    func testGameTiming_IntervalsArePositive() {
        XCTAssertGreaterThan(AppTheme.GameTiming.tickInterval, 0)
        XCTAssertGreaterThan(AppTheme.GameTiming.autoSaveInterval, 0)
    }

    func testGameTiming_DecayRatesAreReasonable() {
        // Hunger decay should be positive
        XCTAssertGreaterThan(AppTheme.GameTiming.decayHunger, 0)
        // Happiness decay should be positive
        XCTAssertGreaterThan(AppTheme.GameTiming.decayHappiness, 0)

        // Auto-save should be less frequent than tick
        XCTAssertGreaterThan(AppTheme.GameTiming.autoSaveInterval, AppTheme.GameTiming.tickInterval)
    }

    // MARK: - Cooldown Tests

    func testCooldowns_ArePositive() {
        XCTAssertGreaterThan(AppTheme.Cooldowns.feed, 0)
        XCTAssertGreaterThan(AppTheme.Cooldowns.play, 0)
        XCTAssertGreaterThan(AppTheme.Cooldowns.clean, 0)
        XCTAssertGreaterThan(AppTheme.Cooldowns.discipline, 0)
        XCTAssertGreaterThan(AppTheme.Cooldowns.training, 0)
        XCTAssertGreaterThan(AppTheme.Cooldowns.medicine, 0)
    }

    func testCooldowns_Ordering() {
        // Medicine should take longer than feeding
        XCTAssertGreaterThan(AppTheme.Cooldowns.medicine, AppTheme.Cooldowns.feed)

        // Discipline should be substantial
        XCTAssertGreaterThan(AppTheme.Cooldowns.discipline, AppTheme.Cooldowns.feed)
    }

    // MARK: - LLM Configuration Tests

    func testLLMConfig_Defaults() {
        XCTAssertFalse(LLMConfig.baseURL.isEmpty)
        XCTAssertFalse(LLMConfig.model.isEmpty)

        // Max tokens should be reasonable for game responses
        XCTAssertGreaterThan(LLMConfig.maxTokens, 10)
        XCTAssertLessThan(LLMConfig.maxTokens, 1000) // Shouldn't be too huge for performance

        // Temperature should be within 0-1 range usually, or slightly higher for creativity
        XCTAssertGreaterThanOrEqual(LLMConfig.temperature, 0.0)
        XCTAssertLessThanOrEqual(LLMConfig.temperature, 2.0)
    }

    // MARK: - Sizing Tests

    func testSizing_DeviceMaxWidth() {
        XCTAssertGreaterThan(AppTheme.Sizing.deviceMaxWidth, 300)
    }
}
