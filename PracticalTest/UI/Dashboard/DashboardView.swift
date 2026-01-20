//
//  DashboardView.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//



import SwiftUI
import Combine




struct DashboardView: View {
    @EnvironmentObject private var appState: AppState
    @ObservedObject private var network = NetworkMonitor.shared

    @State private var events: [RandomEvent] = []
    @State private var pendingCount: Int = 0

    private let refreshTimer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            HStack(spacing: 0) {
                leftPanel
                Divider()
                rightPanel
            }
        }
        .onAppear { refresh() }
        .onReceive(refreshTimer) { _ in refresh() }
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button("Enable Push") { appState.requestPushPermission() }
            }
            ToolbarItem(placement: .automatic) {
                Button("Logout") { Task { await appState.logout() } }
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Dashboard")
                    .font(.title).bold()
                Text("Env: \(AppConfig.environment.rawValue)  •  Online: \(network.isOnline ? "Yes" : "No")")
                    .foregroundStyle(.secondary)
            }
            Spacer()
            
            Button {
                Task {
                    guard let userId = appState.currentUser?.id else { return }
                    try? await appState.createEvent(value: Int.random(in: 1...100), for: userId)
                    await appState.refreshDashboard(for: appState.currentUser!)
                }
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
            }
            .buttonStyle(.plain)
            .padding(.trailing, 8)


            VStack(alignment: .trailing, spacing: 4) {
                Text("Pending: \(pendingCount)")
                    .font(.headline)
                if let t = appState.lastSyncAt {
                    Text("Last Sync: \(t.formatted(date: .abbreviated, time: .standard))")
                        .foregroundStyle(.secondary)
                } else {
                    Text("Last Sync: —")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(16)
    }

    private var leftPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            GroupBox("Live Stream (latest 60)") {
                List(events, id: \.id) { e in
                    HStack {
                        Text("#\(e.value)")
                            .frame(width: 80, alignment: .leading)
                        Text(Date(timeIntervalSince1970: e.timestamp).formatted(date: .omitted, time: .standard))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(e.syncStatus == .synced ? "✅" : "⏳")
                    }
                }
                .frame(minHeight: 420)
            }

            if let last = appState.lastGeneratedEvent {
                Text("Last value: \(last.value) at \(Date(timeIntervalSince1970: last.timestamp).formatted(date: .omitted, time: .standard))")
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
    }

    private var rightPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            GroupBox("Latest LLM Response (1/min)") {
                VStack(alignment: .leading, spacing: 8) {
                    if let r = appState.lastLLMResponse {
                        Text(r.responseText)
                            .font(.body)
                        Text("Inputs: \(r.prompt.count)  •  \(Date(timeIntervalSince1970: r.createdAt).formatted(date: .abbreviated, time: .standard))")
                            .foregroundStyle(.secondary)
                            .font(.caption)
                    } else {
                        Text("—")
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 4)
            }

            GroupBox("Push Indicator") {
                if let receipt = appState.pushManager.lastReceipt {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Received: \(receipt.receivedAt.formatted(date: .abbreviated, time: .standard))")
                        Text("BatchId: \(receipt.batchId ?? "—")")
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text("No push received yet")
                        .foregroundStyle(.secondary)
                }
            }

            GroupBox("Sync Status") {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Last batch: \(appState.lastSyncedBatchId ?? "—")")
                    Text("Last uploaded count: \(appState.lastSyncCount)")
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()
        }
        .padding(16)
        .frame(maxWidth: .infinity)
    }

    private func refresh() {
        Task {
            events = await appState.fetchRecentEvents(limit: 60)
            pendingCount = await appState.fetchPendingCount()
        }
    }
}
