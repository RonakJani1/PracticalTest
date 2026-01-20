//
//  OllamaService.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//




import Foundation

enum OllamaAPIError: LocalizedError {
    case httpStatus(Int, String)
    case api(String)
    case invalidBody(String)

    var errorDescription: String? {
        switch self {
        case .httpStatus(let code, let body):
            return "Ollama HTTP \(code): \(body)"
        case .api(let msg):
            return "Ollama error: \(msg)"
        case .invalidBody(let body):
            return "Ollama invalid response: \(body)"
        }
    }
}

final class OllamaService {

    static let shared = OllamaService()
    private init() {}

    struct RequestBody: Encodable {
        let model: String
        let prompt: String
        let stream: Bool
    }

    // Success response shape: has `response` (plus other fields) :contentReference[oaicite:2]{index=2}
    struct GenerateResponse: Decodable {
        let response: String?
        let done: Bool?
    }

    // Error response shape: { "error": "..." } :contentReference[oaicite:3]{index=3}
    struct ErrorResponse: Decodable {
        let error: String
    }

    func generate(prompt: String, model: String = "gemma3") async throws -> String {
        let url = URL(string: "http://127.0.0.1:11434/api/generate")! // use 127.0.0.1
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(RequestBody(model: model, prompt: prompt, stream: false))

        let (data, resp) = try await URLSession.shared.data(for: request)
        let status = (resp as? HTTPURLResponse)?.statusCode ?? -1
        let raw = String(data: data, encoding: .utf8) ?? "<non-utf8>"

        // 1) Non-2xx → try decode Ollama error JSON, else show raw body
        guard (200..<300).contains(status) else {
            if let err = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
                throw OllamaAPIError.api(err.error)
            }
            throw OllamaAPIError.httpStatus(status, raw)
        }

        // 2) Normal JSON success
        if let decoded = try? JSONDecoder().decode(GenerateResponse.self, from: data),
           let text = decoded.response, !text.isEmpty {
            return text.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        // 3) Sometimes servers return NDJSON lines; join `response` chunks, stop on error :contentReference[oaicite:4]{index=4}
        if raw.contains("\n") {
            var combined = ""
            for line in raw.split(whereSeparator: \.isNewline) {
                let lineData = Data(line.utf8)

                if let err = try? JSONDecoder().decode(ErrorResponse.self, from: lineData) {
                    throw OllamaAPIError.api(err.error)
                }
                if let chunk = try? JSONDecoder().decode(GenerateResponse.self, from: lineData),
                   let part = chunk.response {
                    combined += part
                }
            }
            if !combined.isEmpty {
                return combined.trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }

        // 4) It might actually be an error JSON even with 200
        if let err = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
            throw OllamaAPIError.api(err.error)
        }

        throw OllamaAPIError.invalidBody(raw)
    }
}
