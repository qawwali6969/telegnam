//  AppState.swift
//  Telegnam

import Foundation
import Combine

class AppState: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var hiddenChatsRevealed: Bool = false
    @Published var currentUser: User?

    private let hiddenChatsManager = HiddenChatsManager.shared
    private let passcodeManager = PasscodeManager.shared
    private let tdLibService = TDLibService.shared

    init() {
        checkAuthenticationStatus()
    }

    func checkAuthenticationStatus() {
        // Check if user is authenticated with Telegram
        isAuthenticated = tdLibService.isAuthenticated
    }

    func hideChatsAutomatically() {
        // Hide chats when app goes to background
        if passcodeManager.isPasscodeSet {
            hiddenChatsRevealed = false
            hiddenChatsManager.hideChats()
        }
    }

    func revealHiddenChats() {
        hiddenChatsRevealed = true
        hiddenChatsManager.revealChats()
    }
}
