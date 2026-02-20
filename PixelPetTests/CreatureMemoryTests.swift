import XCTest
@testable import PixelPet

final class CreatureMemoryTests: XCTestCase {

    var memory: CreatureMemory!

    override func setUp() {
        super.setUp()
        memory = CreatureMemory()
    }

    override func tearDown() {
        memory = nil
        super.tearDown()
    }

    // MARK: - Learning Tests

    func testLearnWord_Sanitization() {
        memory.learnWord("  Apple  ")
        XCTAssertTrue(memory.learnedWords.contains("apple"))
        XCTAssertEqual(memory.learnedWords.count, 1)
    }

    func testLearnWord_Duplicates() {
        memory.learnWord("apple")
        memory.learnWord("Apple")
        XCTAssertEqual(memory.learnedWords.count, 1)
        XCTAssertEqual(memory.learnedWords.first, "apple")
    }

    func testLearnWord_MinLength() {
        memory.learnWord("a")
        XCTAssertTrue(memory.learnedWords.isEmpty)

        memory.learnWord("ab")
        XCTAssertTrue(memory.learnedWords.contains("ab"))
    }

    func testLearnWord_Limit() {
        for i in 0..<55 {
            memory.learnWord("word\(i)")
        }
        XCTAssertEqual(memory.learnedWords.count, 50)
        XCTAssertFalse(memory.learnedWords.contains("word0")) // Should have been removed
        XCTAssertTrue(memory.learnedWords.contains("word54"))
    }

    // MARK: - Event Tests

    func testRecordEvent_PriorityQueue() {
        // Add 25 events with low importance
        for i in 0..<25 {
            memory.recordEvent("Low \(i)", importance: 1)
        }

        // Add 5 high importance events
        for i in 0..<5 {
            memory.recordEvent("High \(i)", importance: 5)
        }

        // Limit is 20
        XCTAssertEqual(memory.importantEvents.count, 20)

        // All high importance events should be present
        let highCount = memory.importantEvents.filter { $0.importance == 5 }.count
        XCTAssertEqual(highCount, 5)

        // The rest (15) should be low importance
        let lowCount = memory.importantEvents.filter { $0.importance == 1 }.count
        XCTAssertEqual(lowCount, 15)
    }

    // MARK: - Formatting Tests

    func testFormattedMemories_Empty() {
        XCTAssertEqual(memory.formattedMemories(), "")
    }

    func testFormattedMemories_Full() {
        memory.ownerName = "Jules"
        memory.creatureName = "Pixel"
        memory.setFavorite("Pizza", category: "Food")
        memory.recordEvent("Born", importance: 5)

        let output = memory.formattedMemories()

        XCTAssertTrue(output.contains("Owner's name: Jules"))
        XCTAssertTrue(output.contains("My name: Pixel"))
        XCTAssertTrue(output.contains("Favorites:"))
        XCTAssertTrue(output.contains("Food: Pizza"))
        XCTAssertTrue(output.contains("Important memories: Born"))
    }

    func testFormattedMemories_EventLimit() {
        // formattedMemories only takes top 5
        for i in 0..<10 {
            memory.recordEvent("Event \(i)", importance: 5)
        }

        let output = memory.formattedMemories()

        // Should contain only 5 events
        let components = output.components(separatedBy: "; ")
        // First part "Important memories: Event X", others "Event Y"
        // Let's count occurrences of "Event"
        let count = output.components(separatedBy: "Event").count - 1
        XCTAssertEqual(count, 5)
    }

    // MARK: - Conversation Context Tests

    func testRecentContext_Empty() {
        XCTAssertEqual(memory.recentContext(), "")
    }

    func testRecentContext_Formatting() {
        memory.recordConversation(user: "Hi", creature: "Hello")

        let output = memory.recentContext()
        let expected = """
        Recent conversation:
        User: Hi
        Me: Hello
        """
        XCTAssertEqual(output, expected)
    }

    func testRecentContext_Limit() {
        // recentContext takes suffix(3)
        memory.recordConversation(user: "1", creature: "1")
        memory.recordConversation(user: "2", creature: "2")
        memory.recordConversation(user: "3", creature: "3")
        memory.recordConversation(user: "4", creature: "4")

        let output = memory.recentContext()

        XCTAssertTrue(output.contains("User: 2"))
        XCTAssertTrue(output.contains("User: 3"))
        XCTAssertTrue(output.contains("User: 4"))
        XCTAssertFalse(output.contains("User: 1"))
    }

    func testLearnWord_Punctuation() {
        // Punctuation should be preserved as part of the word
        memory.learnWord("Hello!")
        XCTAssertTrue(memory.learnedWords.contains("hello!"))
        XCTAssertFalse(memory.learnedWords.contains("hello"))
    }

    func testRecordEvent_EqualImportance() {
        // Fill up to 20 events with importance 1
        for i in 0..<20 {
            memory.recordEvent("Event \(i)", importance: 1)
        }
        XCTAssertEqual(memory.importantEvents.count, 20)

        // Add one more with equal importance
        memory.recordEvent("Event New", importance: 1)

        // Should still be 20
        XCTAssertEqual(memory.importantEvents.count, 20)

        // The sort is not guaranteed to be stable, but we verify the count is strictly enforced
    }

    func testFormattedMemories_PartialData() {
        // Only set ownerName
        memory.ownerName = "Owner"

        let output = memory.formattedMemories()

        // Check exact match since no other fields are set
        XCTAssertEqual(output, "Owner's name: Owner")

        // Add creatureName
        memory.creatureName = "Pet"
        let output2 = memory.formattedMemories()
        XCTAssertTrue(output2.contains("Owner's name: Owner"))
        XCTAssertTrue(output2.contains("My name: Pet"))
        XCTAssertFalse(output2.contains("Favorites:"))
        XCTAssertFalse(output2.contains("Important memories:"))
    }
}
