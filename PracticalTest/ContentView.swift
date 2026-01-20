//
//  ContentView.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//

import SwiftUI

struct ContentView: View {

    @EnvironmentObject private var appState: AppState

    @State private var events: [RandomEvent] = []
    @State private var isLoading = false
    @State private var errorText: String?

    var body: some View {
        NavigationView {
            List {
                // Latest Event
                Section("Latest") {
                    if let last = appState.lastGeneratedEvent {
                        HStack {
                            Text("Value")
                            Spacer()
                            Text("\(last.value)").font(.headline)
                        }
                        HStack {
                            Text("Time")
                            Spacer()
                            Text(Date(timeIntervalSince1970: last.timestamp).formatted(date: .abbreviated, time: .standard))
                                .foregroundStyle(.secondary)
                        }
                    } else {
                        Text("No event yet").foregroundStyle(.secondary)
                    }
                }

                // Recent Events
                Section("Recent Events") {
                    if isLoading {
                        ProgressView()
                    } else if events.isEmpty {
                        Text("No events yet").foregroundStyle(.secondary)
                    } else {
                        ForEach(events, id: \.id) { e in
                            HStack {
                                Text("#\(e.value)")
                                Spacer()
                                Text(Date(timeIntervalSince1970: e.timestamp).formatted(date: .omitted, time: .standard))
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }

                // Latest LLM
                Section("Latest LLM Response") {
                    if let r = appState.lastLLMResponse {
                        Text(r.responseText)   // ✅ your model uses responseText
                            .textSelection(.enabled)
                    } else {
                        Text("No response yet").foregroundStyle(.secondary)
                    }
                }

                if let errorText {
                    Section("Error") {
                        Text(errorText).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Dashboard")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        Task { await addEvent() }
                    } label: {
                        Label("Add Event", systemImage: "plus")
                    }
                    .disabled(appState.currentUser == nil)
                }

                ToolbarItem(placement: .automatic) {
                    Button("Refresh") {
                        Task { await refresh() }
                    }
                }
            }
            .task {
                await refresh()
            }

            Text("Select an item")
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Actions

    private func refresh() async {
        guard appState.currentUser != nil else { return }
        isLoading = true
        errorText = nil
        defer { isLoading = false }

        let list = await appState.fetchRecentEvents(limit: 60)
        events = list
    }

    private func addEvent() async {
        guard let user = appState.currentUser else { return }
        errorText = nil

        do {
            // If your EventRepository has an insert API, use it:
            // try await appState.eventRepo.insert(userId: user.id, value: Int.random(in: 0...9999))

            // If you DON'T have insert exposed, simplest is: call your existing engine path
            // But since your app already generates automatically, we can just insert directly.
            // I'll assume you have a repository insert method:
            let value = Int.random(in: 0...9999)
            try await appState.createEvent(value: value, for: user.id)

            await refresh()
            await appState.refreshDashboard(for: user)
        } catch {
            errorText = "\(error)"
        }
    }
}
