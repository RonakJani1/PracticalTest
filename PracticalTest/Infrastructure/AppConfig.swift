//
//  AppEnvironment.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//




import Foundation

/// Reads build-time configuration from Info.plist, injected via .xcconfig.
/// Add these keys to Info.plist:
/// - APP_ENV: $(APP_ENV)
/// - FIREBASE_PLIST_NAME: $(FIREBASE_PLIST_NAME)
/// - SYNC_INTERVAL_SECONDS: $(SYNC_INTERVAL_SECONDS)
/// - LLM_INTERVAL_SECONDS: $(LLM_INTERVAL_SECONDS)
/// - LOG_LEVEL: $(LOG_LEVEL)

enum AppEnvironment: String {
    case dev
    case staging
    case prod
}

struct AppConfig {
    private static func string(_ key: String, default def: String) -> String {
        
        (Bundle.main.infoDictionary?[key] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
        ?? def
        
    }
    

    static let environment: AppEnvironment = {
        let raw = string("APP_ENV", default: "dev").lowercased()
        return AppEnvironment(rawValue: raw) ?? .dev
    }()

    static let firebasePlistName: String = string("FIREBASE_PLIST_NAME", default: "GoogleService-Info-Dev")

    static let syncInterval: TimeInterval = {
        let raw = string("SYNC_INTERVAL_SECONDS", default: "300")
        return TimeInterval(raw) ?? 300
    }()

    static let llmInterval: TimeInterval = {
        let raw = string("LLM_INTERVAL_SECONDS", default: "60")
        return TimeInterval(raw) ?? 60
    }()

    static let logLevel: LogLevel = {
        LogLevel(rawValue: string("LOG_LEVEL", default: "info")) ?? .info
    }()
}
