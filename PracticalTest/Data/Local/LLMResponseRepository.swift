//
//  LLMResponseRepository.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//


import Foundation

protocol LLMResponseRepositoryProtocol {
    func save(_ response: LLMResponse) async throws
    func latest(userId: String) async throws -> LLMResponse?
}

actor LLMResponseRepository: LLMResponseRepositoryProtocol {
    private let store: SQLiteStore

    init(store: SQLiteStore) {
        self.store = store
    }

    func save(_ response: LLMResponse) async throws {
        try await store.insertLLMResponse(response)
    }

    func latest(userId: String) async throws -> LLMResponse? {
        try await store.fetchLatestLLMResponse(userId: userId)
    }
}
