import Foundation

enum GroqTone: String, CaseIterable, Identifiable {
    case `default` = "default"
    case formal = "formal"
    case casual = "casual"
    case professional = "professional"
    case friendly = "friendly"
    case academic = "academic"
    case creative = "creative"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .default: return "Default"
        case .formal: return "Formal"
        case .casual: return "Casual"
        case .professional: return "Professional"
        case .friendly: return "Friendly"
        case .academic: return "Academic"
        case .creative: return "Creative"
        }
    }
}

final class GroqService {
    static let shared = GroqService()

    private let session: URLSession
    private let baseURL = "https://api.groq.com/openai/v1/chat/completions"
    private let model = "llama-3.3-70b-versatile"
    private let requestTimeout: TimeInterval = 30
    private let maxRetries = 3
    private let retryDelays: [TimeInterval] = [1, 2, 4]

    var apiKey: String = "" {
        didSet { session.configuration.httpAdditionalHeaders?["Authorization"] = "Bearer \(apiKey)" }
    }

    var isConfigured: Bool { !apiKey.isEmpty }

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.httpAdditionalHeaders = [
            "Content-Type": "application/json",
            "Accept": "application/json",
        ]
        session = URLSession(configuration: config)
    }

    @MainActor func loadApiKey() {
        apiKey = SettingsService.shared.settings.groqApiKey
    }

    @MainActor func setApiKey(_ key: String) {
        apiKey = key
        SettingsService.shared.settings.groqApiKey = key
        SettingsService.shared.save()
    }

    func correctGrammar(_ text: String, tone: GroqTone = .default) async throws -> String {
        let toneInstruction = getToneInstruction(tone)
        let systemPrompt = """
        You are a grammar and spelling correction assistant.
        Your task is to fix all grammatical and spelling errors in the text.
        - Detect the language automatically (Arabic or English)
        - Only fix errors, do not change the meaning or style
        \(toneInstruction.isEmpty ? "" : "- \(toneInstruction)")
        - Return ONLY the corrected text, nothing else
        - If the text is already correct, return it as is
        """
        return try await sendWithRetry(systemPrompt: systemPrompt, userMessage: text)
    }

    func translate(_ text: String, tone: GroqTone = .default) async throws -> String {
        let toneInstruction = getToneInstruction(tone)
        let systemPrompt = """
        You are a translator.
        - If the text is in Arabic, translate it to English
        - If the text is in English, translate it to Arabic
        - Maintain the original meaning
        \(toneInstruction.isEmpty ? "- Maintain the original tone" : "- \(toneInstruction)")
        - Return ONLY the translated text, nothing else
        """
        return try await sendWithRetry(systemPrompt: systemPrompt, userMessage: text)
    }

    func improveWriting(_ text: String, tone: GroqTone = .default) async throws -> String {
        let toneInstruction = getToneInstruction(tone)
        let systemPrompt = """
        You are a writing improvement assistant.
        - Detect the language automatically (Arabic or English)
        - Improve the text for clarity and style
        - Keep the same language as the input
        - Maintain the original meaning
        \(toneInstruction.isEmpty ? "- Keep a professional tone" : "- \(toneInstruction)")
        - Return ONLY the improved text, nothing else
        """
        return try await sendWithRetry(systemPrompt: systemPrompt, userMessage: text)
    }

    private func sendWithRetry(systemPrompt: String, userMessage: String) async throws -> String {
        var lastError: Error?

        for attempt in 0..<maxRetries {
            do {
                return try await sendRequest(systemPrompt: systemPrompt, userMessage: userMessage)
            } catch let error as GroqError {
                lastError = error
                if !error.isRetryable { throw error }
            } catch {
                lastError = error
            }

            if attempt < maxRetries - 1 {
                try await Task.sleep(nanoseconds: UInt64(retryDelays[attempt] * 1_000_000_000))
            }
        }

        throw lastError ?? GroqError.unknown
    }

    private func sendRequest(systemPrompt: String, userMessage: String) async throws -> String {
        guard isConfigured else { throw GroqError.notConfigured }

        let body: [String: Any] = [
            "model": model,
            "messages": [
                ["role": "system", "content": systemPrompt],
                ["role": "user", "content": userMessage],
            ],
            "temperature": 0.3,
            "max_tokens": 2048,
        ]

        var request = URLRequest(url: URL(string: baseURL)!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = requestTimeout
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw GroqError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            let body = String(data: data, encoding: .utf8) ?? ""
            throw GroqError.apiError(statusCode: httpResponse.statusCode, message: body)
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let first = choices.first,
              let message = first["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw GroqError.parseError
        }

        return content.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func getToneInstruction(_ tone: GroqTone) -> String {
        switch tone {
        case .formal: return "Use a formal, respectful tone suitable for official documents."
        case .casual: return "Use a casual, relaxed everyday tone."
        case .professional: return "Use a professional but friendly tone suitable for workplace communication."
        case .friendly: return "Write like a native American in casual daily conversation. Use common slang, contractions, and relevant emojis."
        case .academic: return "Use an academic and scholarly tone suitable for research papers."
        case .creative: return "Use a creative and engaging tone that captures the reader's attention."
        case .default: return ""
        }
    }

    enum GroqError: LocalizedError {
        case notConfigured
        case invalidResponse
        case parseError
        case apiError(statusCode: Int, message: String)
        case unknown

        var isRetryable: Bool {
            switch self {
            case .apiError(let code, _): return code == 429 || code >= 500
            default: return false
            }
        }

        var errorDescription: String? {
            switch self {
            case .notConfigured: return "Groq API key not configured"
            case .invalidResponse: return "Invalid response from Groq API"
            case .parseError: return "Failed to parse Groq API response"
            case .apiError(let code, let msg): return "Groq API error (\(code)): \(msg)"
            case .unknown: return "Unknown error"
            }
        }
    }
}
