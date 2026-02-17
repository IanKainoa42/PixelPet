import XCTest
@testable import PixelPet

class MockURLSession: URLSessionProtocol {
    var nextData: Data?
    var nextResponse: URLResponse?
    var nextError: Error?
    var lastRequest: URLRequest?

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        lastRequest = request
        if let error = nextError {
            throw error
        }
        guard let data = nextData, let response = nextResponse else {
            throw URLError(.badServerResponse)
        }
        return (data, response)
    }
}

final class LLMServiceTests: XCTestCase {

    var service: LLMService!
    var mockSession: MockURLSession!

    override func setUp() {
        super.setUp()
        mockSession = MockURLSession()
        service = LLMService(session: mockSession)
    }

    override func tearDown() {
        service = nil
        mockSession = nil
        super.tearDown()
    }

    func testGenerate_Success() async throws {
        // Arrange
        let expectedContent = "Hello from LLM"
        let jsonString = """
        {
            "choices": [
                {
                    "message": {
                        "content": "\(expectedContent)"
                    }
                }
            ]
        }
        """
        mockSession.nextData = jsonString.data(using: .utf8)
        mockSession.nextResponse = HTTPURLResponse(url: URL(string: "http://test.com")!,
                                                 statusCode: 200,
                                                 httpVersion: nil,
                                                 headerFields: nil)

        // Act
        let result = try await service.generate(system: "sys", user: "user")

        // Assert
        XCTAssertEqual(result, expectedContent)
    }

    func testGenerate_RequestParams() async throws {
        // Arrange
        let systemPrompt = "System Prompt"
        let userPrompt = "User Prompt"
        let expectedContent = "Response"
        let jsonString = """
        {
            "choices": [
                {
                    "message": {
                        "content": "\(expectedContent)"
                    }
                }
            ]
        }
        """
        mockSession.nextData = jsonString.data(using: .utf8)
        mockSession.nextResponse = HTTPURLResponse(url: URL(string: "http://test.com")!,
                                                 statusCode: 200,
                                                 httpVersion: nil,
                                                 headerFields: nil)

        // Act
        _ = try await service.generate(system: systemPrompt, user: userPrompt)

        // Assert
        XCTAssertNotNil(mockSession.lastRequest)
        guard let request = mockSession.lastRequest else { return }

        // URL & Method
        // Note: LLMConfig.baseURL is "http://localhost:8000/v1"
        XCTAssertEqual(request.url?.absoluteString, "\(LLMConfig.baseURL)/chat/completions")
        XCTAssertEqual(request.httpMethod, "POST")
        XCTAssertEqual(request.value(forHTTPHeaderField: "Content-Type"), "application/json")

        // Body
        XCTAssertNotNil(request.httpBody)
        guard let bodyData = request.httpBody,
              let json = try? JSONSerialization.jsonObject(with: bodyData) as? [String: Any] else {
            XCTFail("Failed to parse request body")
            return
        }

        // Parameters from LLMConfig
        XCTAssertEqual(json["model"] as? String, LLMConfig.model)
        XCTAssertEqual(json["max_tokens"] as? Int, LLMConfig.maxTokens)
        XCTAssertEqual(json["temperature"] as? Double, LLMConfig.temperature)

        // Messages
        guard let messages = json["messages"] as? [[String: String]] else {
            XCTFail("Messages missing or wrong format")
            return
        }
        XCTAssertEqual(messages.count, 2)
        XCTAssertEqual(messages[0]["role"], "system")
        XCTAssertEqual(messages[0]["content"], systemPrompt)
        XCTAssertEqual(messages[1]["role"], "user")
        XCTAssertEqual(messages[1]["content"], userPrompt)
    }

    func testGenerate_ServerError() async {
        // Arrange
        mockSession.nextData = Data()
        mockSession.nextResponse = HTTPURLResponse(url: URL(string: "http://test.com")!,
                                                 statusCode: 500,
                                                 httpVersion: nil,
                                                 headerFields: nil)

        // Act & Assert
        do {
            _ = try await service.generate(system: "sys", user: "user")
            XCTFail("Should throw error")
        } catch let error as LLMError {
            if case .serverError(let code) = error {
                XCTAssertEqual(code, 500)
            } else {
                XCTFail("Wrong error type")
            }
        } catch {
            XCTFail("Wrong error type")
        }
    }

    func testIsAvailable_Success() async {
        // Arrange
        mockSession.nextData = Data()
        mockSession.nextResponse = HTTPURLResponse(url: URL(string: "http://test.com")!,
                                                 statusCode: 200,
                                                 httpVersion: nil,
                                                 headerFields: nil)

        // Act
        let isAvailable = await service.isAvailable()

        // Assert
        XCTAssertTrue(isAvailable)
    }

    func testIsAvailable_Failure() async {
        // Arrange
        mockSession.nextData = Data()
        mockSession.nextResponse = HTTPURLResponse(url: URL(string: "http://test.com")!,
                                                 statusCode: 404,
                                                 httpVersion: nil,
                                                 headerFields: nil)

        // Act
        let isAvailable = await service.isAvailable()

        // Assert
        XCTAssertFalse(isAvailable)
    }

    func testGenerate_MissingFields() async {
        // Arrange: valid JSON but missing structure
        let jsonString = """
        {
            "choices": []
        }
        """
        mockSession.nextData = jsonString.data(using: .utf8)
        mockSession.nextResponse = HTTPURLResponse(url: URL(string: "http://test.com")!,
                                                 statusCode: 200,
                                                 httpVersion: nil,
                                                 headerFields: nil)

        // Act & Assert
        do {
            _ = try await service.generate(system: "sys", user: "user")
            XCTFail("Should throw error")
        } catch let error as LLMError {
            if case .parseError = error {
                // Success
            } else {
                XCTFail("Wrong error type: \(error)")
            }
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }

    func testGenerate_MalformedJSON() async {
        // Arrange: Invalid JSON
        mockSession.nextData = "Invalid JSON".data(using: .utf8)
        mockSession.nextResponse = HTTPURLResponse(url: URL(string: "http://test.com")!,
                                                 statusCode: 200,
                                                 httpVersion: nil,
                                                 headerFields: nil)

        // Act & Assert
        do {
            _ = try await service.generate(system: "sys", user: "user")
            XCTFail("Should throw error")
        } catch {
            // Should throw some error (likely JSONSerialization error)
            // We just verify it throws
        }
    }
}
