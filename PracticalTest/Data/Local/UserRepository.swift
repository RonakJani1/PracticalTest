//
//  UserRepository.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//



import Foundation
import CryptoKit
import SQLite3

actor UserRepository {

    private let store: SQLiteStore
    private let session: SessionStore
    private let keychain = KeychainService()

    init(store: SQLiteStore, session: SessionStore) {
        self.store = store
        self.session = session
    }

    // MARK: - Public API

    func currentUser() async -> User? {
        guard let userId = await session.currentUserId() else { return nil }
        return try? await fetchUserById(userId)
    }

    func createOrUpdate(email: String, password: String) async throws -> User {
        let normalized = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        if let existing = try await fetchUserByEmail(normalized) {
            try storePassword(password: password, userId: existing.id, saltBase64: existing.saltBase64)
            await session.setCurrentUserId(existing.id)
            return existing
        }

        let id = UUID().uuidString
        let salt = Self.makeSalt()
        let saltBase64 = salt.base64EncodedString()
        let createdAt = Date().timeIntervalSince1970

        try await insertUser(id: id, email: normalized, saltBase64: saltBase64, createdAt: createdAt)
        try storePassword(password: password, userId: id, saltBase64: saltBase64)

        await session.setCurrentUserId(id)
        return User(id: id, email: normalized, saltBase64: saltBase64, createdAt: createdAt)
    }

    func login(email: String, password: String) async throws -> User {
        let normalized = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard let user = try await fetchUserByEmail(normalized) else {
            throw AuthError.userNotFound
        }

        let storedHash = try readStoredPasswordHash(userId: user.id)
        let computed = Self.hashPassword(password: password, saltBase64: user.saltBase64)

        guard storedHash == computed else {
            throw AuthError.invalidPassword
        }

        await session.setCurrentUserId(user.id)
        return user
    }

    func logout() async {
        await session.clear()
    }

    // MARK: - DB

    private func insertUser(id: String, email: String, saltBase64: String, createdAt: Double) async throws {
        let sql = "INSERT INTO users(id, email, saltBase64, createdAt) VALUES(?, ?, ?, ?);"

        _ = try await store.withPreparedStatement(sql: sql) { stmt in
            SQLiteBindings.bind(stmt, 1, id)
            SQLiteBindings.bind(stmt, 2, email)
            SQLiteBindings.bind(stmt, 3, saltBase64)
            SQLiteBindings.bind(stmt, 4, createdAt)

            if sqlite3_step(stmt) != SQLITE_DONE {
                throw SQLiteError.stepFailed(sql: sql, message: "Insert user failed")
            }
            return ()
        }
    }

    private func fetchUserByEmail(_ email: String) async throws -> User? {
        let sql = "SELECT id, email, saltBase64, createdAt FROM users WHERE email = ? LIMIT 1;"

        return try await store.withPreparedStatement(sql: sql) { stmt in
            SQLiteBindings.bind(stmt, 1, email)

            guard sqlite3_step(stmt) == SQLITE_ROW else { return nil }

            let id = SQLiteBindings.readString(stmt, 0) ?? UUID().uuidString
            let em = SQLiteBindings.readString(stmt, 1) ?? email
            let salt = SQLiteBindings.readString(stmt, 2) ?? ""
            let createdAt = sqlite3_column_double(stmt, 3)

            return User(id: id, email: em, saltBase64: salt, createdAt: createdAt)
        }
    }

    private func fetchUserById(_ id: String) async throws -> User? {
        let sql = "SELECT id, email, saltBase64, createdAt FROM users WHERE id = ? LIMIT 1;"

        return try await store.withPreparedStatement(sql: sql) { stmt in
            SQLiteBindings.bind(stmt, 1, id)

            guard sqlite3_step(stmt) == SQLITE_ROW else { return nil }

            let uid = SQLiteBindings.readString(stmt, 0) ?? id
            let email = SQLiteBindings.readString(stmt, 1) ?? ""
            let salt = SQLiteBindings.readString(stmt, 2) ?? ""
            let createdAt = sqlite3_column_double(stmt, 3)

            return User(id: uid, email: email, saltBase64: salt, createdAt: createdAt)
        }
    }

    // MARK: - Password storage (Keychain)

    private func storePassword(password: String, userId: String, saltBase64: String) throws {
        let hash = Self.hashPassword(password: password, saltBase64: saltBase64)
        try keychain.set(Data(hash.utf8), forKey: "pwd_\(userId)")
    }

    private func readStoredPasswordHash(userId: String) throws -> String {
        let data = try keychain.get(forKey: "pwd_\(userId)")
        return String(decoding: data, as: UTF8.self)
    }

    // MARK: - Hashing

    private static func makeSalt() -> Data {
        var bytes = [UInt8](repeating: 0, count: 16)
        _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        return Data(bytes)
    }

    private static func hashPassword(password: String, saltBase64: String) -> String {
        let salt = Data(base64Encoded: saltBase64) ?? Data()
        var data = Data()
        data.append(salt)
        data.append(Data(password.utf8))
        let digest = SHA256.hash(data: data)
        return Data(digest).base64EncodedString()
    }
}

enum AuthError: Error {
    case userNotFound
    case invalidPassword
}
