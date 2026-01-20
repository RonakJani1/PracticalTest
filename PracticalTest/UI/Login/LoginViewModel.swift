//
//  LoginViewModel.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//


import Foundation
import SwiftUI
import Combine

@MainActor
final class LoginViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private unowned let appState: AppState

    init(appState: AppState) {
        self.appState = appState
    }

    func signUp() {
        errorMessage = nil
        isLoading = true
        Task {
            do {
                try await appState.signUp(email: email, password: password)
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    func login() {
        errorMessage = nil
        isLoading = true
        Task {
            do {
                try await appState.login(email: email, password: password)
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}
