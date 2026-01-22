//
//  LocalLlamaService.swift
//  PracticalTest
//
//  Created by RonakJani on 22/01/26.
//

import Foundation

final class LocalLlamaService {
    static let shared = LocalLlamaService()

    private var isLoaded = false
    private let lock = NSLock()

    private init() {}

    // MARK: - Public API

    func generate(prompt: String) async throws -> String {
        try await ensureLoaded()

        return try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    let text = try LlamaBridge.generate(prompt, maxTokens: 128)
                    continuation.resume(returning: text)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }




    // MARK: - Load model once

    private func ensureLoaded() async throws {
        if isLoaded { return }

        try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                self.lock.lock()
                defer { self.lock.unlock() }

                if self.isLoaded {
                    continuation.resume()
                    return
                }

                do {
                    guard let modelURL = Bundle.main.url(
                        forResource: "Qwen2.5-0.5B-Instruct-Q4_K_M",
                        withExtension: "gguf"
                    ) else {
                        throw NSError(
                            domain: "LocalLlamaService",
                            code: 404,
                            userInfo: [NSLocalizedDescriptionKey: "GGUF model not found in app bundle"]
                        )
                    }

                    //  Swift-imported as throwing (so no `error:&err`)
                    try LlamaBridge.loadModel(atPath: modelURL.path)

                    self.isLoaded = true
                    Logger.log("LLM: model loaded successfully", level: .info)
                    Logger.log("LLM: model path = \(modelURL.path)", level: .info)

                    continuation.resume()
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }



}
