//
//  SessionStore.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//


import Foundation

@MainActor
final class SessionStore {
    private let key = "current_user_id"

    func setCurrentUserId(_ id: String) {
        UserDefaults.standard.set(id, forKey: key)
    }

    func currentUserId() -> String? {
        UserDefaults.standard.string(forKey: key)
    }

    func clear() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}
