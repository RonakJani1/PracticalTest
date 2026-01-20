//
//  FirebaseService.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//



import Foundation

#if canImport(FirebaseFirestore)
import FirebaseFirestore
#endif

protocol FirebaseServiceProtocol {
    func uploadBatch(userId: String, events: [RandomEvent]) async throws -> String
    func saveDeviceToken(userId: String, token: String) async throws
}

struct FirebaseService: FirebaseServiceProtocol {

    func uploadBatch(userId: String, events: [RandomEvent]) async throws -> String {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        let batchId = UUID().uuidString
        let batchRef = db.collection("users").document(userId)
            .collection("batches").document(batchId)

        let payload: [[String: Any]] = events.map { e in
            [
                "id": e.id,
                "value": e.value,
                "timestamp": e.timestamp
            ]
        }

        try await batchRef.setData([
            "createdAt": Date().timeIntervalSince1970,
            "environment": AppConfig.environment.rawValue,
            "count": events.count,
            "events": payload
        ])
        return batchId
        #else
        throw NSError(domain: "Firebase", code: 1, userInfo: [NSLocalizedDescriptionKey: "FirebaseFirestore not linked"])
        #endif
    }

    func saveDeviceToken(userId: String, token: String) async throws {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        let ref = db.collection("users").document(userId)
            .collection("deviceTokens").document(token)
        try await ref.setData([
            "token": token,
            "platform": "macOS",
            "environment": AppConfig.environment.rawValue,
            "updatedAt": Date().timeIntervalSince1970
        ], merge: true)
        #else
        // Safe no-op if Firebase isn't linked.
        Logger.log("Skipping device token upload (FirebaseFirestore not linked)", level: .info)
        #endif
    }
}
