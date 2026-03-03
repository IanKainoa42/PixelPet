import XCTest
@testable import PixelPet

@MainActor
final class MemoryManagerTests: XCTestCase {

    var memoryManager: MemoryManager!

    override func setUp() async throws {
        try await super.setUp()
        // Clear persistence
        UserDefaults.standard.removeObject(forKey: "pixelPetCreatureMemory")

        memoryManager = MemoryManager()
        // Wait for async load if necessary, though init starts a Task.
        // We might need to yield or wait a bit, or just rely on the fact that
        // loadMemory won't find anything so it stays default.
        // Ideally we should reset it explicitly to be sure.
        await memoryManager.reset()
    }

    override func tearDown() async throws {
        memoryManager = nil
        UserDefaults.standard.removeObject(forKey: "pixelPetCreatureMemory")
        try await super.tearDown()
    }

    // MARK: - Learning Tests

    func testLearnWord() {
        // Act
        memoryManager.learnWord("apple")

        // Assert
        XCTAssertTrue(memoryManager.memory.learnedWords.contains("apple"))
        XCTAssertEqual(memoryManager.memory.learnedWords.count, 1)

        // Act: Duplicate
        memoryManager.learnWord("Apple") // Case insensitive check in code
        XCTAssertEqual(memoryManager.memory.learnedWords.count, 1)

        // Act: New word
        memoryManager.learnWord("banana")
        XCTAssertEqual(memoryManager.memory.learnedWords.count, 2)
        XCTAssertEqual(memoryManager.memory.learnedWords, ["apple", "banana"])
    }

    func testLearnWord_Limit() {
        // Fill with 50 words
        for i in 0..<50 {
            memoryManager.learnWord("word\(i)")
        }
        XCTAssertEqual(memoryManager.memory.learnedWords.count, 50)
        XCTAssertEqual(memoryManager.memory.learnedWords.first, "word0")

        // Add 51st
        memoryManager.learnWord("overflow")

        // Assert
        XCTAssertEqual(memoryManager.memory.learnedWords.count, 50)
        XCTAssertFalse(memoryManager.memory.learnedWords.contains("word0")) // First one removed
        XCTAssertTrue(memoryManager.memory.learnedWords.contains("overflow"))
        XCTAssertEqual(memoryManager.memory.learnedWords.last, "overflow")
    }

    // MARK: - Favorite Tests

    func testSetFavorite() {
        // Initial
        XCTAssertTrue(memoryManager.memory.favorites.isEmpty)

        // Act
        memoryManager.setFavorite("Pizza", category: "food")

        // Assert
        XCTAssertEqual(memoryManager.memory.favorites["food"], "Pizza")

        // Assert Event Recorded
        let eventExists = memoryManager.memory.importantEvents.contains {
            $0.description == "Discovered favorite food: Pizza" && $0.importance == 3
        }
        XCTAssertTrue(eventExists)

        // Act: Update existing category
        memoryManager.setFavorite("Burger", category: "food")
        XCTAssertEqual(memoryManager.memory.favorites["food"], "Burger")

        let updateEventExists = memoryManager.memory.importantEvents.contains {
            $0.description == "Discovered favorite food: Burger"
        }
        XCTAssertTrue(updateEventExists)
    }

    // MARK: - Conversation & Extraction Tests

    func testExtractOwnerName() {
        // Initial
        XCTAssertNil(memoryManager.memory.ownerName)

        // Act
        memoryManager.recordConversation(user: "Hello there", creature: "Hi")
        XCTAssertNil(memoryManager.memory.ownerName)

        // Act: Teach name
        memoryManager.recordConversation(user: "My name is Jules", creature: "Nice to meet you")

        // Assert
        XCTAssertEqual(memoryManager.memory.ownerName, "Jules")

        // Act: Change name
        memoryManager.recordConversation(user: "Call me Bob", creature: "Okay Bob")
        XCTAssertEqual(memoryManager.memory.ownerName, "Bob")
    }

    func testExtractCreatureName() {
        // Initial
        XCTAssertNil(memoryManager.memory.creatureName)

        // Act
        memoryManager.recordConversation(user: "Your name is Rex", creature: "Woof")

        // Assert
        XCTAssertEqual(memoryManager.memory.creatureName, "Rex")

        // Act: Change name
        memoryManager.recordConversation(user: "I'll call you Spot", creature: "Woof")
        XCTAssertEqual(memoryManager.memory.creatureName, "Spot")
    }

    // MARK: - Event Tests

    func testRecordEvent_Priority() {
        // Add 20 low importance events
        for i in 0..<20 {
            memoryManager.recordEvent("Low \(i)", importance: 1)
        }

        XCTAssertEqual(memoryManager.memory.importantEvents.count, 20)

        // Add high importance event
        memoryManager.recordEvent("High Importance", importance: 5)

        // Assert: Should have 20 events, and "High Importance" should be there
        XCTAssertEqual(memoryManager.memory.importantEvents.count, 20)
        XCTAssertTrue(memoryManager.memory.importantEvents.contains(where: { $0.description == "High Importance" }))

        // The one removed should be a low importance one (likely the last one if sort wasn't stable, or first one if not sorted yet...
        // code sorts descending by importance then takes prefix 20.
        // So 1 High (5) and 19 Low (1) should remain.

        let highCount = memoryManager.memory.importantEvents.filter { $0.importance == 5 }.count
        let lowCount = memoryManager.memory.importantEvents.filter { $0.importance == 1 }.count

        XCTAssertEqual(highCount, 1)
        XCTAssertEqual(lowCount, 19)
    }

    // MARK: - Personality Tests

    func testUpdatePersonality() {
        var careHistory = CareHistory()
        // Simulate lots of play
        careHistory.totalPlaytime = 100

        // Initial default
        let initialPlayfulness = memoryManager.memory.personality.playfulness

        // Act
        memoryManager.updatePersonality(from: careHistory)

        // Assert
        XCTAssertGreaterThan(memoryManager.memory.personality.playfulness, initialPlayfulness)
    }

    // MARK: - Edge Case Tests

    func testExtractName_EdgeCases() {
        // Too short name
        memoryManager.recordConversation(user: "My name is A", creature: "Hi")
        XCTAssertNil(memoryManager.memory.ownerName, "Should ignore names shorter than 2 chars")

        // Too long name
        let longName = String(repeating: "A", count: 21)
        memoryManager.recordConversation(user: "My name is \(longName)", creature: "Hi")
        XCTAssertNil(memoryManager.memory.ownerName, "Should ignore names longer than 20 chars")

        // Punctuation handling
        memoryManager.recordConversation(user: "My name is Jules!", creature: "Hi")
        XCTAssertEqual(memoryManager.memory.ownerName, "Jules", "Should strip punctuation")

        // Empty string check (after stripping punctuation)
        // "My name is ." -> "." -> stripped to "" -> ignored.
        // Current name should remain "Jules".
        memoryManager.recordConversation(user: "My name is .", creature: "Hi")
        XCTAssertEqual(memoryManager.memory.ownerName, "Jules", "Should not update to empty name")
    }

    func testExtractName_MultiplePatterns() {
        // "I am [Name]" pattern
        memoryManager.recordConversation(user: "I am Tester", creature: "Hi")
        XCTAssertEqual(memoryManager.memory.ownerName, "Tester")

        // "I'm called [Name]" pattern
        memoryManager.recordConversation(user: "I'm called Bob", creature: "Hi")
        XCTAssertEqual(memoryManager.memory.ownerName, "Bob")
    }

    func testRecordEvolution() {
        // Initial
        XCTAssertTrue(memoryManager.memory.importantEvents.isEmpty)

        // Act
        memoryManager.recordEvolution(from: .egg, to: .baby, saveImmediately: false)

        // Assert
        let eventExists = memoryManager.memory.importantEvents.contains {
            $0.description == "Evolved from Egg to Baby!" && $0.importance == 5
        }
        XCTAssertTrue(eventExists)
        XCTAssertEqual(memoryManager.memory.importantEvents.count, 1)
    }

    func testSetMood() {
        // Initial mood should be default
        XCTAssertEqual(memoryManager.memory.currentMood, "happy")

        // Act
        memoryManager.setMood("sad")

        // Assert
        XCTAssertEqual(memoryManager.memory.currentMood, "sad")
    }
}
