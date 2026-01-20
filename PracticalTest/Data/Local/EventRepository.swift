//
//  EventRepository.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//


import Foundation
import SQLite3

protocol EventRepositoryProtocol: Sendable {
    func insert(_ event: RandomEvent) async throws
    func latest(userId: String, limit: Int) async throws -> [RandomEvent]
    func pending(userId: String) async throws -> [RandomEvent]
    func markSynced(ids: [String]) async throws
}

actor EventRepository: EventRepositoryProtocol {

    private let store: SQLiteStore

    init(store: SQLiteStore) {
        self.store = store
    }

    func insert(_ event: RandomEvent) async throws {
        let sql = """
        INSERT INTO events(id, userId, value, timestamp, syncStatus)
        VALUES(?, ?, ?, ?, ?);
        """
        try await store.withPreparedStatement(sql: sql) { stmt in
            sqlite3_bind_text(stmt, 1, event.id, -1, SQLITE_TRANSIENT)
            sqlite3_bind_text(stmt, 2, event.userId, -1, SQLITE_TRANSIENT)
            sqlite3_bind_int(stmt, 3, Int32(event.value))
            sqlite3_bind_double(stmt, 4, event.timestamp)
            sqlite3_bind_int(stmt, 5, Int32(event.syncStatus.rawValue))

            if sqlite3_step(stmt) != SQLITE_DONE {
                throw SQLiteError.stepFailed(sql: sql, message: "Insert event failed")
            }
        }
    }

    func latest(userId: String, limit: Int) async throws -> [RandomEvent] {
        let sql = """
        SELECT id, userId, value, timestamp, syncStatus
        FROM events
        WHERE userId = ?
        ORDER BY timestamp DESC
        LIMIT ?;
        """
        return try await store.withPreparedStatement(sql: sql) { stmt in
            sqlite3_bind_text(stmt, 1, userId, -1, SQLITE_TRANSIENT)
            sqlite3_bind_int(stmt, 2, Int32(limit))

            var items: [RandomEvent] = []
            while sqlite3_step(stmt) == SQLITE_ROW {
                let id = String(cString: sqlite3_column_text(stmt, 0))
                let uid = String(cString: sqlite3_column_text(stmt, 1))
                let value = Int(sqlite3_column_int(stmt, 2))
                let ts = sqlite3_column_double(stmt, 3)
                let status = Int(sqlite3_column_int(stmt, 4))

                items.append(
                    RandomEvent(
                        id: id,
                        userId: uid,
                        value: value,
                        timestamp: ts,
                        syncStatus: SyncStatus(rawValue: status) ?? .pending
                    )
                )
            }
            return items
        }
    }

    func pending(userId: String) async throws -> [RandomEvent] {
        let sql = """
        SELECT id, userId, value, timestamp, syncStatus
        FROM events
        WHERE userId = ? AND syncStatus = 0
        ORDER BY timestamp ASC;
        """
        return try await store.withPreparedStatement(sql: sql) { stmt in
            sqlite3_bind_text(stmt, 1, userId, -1, SQLITE_TRANSIENT)

            var items: [RandomEvent] = []
            while sqlite3_step(stmt) == SQLITE_ROW {
                let id = String(cString: sqlite3_column_text(stmt, 0))
                let uid = String(cString: sqlite3_column_text(stmt, 1))
                let value = Int(sqlite3_column_int(stmt, 2))
                let ts = sqlite3_column_double(stmt, 3)
                let status = Int(sqlite3_column_int(stmt, 4))

                items.append(
                    RandomEvent(
                        id: id,
                        userId: uid,
                        value: value,
                        timestamp: ts,
                        syncStatus: SyncStatus(rawValue: status) ?? .pending
                    )
                )
            }
            return items
        }
    }

    func markSynced(ids: [String]) async throws {
        guard !ids.isEmpty else { return }
        let sql = "UPDATE events SET syncStatus = 1 WHERE id = ?;"

        try await store.withTransactionAsync {
            for id in ids {
                let sql = "UPDATE events SET syncStatus = 1 WHERE id = ?;"
                try await store.withPreparedStatement(sql: sql) { stmt in
                    sqlite3_bind_text(stmt, 1, id, -1, SQLITE_TRANSIENT)
                    if sqlite3_step(stmt) != SQLITE_DONE {
                        throw SQLiteError.stepFailed(sql: sql, message: "markSynced failed")
                    }
                }
            }
            return ()
        }

    }
}
