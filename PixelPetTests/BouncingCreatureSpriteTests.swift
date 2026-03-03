import XCTest
import SwiftUI
@testable import PixelPet

final class BouncingCreatureSpriteTests: XCTestCase {

    // MARK: - Equatable Conformance Tests

    func testBouncingCreatureSprite_Equality() {
        // Arrange
        let sprite1 = BouncingCreatureSprite(
            stage: .child,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false,
            onChatRequest: { }
        )

        // Use a different closure instance but same visual state
        let sprite2 = BouncingCreatureSprite(
            stage: .child,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false,
            onChatRequest: { print("Different closure") }
        )

        // Assert
        XCTAssertEqual(sprite1, sprite2, "Sprites with same visual state should be equal even if closures differ")
    }

    func testBouncingCreatureSprite_Inequality_Stage() {
        // Arrange
        let sprite1 = BouncingCreatureSprite(
            stage: .child,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false,
            onChatRequest: { }
        )

        let sprite2 = BouncingCreatureSprite(
            stage: .teen, // Different stage
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false,
            onChatRequest: { }
        )

        // Assert
        XCTAssertNotEqual(sprite1, sprite2, "Sprites with different stages should not be equal")
    }

    func testBouncingCreatureSprite_Inequality_Mood() {
        // Arrange
        let sprite1 = BouncingCreatureSprite(
            stage: .child,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false,
            onChatRequest: { }
        )

        let sprite2 = BouncingCreatureSprite(
            stage: .child,
            mood: .sad, // Different mood
            isSleeping: false,
            isDead: false,
            isSick: false,
            onChatRequest: { }
        )

        // Assert
        XCTAssertNotEqual(sprite1, sprite2, "Sprites with different moods should not be equal")
    }

    func testBouncingCreatureSprite_Inequality_IsSleeping() {
        // Arrange
        let sprite1 = BouncingCreatureSprite(
            stage: .child,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false,
            onChatRequest: { }
        )

        let sprite2 = BouncingCreatureSprite(
            stage: .child,
            mood: .happy,
            isSleeping: true, // Different sleeping state
            isDead: false,
            isSick: false,
            onChatRequest: { }
        )

        // Assert
        XCTAssertNotEqual(sprite1, sprite2, "Sprites with different sleeping states should not be equal")
    }

    func testBouncingCreatureSprite_Inequality_IsDead() {
        // Arrange
        let sprite1 = BouncingCreatureSprite(
            stage: .child,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false,
            onChatRequest: { }
        )

        let sprite2 = BouncingCreatureSprite(
            stage: .child,
            mood: .happy,
            isSleeping: false,
            isDead: true, // Different dead state
            isSick: false,
            onChatRequest: { }
        )

        // Assert
        XCTAssertNotEqual(sprite1, sprite2, "Sprites with different dead states should not be equal")
    }

    func testBouncingCreatureSprite_Inequality_IsSick() {
        // Arrange
        let sprite1 = BouncingCreatureSprite(
            stage: .child,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: false,
            onChatRequest: { }
        )

        let sprite2 = BouncingCreatureSprite(
            stage: .child,
            mood: .happy,
            isSleeping: false,
            isDead: false,
            isSick: true, // Different sick state
            onChatRequest: { }
        )

        // Assert
        XCTAssertNotEqual(sprite1, sprite2, "Sprites with different sick states should not be equal")
    }
}
