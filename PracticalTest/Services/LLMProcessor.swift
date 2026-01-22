//
//  LLMProcessor.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//


import Foundation

final class LLMProcessor {

    private let eventRepo: EventRepository
    private let llmRepo: LLMResponseRepository
    private let userId: String
    private var timer: Timer?

    var onNewResponse: ((LLMResponse) -> Void)?

    init(eventRepo: EventRepository, llmRepo: LLMResponseRepository, userId: String) {
        self.eventRepo = eventRepo
        self.llmRepo = llmRepo
        self.userId = userId
    }

    func start(intervalSeconds: TimeInterval = 60) {
        stop()

        timer = Timer.scheduledTimer(withTimeInterval: intervalSeconds, repeats: true) { [weak self] _ in
            self?.runOnce()
        }

        // optional immediate run
        runOnce()
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func runOnce() {
        Task {
            do {
                let events = try await eventRepo.latest(userId: userId, limit: 60)
                guard !events.isEmpty else { return }

                let nums = Array(events.map(\.value).suffix(60))
                let prompt = "Summarize this numeric stream briefly (1 sentence max): \(nums)"

                // Call your Ollama service here (HTTP). If you don’t have it yet, return a placeholder.
              //  let responseText = try await OllamaService.shared.generate(prompt: prompt)
                let responseText = try await LocalLlamaService.shared.generate(prompt: prompt)


                let response = LLMResponse(
                    id: UUID().uuidString,
                    userId: userId,
                    prompt: prompt,
                    responseText: responseText,
                    createdAt: Date().timeIntervalSince1970
                )

                try await llmRepo.save(response)
                onNewResponse?(response)

            } catch {
                Logger.log("LLM run failed: \(error)", level: .error)
            }
        }
    }
}
