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

    func testGenerate_RequestConstruction() async throws {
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
        _ = try await service.generate(system: "System Prompt", user: "User Prompt")

        // Assert
        guard let request = mockSession.lastRequest else {
            XCTFail("Request was not sent")
            return
        }

        XCTAssertEqual(request.url?.absoluteString, "http://localhost:8000/v1/chat/completions")
        XCTAssertEqual(request.httpMethod, "POST")
        XCTAssertEqual(request.value(forHTTPHeaderField: "Content-Type"), "application/json")

        guard let bodyData = request.httpBody,
              let json = try JSONSerialization.jsonObject(with: bodyData) as? [String: Any] else {
            XCTFail("Body is not valid JSON")
            return
        }

        XCTAssertEqual(json["model"] as? String, "gemma")
        XCTAssertEqual(json["max_tokens"] as? Int, 100) // Assuming default value from LLMConfig
        // Note: We can't easily check messages structure without deep inspection, but let's check basic structure
        guard let messages = json["messages"] as? [[String: String]] else {
            XCTFail("Messages format is invalid")
            return
        }
        XCTAssertEqual(messages.count, 2)
        XCTAssertEqual(messages[0]["role"], "system")
        XCTAssertEqual(messages[0]["content"], "System Prompt")
        XCTAssertEqual(messages[1]["role"], "user")
        XCTAssertEqual(messages[1]["content"], "User Prompt")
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

    func testGenerate_TooManyRequests() async {
        // Arrange
        mockSession.nextData = Data()
        mockSession.nextResponse = HTTPURLResponse(url: URL(string: "http://test.com")!,
                                                 statusCode: 429,
                                                 httpVersion: nil,
                                                 headerFields: nil)

        // Act & Assert
        do {
            _ = try await service.generate(system: "sys", user: "user")
            XCTFail("Should throw error")
        } catch let error as LLMError {
            if case .serverError(let code) = error {
                XCTAssertEqual(code, 429)
            } else {
                XCTFail("Wrong error type: \(error)")
            }
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }

    func testGenerate_Unauthorized() async {
        // Arrange
        mockSession.nextData = Data()
        mockSession.nextResponse = HTTPURLResponse(url: URL(string: "http://test.com")!,
                                                 statusCode: 401,
                                                 httpVersion: nil,
                                                 headerFields: nil)

        // Act & Assert
        do {
            _ = try await service.generate(system: "sys", user: "user")
            XCTFail("Should throw error")
        } catch let error as LLMError {
            if case .serverError(let code) = error {
                XCTAssertEqual(code, 401)
            } else {
                XCTFail("Wrong error type: \(error)")
            }
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }

    func testIsAvailable_ConnectionError() async {
        // Arrange
        mockSession.nextError = URLError(.notConnectedToInternet)

        // Act
        let isAvailable = await service.isAvailable()

        // Assert
        XCTAssertFalse(isAvailable)
    }

    func testGenerate_MissingChoicesArray() async {
        // Arrange: Valid JSON but missing "choices" key entirely
        let jsonString = "{}"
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

    // New Tests Below

    func testGenerate_InvalidURL_ThrowsError() async {
        // Arrange
        let invalidService = LLMService(baseURL: "invalid url with spaces", session: mockSession)

        // Act & Assert
        do {
            _ = try await invalidService.generate(system: "sys", user: "user")
            XCTFail("Should throw error")
        } catch let error as LLMError {
            if case .invalidURL = error {
                // Success
            } else {
                XCTFail("Wrong error type: \(error)")
            }
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }

    func testIsAvailable_InvalidURL_ReturnsFalse() async {
        // Arrange
        let invalidService = LLMService(baseURL: "invalid url with spaces", session: mockSession)

        // Act
        let isAvailable = await invalidService.isAvailable()

        // Assert
        XCTAssertFalse(isAvailable)
    }
}
