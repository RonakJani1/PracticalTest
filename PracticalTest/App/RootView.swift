//
//  RootView.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//



import SwiftUI


struct RootView: View {
    @EnvironmentObject var container: AppContainer
    @EnvironmentObject var appState: AppState

    var body: some View {
        switch container.state {
        case .loading:
            ProgressView("Preparing database...").padding()

        case .ready:
            if appState.currentUser == nil {
                LoginView()
            } else {
                DashboardView()
            }

        case .failed(let error):
            VStack(spacing: 12) {
                Text("Startup failed")
                Text(String(describing: error)).font(.caption)
            }.padding()
        }
    }
}
