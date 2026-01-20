//
//  SyncManager.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//




import Foundation
import FirebaseFirestore

final class SyncManager {

    private let eventRepo: EventRepository
    private let userId: String
    private var timer: Timer?

    var onSync: ((String, Int) -> Void)?

    init(eventRepo: EventRepository, userId: String) {
        self.eventRepo = eventRepo
        self.userId = userId
    }

    func start(intervalSeconds: TimeInterval = 300) {
        stop()

        timer = Timer.scheduledTimer(withTimeInterval: intervalSeconds, repeats: true) { [weak self] _ in
            self?.syncOnce()
        }

        // Optional: do one immediate sync
        syncOnce()
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func syncOnce() {
        Task {
            do {
                let pending = try await eventRepo.pending(userId: userId)
                guard !pending.isEmpty else { return }

                let batchId = UUID().uuidString
                let payload: [[String: Any]] = pending.map {
                    [
                        "id": $0.id,
                        "value": $0.value,
                        "timestamp": $0.timestamp
                    ]
                }

                // Firestore write (batch document)
                let db = Firestore.firestore()
                let docRef = db
                    .collection("users")
                    .document(userId)
                    .collection("batches")
                    .document(batchId)

                try await docRef.setData([
                    "batchId": batchId,
                    "userId": userId,
                    "count": payload.count,
                    "createdAt": Date().timeIntervalSince1970,
                    "events": payload
                ])

                // Mark local as synced
                let ids = pending.map { $0.id }
                try await eventRepo.markSynced(ids: ids)

                onSync?(batchId, payload.count)
            } catch {
                Logger.log("Sync failed: \(error)", level: .error)
            }
        }
    }
}


