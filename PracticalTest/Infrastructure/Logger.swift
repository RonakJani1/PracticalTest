//
//  Logger.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//


import Foundation

enum LogLevel: String {
    case verbose
    case info
    case error
}

enum Logger {
    static func log(_ message: String, level: LogLevel = .info,
                    file: String = #fileID, line: Int = #line) {
        guard shouldLog(level) else { return }
        let ts = ISO8601DateFormatter().string(from: Date())
        print("[\(ts)] [\(level.rawValue.uppercased())] \(file):\(line) - \(message)")
    }

    private static func shouldLog(_ level: LogLevel) -> Bool {
        switch (AppConfig.logLevel, level) {
        case (.verbose, _): return true
        case (.info, .info), (.info, .error): return true
        case (.error, .error): return true
        default: return false
        }
    }
}
