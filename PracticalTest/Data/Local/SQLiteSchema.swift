//
//  SQLiteSchema.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//

import Foundation
import SQLite3

enum SQLiteSchema {

    // Increase when you add new migrations
    private static let currentVersion: Int = 2

    // MARK: - Public

    static func migrate(store: SQLiteStore) async throws {
        // Ensure migrations table exists
        try store.exec("""
        CREATE TABLE IF NOT EXISTS schema_migrations(
          version INTEGER NOT NULL
        );
        """)

        let existing = try readVersion(store: store)

        if existing < currentVersion {
            for v in (existing + 1)...currentVersion {
                try apply(version: v, store: store)
                try await setVersion(v, store)
            }
        }
    }

    // MARK: - Versioned migrations

    private static func apply(version: Int, store: SQLiteStore) throws {
        switch version {

        case 1:
            // Initial tables
            try store.exec("""
            CREATE TABLE IF NOT EXISTS users(
              id TEXT PRIMARY KEY,
              email TEXT NOT NULL UNIQUE,
              createdAt DOUBLE NOT NULL
            );
            """)

            try store.exec("""
            CREATE TABLE IF NOT EXISTS events(
              id TEXT PRIMARY KEY,
              userId TEXT NOT NULL,
              value INTEGER NOT NULL,
              timestamp DOUBLE NOT NULL,
              syncStatus INTEGER NOT NULL,
              FOREIGN KEY(userId) REFERENCES users(id) ON DELETE CASCADE
            );
            """)

            try store.exec("CREATE INDEX IF NOT EXISTS idx_events_user_ts ON events(userId, timestamp DESC);")
            try store.exec("CREATE INDEX IF NOT EXISTS idx_events_user_status ON events(userId, syncStatus);")

        case 2:
            if !(try columnExists("saltBase64", in: "users", store: store)) {
                try store.exec("ALTER TABLE users ADD COLUMN saltBase64 TEXT;")
                try store.exec("UPDATE users SET saltBase64 = '' WHERE saltBase64 IS NULL;")
            }

            try store.exec("""
            CREATE TABLE IF NOT EXISTS llm_responses(
              id TEXT PRIMARY KEY,
              userId TEXT NOT NULL,
              prompt TEXT NOT NULL,
              responseText TEXT NOT NULL,
              createdAt DOUBLE NOT NULL,
              FOREIGN KEY(userId) REFERENCES users(id) ON DELETE CASCADE
            );
            """)

            try store.exec("CREATE INDEX IF NOT EXISTS idx_llm_user_ts ON llm_responses(userId, createdAt DESC);")

        default:
            break
        }
    }

    // MARK: - Migration bookkeeping

    private static func readVersion(store: SQLiteStore) throws -> Int {
        let sql = "SELECT version FROM schema_migrations ORDER BY version DESC LIMIT 1;"
        return try store.withPreparedStatement(sql: sql) { stmt in
            if sqlite3_step(stmt) == SQLITE_ROW {
                return Int(sqlite3_column_int(stmt, 0))
            }
            return 0
        }
    }
    
    private static func columnExists(_ column: String, in table: String, store: SQLiteStore) throws -> Bool {
        let sql = "PRAGMA table_info(\(table));"
        return try store.withPreparedStatement(sql: sql) { stmt in
            while sqlite3_step(stmt) == SQLITE_ROW {
                if let nameC = sqlite3_column_text(stmt, 1) {
                    let name = String(cString: nameC)
                    if name == column { return true }
                }
            }
            return false
        }
    }


    private static func setVersion(_ version: Int, _ store: SQLiteStore) async throws {
        try await store.withTransactionAsync {
            try store.exec("DELETE FROM schema_migrations;")
            let sql = "INSERT INTO schema_migrations(version) VALUES(?);"
            _ = try store.withPreparedStatement(sql: sql) { stmt in
                sqlite3_bind_int(stmt, 1, Int32(version))
                if sqlite3_step(stmt) != SQLITE_DONE {
                    throw SQLiteError.stepFailed(sql: sql, message: "Failed to insert version")
                }
                return ()
            }
        }
    }
}
