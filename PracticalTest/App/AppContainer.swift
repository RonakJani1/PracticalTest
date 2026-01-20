//
//  AppContainer.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//



import Foundation
import Combine

@MainActor
final class AppContainer: ObservableObject {

    enum State {
        case loading
        case ready
        case failed(String)
    }

    @Published private(set) var state: State = .loading

    private(set) var store: SQLiteStore?
    private(set) var userRepo: UserRepository?
    private(set) var eventRepo: EventRepository?
    private(set) var llmRepo: LLMResponseRepository?
    private let sessionStore = SessionStore()

    init() {
        Task {
            do {
                let store = try SQLiteStore()
                self.store = store
                self.userRepo = UserRepository(store: store, session: sessionStore)
                self.eventRepo = EventRepository(store: store)
                self.llmRepo = LLMResponseRepository(store: store)

                try await store.migrate()
                self.state = .ready

            } catch {
                self.state = .failed(error.localizedDescription)
            }
        }
    }
}
