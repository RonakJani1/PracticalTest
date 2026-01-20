

//
//  RandomNumberEngine.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//

import Foundation

final class RandomNumberEngine {

    private let eventRepo: any EventRepositoryProtocol
    private let userId: String

    var onNewEvent: ((RandomEvent) -> Void)?

    private var task: Task<Void, Never>?

    init(eventRepo: any EventRepositoryProtocol, userId: String) {
        self.eventRepo = eventRepo
        self.userId = userId
    }

    func start() {
        stop() // prevent double start

        task = Task.detached(priority: .background) { [userId, eventRepo] in
            while !Task.isCancelled {
                let event = RandomEvent(
                    id: UUID().uuidString,
                    userId: userId,
                    value: Int.random(in: 0...100),
                    timestamp: Date().timeIntervalSince1970,
                    syncStatus: .pending
                )

                do {
                    try await eventRepo.insert(event) // store in SQLite
                    await MainActor.run { [weak self] in
                        self?.onNewEvent?(event)
                    }
                } catch {
                    // Optional: log, but don’t kill the loop
                     Logger.log("RandomNumberEngine insert failed: \(error)", level: .error)
                }

                try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 sec
            }
        }
    }

    func stop() {
        task?.cancel()
        task = nil
    }
}
