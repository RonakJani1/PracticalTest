//
//  OllamaClient.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//


import Foundation

/// Minimal Ollama HTTP client.
/// Requires `ollama serve` running locally.
struct OllamaClient {
    struct GenerateRequest: Codable {
        let model: String
        let prompt: String
        let stream: Bool
    }

    struct GenerateResponse: Codable {
        let response: String
    }

    var baseURL: URL = URL(string: "http://localhost:11434")!

    func generate(model: String, prompt: String) async throws -> String {
        let url = baseURL.appendingPathComponent("api/generate")
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.addValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = GenerateRequest(model: model, prompt: prompt, stream: false)
        req.httpBody = try JSONEncoder().encode(body)

        let (data, resp) = try await URLSession.shared.data(for: req)
        guard let http = resp as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw NSError(domain: "Ollama", code: 1, userInfo: [NSLocalizedDescriptionKey: "Bad response from Ollama"])
        }

        return try JSONDecoder().decode(GenerateResponse.self, from: data).response
    }
}
