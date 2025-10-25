//  TelegnamApp.swift
//  Telegnam

import SwiftUI

@main
struct TelegnamApp: App {
    @StateObject private var appState = AppState()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .onChange(of: scenePhase) { oldPhase, newPhase in
                    handleScenePhaseChange(newPhase)
                }
        }
    }

    private func handleScenePhaseChange(_ phase: ScenePhase) {
        switch phase {
        case .background, .inactive:
            // Auto-hide chats when app goes to background
            appState.hideChatsAutomatically()
        case .active:
            // App became active
            break
        @unknown default:
            break
        }
    }
}
