//
//  PracticalTestApp.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//

import SwiftUI

@main
struct PracticalTestApp: App {

    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var appState = AppState()
    @StateObject private var container = AppContainer()


    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environmentObject(container)
                .onAppear {
                    appDelegate.pushManager = appState.pushManager
                    appDelegate.currentUserIdProvider = { appState.currentUser?.id }
                    NetworkMonitor.shared // start
                }
        }
    }
}
