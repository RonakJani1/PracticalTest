//
//  LLMServiceProtocol.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//


import Foundation

protocol LLMServiceProtocol {
    func makeStatusMessage(from numbers: [Int]) async throws -> String
}

struct LLMService: LLMServiceProtocol {
    let client: OllamaClient
    let model: String

    init(client: OllamaClient = .init(), model: String = "gemma3") {
        self.client = client
        self.model = model
    }

    func makeStatusMessage(from numbers: [Int]) async throws -> String {
        let trimmed = numbers.suffix(60)
        let prompt = "Given numbers \(Array(trimmed)) generate a short system status message (max 1 sentence)."
        return try await client.generate(model: model, prompt: prompt)
    }
}
