//
//  SQLiteStore.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//


import Foundation
import SQLite3
import Combine
import SwiftUI


actor SQLiteStore {

    private var db: OpaquePointer?

    // MARK: - Init

    init(filename: String = "founding_app.sqlite", appFolder: String = "FoundingApp") throws {
        try openDatabase(filename: filename, appFolder: appFolder)
        try applyPragmas()
    }

    deinit {
        sqlite3_close(db)
    }

    // MARK: - Public API

    func migrate() async throws {
        try await SQLiteSchema.migrate(store: self)
    }


    func exec(_ sql: String) throws {
        var errMsg: UnsafeMutablePointer<Int8>?
        let rc = sqlite3_exec(db, sql, nil, nil, &errMsg)
        if rc != SQLITE_OK {
            let msg = errMsg.map { String(cString: $0) } ?? db.sqliteErrorMessage()
            sqlite3_free(errMsg)
            throw SQLiteError.execFailed(sql: sql, message: msg)
        }
    }

    func withPreparedStatement<T>(sql: String, _ body: (OpaquePointer?) throws -> T) throws -> T {
        var stmt: OpaquePointer?
        let rc = sqlite3_prepare_v2(db, sql, -1, &stmt, nil)
        if rc != SQLITE_OK {
            throw SQLiteError.prepareFailed(sql: sql, message: db.sqliteErrorMessage())
        }
        defer { sqlite3_finalize(stmt) }
        return try body(stmt)
    }

    func withTransactionAsync<T>(_ work: () async throws -> T) async throws -> T {
           try exec("BEGIN IMMEDIATE TRANSACTION;")
           do {
               let result = try await work()
               try exec("COMMIT;")
               return result
           } catch {
               try? exec("ROLLBACK;")
               throw error
           }
       }

    // MARK: - Internal Helpers

    private func openDatabase(filename: String, appFolder: String) throws {
        let baseDir = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let appDir = baseDir.appendingPathComponent(appFolder, isDirectory: true)
        try FileManager.default.createDirectory(at: appDir, withIntermediateDirectories: true)

        let dbURL = appDir.appendingPathComponent(filename)
        print("SQLite DB Path:", dbURL.path)


        let rc = sqlite3_open(dbURL.path, &db)
        if rc != SQLITE_OK {
            throw SQLiteError.openFailed(message: db.sqliteErrorMessage())
        }
    }

    private func applyPragmas() throws {
        // WAL = better write safety + performance
        try exec("PRAGMA journal_mode=WAL;")
        // Foreign keys on
        try exec("PRAGMA foreign_keys=ON;")
        // Good balance for desktop
        try exec("PRAGMA synchronous=NORMAL;")
        // Optional: temp store in memory
        try exec("PRAGMA temp_store=MEMORY;")
    }
}


extension SQLiteStore {

    func insertLLMResponse(_ item: LLMResponse) throws {
        let sql = """
        INSERT INTO llm_responses(id, userId, prompt, responseText, createdAt)
        VALUES(?, ?, ?, ?, ?);
        """

        try withPreparedStatement(sql: sql) { stmt in
            sqlite3_bind_text(stmt, 1, item.id, -1, SQLITE_TRANSIENT)
            sqlite3_bind_text(stmt, 2, item.userId, -1, SQLITE_TRANSIENT)
            sqlite3_bind_text(stmt, 3, item.prompt, -1, SQLITE_TRANSIENT)
            sqlite3_bind_text(stmt, 4, item.responseText, -1, SQLITE_TRANSIENT)
            sqlite3_bind_double(stmt, 5, item.createdAt)

            if sqlite3_step(stmt) != SQLITE_DONE {
                throw SQLiteError.stepFailed(sql: sql, message: "insertLLMResponse failed")
            }
        }
    }

    func fetchLatestLLMResponse(userId: String) throws -> LLMResponse? {
        let sql = """
        SELECT id, prompt, responseText, createdAt
        FROM llm_responses
        WHERE userId = ?
        ORDER BY createdAt DESC
        LIMIT 1;
        """

        return try withPreparedStatement(sql: sql) { stmt in
            sqlite3_bind_text(stmt, 1, userId, -1, SQLITE_TRANSIENT)

            if sqlite3_step(stmt) == SQLITE_ROW {
                let id = String(cString: sqlite3_column_text(stmt, 0))
                let prompt = String(cString: sqlite3_column_text(stmt, 1))
                let responseText = String(cString: sqlite3_column_text(stmt, 2))
                let createdAt = sqlite3_column_double(stmt, 3)

                return LLMResponse(
                    id: id,
                    userId: userId,
                    prompt: prompt,
                    responseText: responseText,
                    createdAt: createdAt
                )
            }
            return nil
        }
    }
}
