//
//  RepeatingTask.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//


import Foundation

/// A small helper to run an async closure on a fixed interval.
final class RepeatingTask {
    private var task: Task<Void, Never>?

    func start(interval: TimeInterval, tolerance: TimeInterval = 0, action: @escaping () async -> Void) {
        stop()
        task = Task.detached(priority: .background) {
            // Fire immediately, then interval
            await action()
            while !Task.isCancelled {
                let ns = UInt64(max(0, interval) * 1_000_000_000)
                try? await Task.sleep(nanoseconds: ns)
                if Task.isCancelled { break }
                await action()
            }
        }
    }

    func stop() {
        task?.cancel()
        task = nil
    }
}
