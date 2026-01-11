import Foundation

/// Protocol to allow mocking URLSession
protocol URLSessionProtocol {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

extension URLSession: URLSessionProtocol {}

/// Service for communicating with local vLLM Gemma server
actor LLMService {
    private let baseURL: String
    private let model: String
    private let session: URLSessionProtocol
    
    init(baseURL: String = LLMConfig.baseURL, model: String = LLMConfig.model, session: URLSessionProtocol = URLSession.shared) {
        self.baseURL = baseURL
        self.model = model
        self.session = session
    }
    
    /// Generate a response from the LLM
    func generate(system: String, user: String) async throws -> String {
        guard let url = URL(string: "\(baseURL)/chat/completions") else {
            throw LLMError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30
        
        let body: [String: Any] = [
            "model": model,
            "messages": [
                ["role": "system", "content": system],
                ["role": "user", "content": user]
            ],
            "max_tokens": LLMConfig.maxTokens,
            "temperature": LLMConfig.temperature
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw LLMError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            throw LLMError.serverError(statusCode: httpResponse.statusCode)
        }
        
        return try parseResponse(data)
    }
    
    private func parseResponse(_ data: Data) throws -> String {
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let firstChoice = choices.first,
              let message = firstChoice["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw LLMError.parseError
        }
        
        return content.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// Check if the LLM server is available
    func isAvailable() async -> Bool {
        guard let url = URL(string: "\(baseURL)/models") else {
            return false
        }
        
        do {
            var request = URLRequest(url: url)
            request.timeoutInterval = 5
            let (_, response) = try await session.data(for: request)
            return (response as? HTTPURLResponse)?.statusCode == 200
        } catch {
            return false
        }
    }
}

enum LLMError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(statusCode: Int)
    case parseError
    case serverUnavailable
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid LLM server URL"
        case .invalidResponse:
            return "Invalid response from LLM server"
        case .serverError(let code):
            return "LLM server error: \(code)"
        case .parseError:
            return "Failed to parse LLM response"
        case .serverUnavailable:
            return "LLM server is not available"
        }
    }
}
