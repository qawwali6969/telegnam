//  HiddenChatsManager.swift
//  Telegnam

import Foundation
import Combine

class HiddenChatsManager: ObservableObject {
    static let shared = HiddenChatsManager()

    @Published private(set) var hiddenChatIds: Set<Int64> = []
    @Published private(set) var isHidden: Bool = false

    private let userDefaultsKey = "hiddenChats"
    private var cancellables = Set<AnyCancellable>()

    private init() {
        loadHiddenChats()
    }

    // MARK: - Public Methods

    func hideChat(_ chatId: Int64) {
        hiddenChatIds.insert(chatId)
        saveHiddenChats()
        NotificationCenter.default.post(name: .chatHiddenStatusChanged, object: chatId)
    }

    func unhideChat(_ chatId: Int64) {
        hiddenChatIds.remove(chatId)
        saveHiddenChats()
        NotificationCenter.default.post(name: .chatHiddenStatusChanged, object: chatId)
    }

    func isChatHidden(_ chatId: Int64) -> Bool {
        return hiddenChatIds.contains(chatId) && isHidden
    }

    func hideChats() {
        isHidden = true
        NotificationCenter.default.post(name: .hiddenChatsStateChanged, object: nil)
    }

    func revealChats() {
        isHidden = false
        NotificationCenter.default.post(name: .hiddenChatsStateChanged, object: nil)
    }

    func getAllHiddenChatIds() -> Set<Int64> {
        return hiddenChatIds
    }

    func clearAllHiddenChats() {
        hiddenChatIds.removeAll()
        saveHiddenChats()
        NotificationCenter.default.post(name: .hiddenChatsStateChanged, object: nil)
    }

    // MARK: - Private Methods

    private func loadHiddenChats() {
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let decoded = try? JSONDecoder().decode(Set<Int64>.self, from: data) {
            hiddenChatIds = decoded
        }
    }

    private func saveHiddenChats() {
        if let encoded = try? JSONEncoder().encode(hiddenChatIds) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }
}

// MARK: - Notifications

extension Notification.Name {
    static let chatHiddenStatusChanged = Notification.Name("chatHiddenStatusChanged")
    static let hiddenChatsStateChanged = Notification.Name("hiddenChatsStateChanged")
}
