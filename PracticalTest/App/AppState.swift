//
//  AppState.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//



import Foundation
import SwiftUI
import Combine

@MainActor
final class AppState: ObservableObject {

    // Dependencies
    private let sessionStore = SessionStore()
    private let store: SQLiteStore

    // Public state
    @Published private(set) var currentUser: User?
    @Published var lastSyncedBatchId: String?
    @Published var lastSyncCount: Int = 0
    @Published var lastSyncAt: Date?

    @Published var lastGeneratedEvent: RandomEvent?
    @Published var lastLLMResponse: LLMResponse?

    // Services
    let pushManager = PushNotificationManager()
    private var randomEngine: RandomNumberEngine?
    private var syncManager: SyncManager?
    private var llmProcessor: LLMProcessor?

    private let userRepo: UserRepository
    private let eventRepo: EventRepository
    private let llmRepo: LLMResponseRepository

    init() {
        do {
            self.store = try SQLiteStore()
        } catch {
            fatalError("SQLite init failed: \(error)")
        }

        self.userRepo = UserRepository(store: store, session: sessionStore)
        self.eventRepo = EventRepository(store: store)
        self.llmRepo = LLMResponseRepository(store: store)

        Task {
            do {
                try await store.migrate()
                await restoreSessionIfPossible()
            } catch {
                Logger.log("DB migrate failed: \(error)", level: .error)
            }
        }
    }


    func restoreSessionIfPossible() async {
        if let user = await userRepo.currentUser() {
            await MainActor.run { self.currentUser = user }
            startPipelines(for: user)
            await refreshDashboard(for: user)
        }
    }

    func signUp(email: String, password: String) async throws {
        let user = try await userRepo.createOrUpdate(email: email, password: password)
        currentUser = user
        startPipelines(for: user)
        await refreshDashboard(for: user)
    }

    func login(email: String, password: String) async throws {
        let user = try await userRepo.login(email: email, password: password)
        currentUser = user
        startPipelines(for: user)
        await refreshDashboard(for: user)
    }

    func logout() async {
        stopPipelines()
        await userRepo.logout()
        currentUser = nil
        lastGeneratedEvent = nil
        lastLLMResponse = nil
        lastSyncedBatchId = nil
        lastSyncAt = nil
        lastSyncCount = 0
    }

    func requestPushPermission() {
        pushManager.requestPermissionAndRegister()
    }

    func refreshDashboard(for user: User) async {
        do {
            let latest = try await eventRepo.latest(userId: user.id, limit: 1)
            lastGeneratedEvent = latest.first
            lastLLMResponse = try await llmRepo.latest(userId: user.id)
        } catch {
            Logger.log("Refresh dashboard failed: \(error)", level: .error)
        }
    }

    // MARK: - Pipelines

    private func startPipelines(for user: User) {
        stopPipelines()

        let engine = RandomNumberEngine(eventRepo: eventRepo, userId: user.id)
        engine.onNewEvent = { [weak self] event in
            Task { @MainActor in
                self?.lastGeneratedEvent = event
            }
        }
        engine.start()
        self.randomEngine = engine

        let sync = SyncManager(eventRepo: eventRepo, userId: user.id)
        sync.onSync = { [weak self] batchId, count in
            Task { @MainActor in
                self?.lastSyncedBatchId = batchId
                self?.lastSyncCount = count
                self?.lastSyncAt = Date()
            }
        }
        sync.start(intervalSeconds: 5)
        self.syncManager = sync

        let llm = LLMProcessor(eventRepo: eventRepo, llmRepo: llmRepo, userId: user.id)
        llm.onNewResponse = { [weak self] response in
            Task { @MainActor in
                self?.lastLLMResponse = response
            }
        }
        llm.start()
        self.llmProcessor = llm
    }

    private func stopPipelines() {
        randomEngine?.stop(); randomEngine = nil
        syncManager?.stop(); syncManager = nil
        llmProcessor?.stop(); llmProcessor = nil
    }
    
    func createEvent(value: Int, for userId: String) async throws {
        let event = RandomEvent(
            id: UUID().uuidString,
            userId: userId,
            value: value,
            timestamp: Date().timeIntervalSince1970,
            syncStatus: .pending
        )

        try await eventRepo.insert(event)
    }



    func fetchRecentEvents(limit: Int = 60) async -> [RandomEvent] {
        guard let user = currentUser else { return [] }
        return (try? await eventRepo.latest(userId: user.id, limit: limit)) ?? []
    }

    func fetchPendingCount() async -> Int {
        guard let user = currentUser else { return 0 }
        return ((try? await eventRepo.pending(userId: user.id)) ?? []).count
    }
}

