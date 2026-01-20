//
//  SQLiteError.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//

import Foundation
import SQLite3

enum SQLiteError: Error, CustomStringConvertible {
    case openFailed(message: String)
    case execFailed(sql: String, message: String)
    case prepareFailed(sql: String, message: String)
    case stepFailed(sql: String, message: String)

    var description: String {
        switch self {
        case .openFailed(let message):
            return "SQLite open failed: \(message)"
        case .execFailed(let sql, let message):
            return "SQLite exec failed: \(message)\nSQL: \(sql)"
        case .prepareFailed(let sql, let message):
            return "SQLite prepare failed: \(message)\nSQL: \(sql)"
        case .stepFailed(let sql, let message):
            return "SQLite step failed: \(message)\nSQL: \(sql)"
        }
    }
}

extension OpaquePointer? {
    func sqliteErrorMessage() -> String {
        guard let self else { return "No DB handle" }
        return String(cString: sqlite3_errmsg(self))
    }
}
