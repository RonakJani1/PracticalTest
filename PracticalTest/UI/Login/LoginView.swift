//
//  LoginView.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//


import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var appState: AppState

    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 18) {
            Text("Founding App Demo")
                .font(.largeTitle).bold()

            VStack(alignment: .leading, spacing: 10) {
                TextField("Email", text: $email)
                    .textFieldStyle(.roundedBorder)
                SecureField("Password", text: $password)
                    .textFieldStyle(.roundedBorder)
            }
            .frame(width: 360)

            if let errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
                    .frame(width: 360, alignment: .leading)
            }

            HStack(spacing: 12) {
                Button("Create Account") { signUp() }
                    .disabled(isLoading || email.isEmpty || password.isEmpty)

                Button("Login") { login() }
                    .disabled(isLoading || email.isEmpty || password.isEmpty)
            }

            if isLoading {
                ProgressView()
            }

            Text("Environment: \(AppConfig.environment.rawValue)")
                .foregroundStyle(.secondary)
                .padding(.top, 6)
        }
        .padding(40)
    }

    private func signUp() {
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

    private func login() {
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
