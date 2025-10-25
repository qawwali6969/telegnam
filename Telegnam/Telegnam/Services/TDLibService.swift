//  TDLibService.swift
//  Telegnam

import Foundation
import Combine

class TDLibService: ObservableObject {
    static let shared = TDLibService()

    @Published private(set) var isAuthenticated: Bool = false
    @Published private(set) var authorizationState: AuthorizationState = .waitTdlibParameters
    @Published private(set) var chats: [Chat] = []
    @Published private(set) var users: [Int64: User] = [:]
    @Published private(set) var messages: [Int64: [Message]] = [:] // chatId -> messages
    @Published private(set) var typingUsers: [Int64: Set<Int64>] = [:] // chatId -> Set of userId

    private var cancellables = Set<AnyCancellable>()
    private let client = TDLibClient.shared
    private let hiddenChatsManager = HiddenChatsManager.shared
    private var typingTimers: [Int64: Timer] = [:] // chatId -> Timer

    private init() {
        setupTDLib()
        observeClientUpdates()

        // Check if configured, otherwise use mock data
        if !TelegramConfig.isConfigured {
            print("⚠️ Using mock data - TDLib not configured")
            setupMockData()
        }
    }

    private func setupTDLib() {
        client.start()
    }

    private func observeClientUpdates() {
        // Observe authorization state changes
        client.$authorizationState
            .sink { [weak self] state in
                self?.handleAuthorizationStateChange(state)
            }
            .store(in: &cancellables)

        // Observe authentication status
        client.$isAuthenticated
            .assign(to: &$isAuthenticated)
    }

    private func handleAuthorizationStateChange(_ state: TDAuthorizationState) {
        switch state {
        case .waitTdlibParameters:
            authorizationState = .waitTdlibParameters
        case .waitPhoneNumber:
            authorizationState = .waitPhoneNumber
        case .waitCode, .waitEmailCode, .waitOtherDeviceConfirmation:
            authorizationState = .waitCode
        case .waitPassword:
            authorizationState = .waitPassword
        case .ready:
            authorizationState = .ready
            loadInitialData()
        case .loggingOut:
            authorizationState = .loggingOut
        case .closing:
            authorizationState = .closing
        case .closed:
            authorizationState = .closed
        default:
            break
        }
    }

    private func loadInitialData() {
        loadChats()
        loadCurrentUser()
        ensureSavedMessagesChat()
    }

    // MARK: - Authentication

    func setAuthenticationPhoneNumber(_ phoneNumber: String) {
        let query = TDSetAuthenticationPhoneNumberQuery(phoneNumber: phoneNumber)
        client.send(query: query) { result in
            switch result {
            case .success:
                print("✅ Phone number sent")
            case .failure(let error):
                print("❌ Failed to send phone number: \(error)")
            }
        }
    }

    func setAuthenticationCode(_ code: String) {
        let query = TDCheckAuthenticationCodeQuery(code: code)
        client.send(query: query) { result in
            switch result {
            case .success:
                print("✅ Code verified")
            case .failure(let error):
                print("❌ Failed to verify code: \(error)")
            }
        }
    }

    func setPassword(_ password: String) {
        let query = TDCheckAuthenticationPasswordQuery(password: password)
        client.send(query: query) { result in
            switch result {
            case .success:
                print("✅ Password verified")
            case .failure(let error):
                print("❌ Failed to verify password: \(error)")
            }
        }
    }

    func logout() {
        // Send logout request to TDLib
        // client.send(query: LogOutQuery())
        isAuthenticated = false
        chats = []
        users = [:]
        messages = [:]
    }

    private func loadCurrentUser() {
        // Load current user info from TDLib
        // For now, use mock data if available
        if let firstUser = users.values.first {
            print("✅ Current user loaded: \(firstUser.fullName)")
        }
    }

    // MARK: - Chat Operations

    func loadChats(limit: Int32 = 20) {
        let query = TDGetChatsQuery(limit: limit)
        client.send(query: query) { [weak self] result in
            guard let self = self else { return }

            switch result {
            case .success(let response):
                // Parse chats from response
                // self.parseAndStoreChats(response)
                print("✅ Chats loaded")
            case .failure(let error):
                print("❌ Failed to load chats: \(error)")
            }
        }
    }

    func getChat(byId chatId: Int64) -> Chat? {
        return chats.first { $0.id == chatId }
    }

    func archiveChat(_ chatId: Int64) {
        guard let chatIndex = chats.firstIndex(where: { $0.id == chatId }) else {
            print("⚠️ Chat not found for archiving: \(chatId)")
            return
        }

        var updatedChat = chats[chatIndex]
        updatedChat.isArchived = true
        chats[chatIndex] = updatedChat

        print("📦 Archived chat: \(updatedChat.title)")

        // TODO: Archive via TDLib when integrated
        // let query = TDSetChatFolderQuery(chatId: chatId, folderId: 1) // 1 = Archive
        // client.send(query: query)
    }

    func unarchiveChat(_ chatId: Int64) {
        guard let chatIndex = chats.firstIndex(where: { $0.id == chatId }) else {
            print("⚠️ Chat not found for unarchiving: \(chatId)")
            return
        }

        var updatedChat = chats[chatIndex]
        updatedChat.isArchived = false
        chats[chatIndex] = updatedChat

        print("📤 Unarchived chat: \(updatedChat.title)")

        // TODO: Unarchive via TDLib when integrated
        // let query = TDSetChatFolderQuery(chatId: chatId, folderId: 0) // 0 = Main
        // client.send(query: query)
    }

    func getArchivedChats() -> [Chat] {
        return chats.filter { $0.isArchived }
    }

    func loadChatHistory(chatId: Int64, fromMessageId: Int64? = nil, limit: Int32 = 50, completion: @escaping ([Message]) -> Void) {
        // Check if chat is hidden and chats are not revealed
        if hiddenChatsManager.isChatHidden(chatId) {
            completion([])
            return
        }

        // If fromMessageId is provided, load older messages (for pagination)
        if let fromMessageId = fromMessageId {
            // For mock data, generate some older messages
            generateOlderMessages(chatId: chatId, beforeMessageId: fromMessageId, limit: Int(limit), completion: completion)
        } else {
            // Load from local cache first (initial load)
            if let cachedMessages = messages[chatId] {
                completion(cachedMessages)
            } else {
                // Generate initial messages for mock data
                generateInitialMessages(chatId: chatId, limit: Int(limit), completion: completion)
            }
        }

        // TODO: Load from TDLib when integrated
        // let query = TDGetChatHistoryQuery(chatId: chatId, fromMessageId: fromMessageId ?? 0, limit: limit)
        // client.send(query: query) { result in
        //     switch result {
        //     case .success(let messages):
        //         completion(messages)
        //     case .failure(let error):
        //         print("❌ Failed to load chat history: \(error)")
        //         completion([])
        //     }
        // }
    }

    func sendMessage(to chatId: Int64, text: String) {
        guard !text.isEmpty else { return }

        let query = TDSendMessageQuery(chatId: chatId, text: text)
        client.send(query: query) { [weak self] result in
            switch result {
            case .success:
                print("✅ Message sent to chat \(chatId)")
                // Add message to local cache
                self?.addMessageToCache(chatId: chatId, text: text, isOutgoing: true)
            case .failure(let error):
                print("❌ Failed to send message: \(error)")
            }
        }
    }

    func sendMessageToSavedMessages(_ text: String) {
        // Saved Messages is a special chat with yourself
        // Chat ID for Saved Messages is usually the current user's ID
        guard let currentUser = getCurrentUser() else {
            print("❌ No current user found")
            return
        }

        // Ensure Saved Messages chat exists
        ensureSavedMessagesChat()

        sendMessage(to: currentUser.id, text: text)
        print("📱 Sending to Saved Messages: \(text)")
    }

    func getSavedMessagesChat() -> Chat? {
        guard let currentUser = getCurrentUser() else { return nil }
        return chats.first { $0.id == currentUser.id }
    }

    func createPrivateChat(with user: User) {
        // Check if chat already exists
        if chats.contains(where: {
            if case .privateChat(let userId) = $0.type {
                return userId == user.id
            }
            return false
        }) {
            print("⚠️ Chat with user \(user.id) already exists")
            return
        }

        // Create new chat
        let newChat = Chat(
            id: user.id,
            title: user.displayName,
            type: .privateChat(userId: user.id),
            photo: user.profilePhoto,
            lastMessage: nil,
            unreadCount: 0,
            isPinned: false,
            isMuted: false,
            isHidden: false,
            members: nil
        )

        // Add to chats list
        chats.insert(newChat, at: 0)

        print("✅ Created chat with \(user.displayName)")

        // TODO: Create via TDLib when integrated
        // let query = TDCreatePrivateChatQuery(userId: user.id)
        // client.send(query: query) { ... }
    }

    private func ensureSavedMessagesChat() {
        guard let currentUser = getCurrentUser() else { return }

        // Check if Saved Messages chat already exists
        if chats.contains(where: { $0.id == currentUser.id }) {
            return
        }

        // Create Saved Messages chat
        let savedMessagesChat = Chat(
            id: currentUser.id,
            title: "Saved Messages",
            type: .privateChat(userId: currentUser.id),
            photo: nil,
            lastMessage: nil,
            unreadCount: 0,
            isPinned: false,
            isMuted: false,
            isHidden: false,
            members: nil
        )

        // Insert at the beginning
        chats.insert(savedMessagesChat, at: 0)
        print("✅ Created Saved Messages chat")
    }

    func sendPhotoMessage(to chatId: Int64, photoPath: String, caption: String? = nil) {
        print("📷 Sending photo to chat \(chatId): \(photoPath)")

        // Optimistically add message to cache
        addPhotoMessageToCache(chatId: chatId, photoPath: photoPath, caption: caption)

        // TODO: Send via TDLib when integrated
        // let query = TDSendPhotoMessageQuery(chatId: chatId, photoPath: photoPath, caption: caption)
        // client.send(query: query) { result in
        //     switch result {
        //     case .success:
        //         print("✅ Photo sent successfully")
        //     case .failure(let error):
        //         print("❌ Failed to send photo: \(error)")
        //     }
        // }
    }

    func sendVideoMessage(to chatId: Int64, videoPath: String, caption: String? = nil) {
        print("🎥 Sending video to chat \(chatId): \(videoPath)")

        // Optimistically add message to cache
        addVideoMessageToCache(chatId: chatId, videoPath: videoPath, caption: caption)

        // TODO: Send via TDLib when integrated
        // let query = TDSendVideoMessageQuery(chatId: chatId, videoPath: videoPath, caption: caption)
        // client.send(query: query)
    }

    func sendVoiceMessage(to chatId: Int64, voicePath: String) {
        print("🎤 Sending voice message to chat \(chatId): \(voicePath)")

        // Optimistically add message to cache
        addVoiceMessageToCache(chatId: chatId, voicePath: voicePath)

        // TODO: Send via TDLib when integrated
        // let query = TDSendVoiceMessageQuery(chatId: chatId, voicePath: voicePath)
        // client.send(query: query)
    }

    func forwardMessage(message: Message, toChatId: Int64, caption: String? = nil) {
        print("📤 Forwarding message \(message.id) from chat \(message.chatId) to chat \(toChatId)")

        // Create forward info
        let forwardInfo = ForwardInfo(
            origin: .user(userId: message.senderId),
            date: message.date,
            fromChatId: message.chatId,
            fromMessageId: message.id
        )

        // Create forwarded message for local cache
        let forwardedMessage = Message(
            id: Int64.random(in: 1000...9999999),
            chatId: toChatId,
            senderId: getCurrentUser()?.id ?? 0,
            content: message.content,
            date: Date(),
            isOutgoing: true,
            isRead: false,
            replyToMessageId: nil,
            forwardInfo: forwardInfo
        )

        // Add to cache immediately (optimistic update)
        appendMessageToCache(forwardedMessage)

        // Update target chat's last message
        if let chatIndex = chats.firstIndex(where: { $0.id == toChatId }) {
            var updatedChat = chats[chatIndex]
            updatedChat.lastMessage = forwardedMessage
            chats[chatIndex] = updatedChat
        }

        // TODO: Send via TDLib when integrated
        // let query = TDForwardMessagesQuery(
        //     chatId: toChatId,
        //     fromChatId: message.chatId,
        //     messageIds: [message.id],
        //     sendCopy: false,
        //     removeCaption: caption != nil
        // )
        // client.send(query: query) { result in
        //     switch result {
        //     case .success:
        //         print("✅ Message forwarded successfully")
        //     case .failure(let error):
        //         print("❌ Failed to forward message: \(error)")
        //     }
        // }

        print("✅ Message forwarded to local cache (awaiting TDLib integration)")
    }

    func editMessage(chatId: Int64, messageId: Int64, newText: String) {
        print("✏️ Editing message \(messageId) in chat \(chatId)")

        // Update message in local cache
        if var chatMessages = messages[chatId],
           let messageIndex = chatMessages.firstIndex(where: { $0.id == messageId }) {

            var updatedMessage = chatMessages[messageIndex]

            // Update content
            updatedMessage.content = .text(newText)

            // Mark as edited
            updatedMessage.editDate = Date()

            // Update in array
            chatMessages[messageIndex] = updatedMessage
            messages[chatId] = chatMessages

            // Update last message if this was the last message
            if let chatIndex = chats.firstIndex(where: { $0.id == chatId }),
               chats[chatIndex].lastMessage?.id == messageId {
                var updatedChat = chats[chatIndex]
                updatedChat.lastMessage = updatedMessage
                chats[chatIndex] = updatedChat
            }

            print("✅ Message edited in local cache")
        }

        // TODO: Send via TDLib when integrated
        // let query = TDEditMessageTextQuery(
        //     chatId: chatId,
        //     messageId: messageId,
        //     text: newText
        // )
        // client.send(query: query) { result in
        //     switch result {
        //     case .success:
        //         print("✅ Message edited successfully")
        //     case .failure(let error):
        //         print("❌ Failed to edit message: \(error)")
        //     }
        // }
    }

    func togglePinMessage(chatId: Int64, messageId: Int64) {
        print("📌 Toggling pin for message \(messageId) in chat \(chatId)")

        // Update message in local cache
        if var chatMessages = messages[chatId],
           let messageIndex = chatMessages.firstIndex(where: { $0.id == messageId }) {

            var updatedMessage = chatMessages[messageIndex]

            // Toggle pin status
            updatedMessage.isPinned.toggle()
            let isPinned = updatedMessage.isPinned

            // Update in array
            chatMessages[messageIndex] = updatedMessage
            messages[chatId] = chatMessages

            print("✅ Message \(isPinned ? "pinned" : "unpinned") in local cache")
        }

        // TODO: Send via TDLib when integrated
        // let query = TDPinChatMessageQuery(
        //     chatId: chatId,
        //     messageId: messageId,
        //     disableNotification: false,
        //     onlyForSelf: false
        // )
        // client.send(query: query) { result in
        //     switch result {
        //     case .success:
        //         print("✅ Message pinned/unpinned successfully")
        //     case .failure(let error):
        //         print("❌ Failed to pin/unpin message: \(error)")
        //     }
        // }
    }

    func getPinnedMessage(for chatId: Int64) -> Message? {
        guard let chatMessages = messages[chatId] else { return nil }
        return chatMessages.first { $0.isPinned }
    }

    func toggleReaction(chatId: Int64, messageId: Int64, emoji: String) {
        print("👍 Toggling reaction \(emoji) for message \(messageId) in chat \(chatId)")

        // Update message in local cache
        if var chatMessages = messages[chatId],
           let messageIndex = chatMessages.firstIndex(where: { $0.id == messageId }) {

            var updatedMessage = chatMessages[messageIndex]

            // Check if reaction already exists
            if let reactionIndex = updatedMessage.reactions.firstIndex(where: { $0.emoji == emoji }) {
                var existingReaction = updatedMessage.reactions[reactionIndex]

                if existingReaction.isChosen {
                    // Remove user's reaction
                    existingReaction.count -= 1
                    existingReaction.isChosen = false

                    if existingReaction.count == 0 {
                        // Remove reaction entirely if no one has reacted
                        updatedMessage.reactions.remove(at: reactionIndex)
                    } else {
                        updatedMessage.reactions[reactionIndex] = existingReaction
                    }
                } else {
                    // Add user's reaction
                    existingReaction.count += 1
                    existingReaction.isChosen = true
                    updatedMessage.reactions[reactionIndex] = existingReaction
                }
            } else {
                // Add new reaction
                let newReaction = MessageReaction(emoji: emoji, count: 1, isChosen: true)
                updatedMessage.reactions.append(newReaction)
            }

            // Update in array
            chatMessages[messageIndex] = updatedMessage
            messages[chatId] = chatMessages

            print("✅ Reaction toggled in local cache")
        }

        // TODO: Send via TDLib when integrated
        // let query = TDSetMessageReactionQuery(
        //     chatId: chatId,
        //     messageId: messageId,
        //     reaction: emoji
        // )
        // client.send(query: query) { result in
        //     switch result {
        //     case .success:
        //         print("✅ Reaction set successfully")
        //     case .failure(let error):
        //         print("❌ Failed to set reaction: \(error)")
        //     }
        // }
    }

    private func addMessageToCache(chatId: Int64, text: String, isOutgoing: Bool) {
        let message = Message(
            id: Int64.random(in: 1000...9999999),
            chatId: chatId,
            senderId: isOutgoing ? (getCurrentUser()?.id ?? 0) : chatId,
            content: .text(text),
            date: Date(),
            isOutgoing: isOutgoing,
            isRead: isOutgoing,
            replyToMessageId: nil,
            forwardInfo: nil
        )

        appendMessageToCache(message, chatId: chatId)
    }

    private func addPhotoMessageToCache(chatId: Int64, photoPath: String, caption: String?) {
        let message = Message(
            id: Int64.random(in: 1000...9999999),
            chatId: chatId,
            senderId: getCurrentUser()?.id ?? 0,
            content: .photo(PhotoContent(
                fileId: photoPath,
                width: 0,
                height: 0,
                caption: caption
            )),
            date: Date(),
            isOutgoing: true,
            isRead: false,
            replyToMessageId: nil,
            forwardInfo: nil
        )

        appendMessageToCache(message, chatId: chatId)
    }

    private func addVideoMessageToCache(chatId: Int64, videoPath: String, caption: String?) {
        let message = Message(
            id: Int64.random(in: 1000...9999999),
            chatId: chatId,
            senderId: getCurrentUser()?.id ?? 0,
            content: .video(VideoContent(
                fileId: videoPath,
                duration: 0,
                width: 0,
                height: 0,
                caption: caption
            )),
            date: Date(),
            isOutgoing: true,
            isRead: false,
            replyToMessageId: nil,
            forwardInfo: nil
        )

        appendMessageToCache(message, chatId: chatId)
    }

    private func addVoiceMessageToCache(chatId: Int64, voicePath: String) {
        let message = Message(
            id: Int64.random(in: 1000...9999999),
            chatId: chatId,
            senderId: getCurrentUser()?.id ?? 0,
            content: .voice(VoiceContent(
                fileId: voicePath,
                duration: 0,
                waveform: nil
            )),
            date: Date(),
            isOutgoing: true,
            isRead: false,
            replyToMessageId: nil,
            forwardInfo: nil
        )

        appendMessageToCache(message, chatId: chatId)
    }

    private func appendMessageToCache(_ message: Message, chatId: Int64) {
        if messages[chatId] != nil {
            messages[chatId]?.append(message)
        } else {
            messages[chatId] = [message]
        }

        // Update chat's last message
        if let chatIndex = chats.firstIndex(where: { $0.id == chatId }) {
            var updatedChat = chats[chatIndex]
            updatedChat.lastMessage = message
            chats[chatIndex] = updatedChat

            // Move chat to top
            let chat = chats.remove(at: chatIndex)
            chats.insert(chat, at: 0)
        }
    }

    private func generateInitialMessages(chatId: Int64, limit: Int, completion: @escaping ([Message]) -> Void) {
        // Generate some initial mock messages if none exist
        var generatedMessages: [Message] = []

        for i in 0..<min(limit, 20) {
            var linkPreview: LinkPreview? = nil

            // Add link previews to some messages
            if i == 5 {
                linkPreview = LinkPreview(
                    url: "https://github.com/example/awesome-project",
                    title: "Awesome iOS Development Tools",
                    description: "A curated list of awesome iOS development tools, libraries and resources that help developers build better apps.",
                    imageUrl: "https://example.com/image.jpg",
                    siteName: "GitHub"
                )
            } else if i == 10 {
                linkPreview = LinkPreview(
                    url: "https://www.youtube.com/watch?v=example",
                    title: "Interesting Video Title That Shows How Link Previews Work",
                    description: "This video demonstrates various features and capabilities in a comprehensive way.",
                    imageUrl: "https://example.com/video-thumb.jpg",
                    siteName: "YouTube"
                )
            } else if i == 15 {
                linkPreview = LinkPreview(
                    url: "https://example.com/article",
                    title: "Example Article",
                    description: nil,
                    imageUrl: nil,
                    siteName: "Example"
                )
            }

            let messageText = linkPreview != nil ? "Check out this link: \(linkPreview!.url)" : "Message \(i + 1)"

            let message = Message(
                id: Int64(1000 + i),
                chatId: chatId,
                senderId: i % 2 == 0 ? chatId : (getCurrentUser()?.id ?? 0),
                content: .text(messageText),
                date: Date().addingTimeInterval(TimeInterval(-i * 60)),
                isOutgoing: i % 2 != 0,
                isRead: true,
                replyToMessageId: nil,
                forwardInfo: nil,
                linkPreview: linkPreview
            )
            generatedMessages.insert(message, at: 0)
        }

        messages[chatId] = generatedMessages
        completion(generatedMessages)
    }

    private func generateOlderMessages(chatId: Int64, beforeMessageId: Int64, limit: Int, completion: @escaping ([Message]) -> Void) {
        // Simulate loading older messages with a small delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else {
                completion([])
                return
            }

            // Generate older messages with IDs less than beforeMessageId
            var olderMessages: [Message] = []
            let startId = beforeMessageId - Int64(limit)

            // Limit pagination - only generate if there's room for older messages
            guard startId > 0 else {
                completion([])
                return
            }

            for i in 0..<limit {
                let messageId = startId + Int64(i)
                if messageId < beforeMessageId {
                    let message = Message(
                        id: messageId,
                        chatId: chatId,
                        senderId: i % 2 == 0 ? chatId : (self.getCurrentUser()?.id ?? 0),
                        content: .text("Older message \(messageId)"),
                        date: Date().addingTimeInterval(TimeInterval(-messageId * 60)),
                        isOutgoing: i % 2 != 0,
                        isRead: true,
                        replyToMessageId: nil,
                        forwardInfo: nil
                    )
                    olderMessages.append(message)
                }
            }

            // Add to cache
            if var existingMessages = self.messages[chatId] {
                existingMessages.insert(contentsOf: olderMessages, at: 0)
                self.messages[chatId] = existingMessages
            }

            completion(olderMessages)
        }
    }

    // MARK: - User Operations

    func getUser(byId userId: Int64) -> User? {
        return users[userId]
    }

    func getCurrentUser() -> User? {
        // Return current authenticated user
        return users.values.first
    }

    // MARK: - Typing Indicator

    func setTyping(in chatId: Int64, isTyping: Bool) {
        // Send typing status to TDLib
        // TODO: Implement with TDLib
        // let query = TDSendChatActionQuery(chatId: chatId, action: isTyping ? .typing : .cancel)
        // client.send(query: query)

        print("⌨️ Typing status for chat \(chatId): \(isTyping)")
    }

    func isUserTyping(in chatId: Int64) -> Bool {
        guard let typingSet = typingUsers[chatId] else {
            return false
        }
        return !typingSet.isEmpty
    }

    func simulateTyping(in chatId: Int64, userId: Int64) {
        // Simulate user typing (for demo purposes)
        if typingUsers[chatId] == nil {
            typingUsers[chatId] = []
        }
        typingUsers[chatId]?.insert(userId)

        // Cancel existing timer
        typingTimers[chatId]?.invalidate()

        // Auto-clear after 5 seconds
        typingTimers[chatId] = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: false) { [weak self] _ in
            self?.typingUsers[chatId]?.remove(userId)
            if self?.typingUsers[chatId]?.isEmpty == true {
                self?.typingUsers[chatId] = nil
            }
        }
    }

    // MARK: - Mock Data (for development)

    private func setupMockData() {
        // Create mock users
        let user1 = User(
            id: 1,
            firstName: "John",
            lastName: "Doe",
            username: "johndoe",
            phoneNumber: "+1234567890",
            bio: "Hey there! I'm using Telegram",
            profilePhoto: nil,
            isContact: true,
            isMutualContact: true,
            isVerified: false,
            isPremium: false,
            status: .online
        )

        let user2 = User(
            id: 2,
            firstName: "Alice",
            lastName: "Smith",
            username: "alice",
            phoneNumber: "+0987654321",
            bio: nil,
            profilePhoto: nil,
            isContact: true,
            isMutualContact: true,
            isVerified: true,
            isPremium: true,
            status: .offline(lastSeen: Date().addingTimeInterval(-3600))
        )

        users[1] = user1
        users[2] = user2

        // Create mock chats
        let chat1 = Chat(
            id: 1,
            title: "John Doe",
            type: .privateChat(userId: 1),
            photo: nil,
            lastMessage: Message(
                id: 1,
                chatId: 1,
                senderId: 1,
                content: .text("Hey, how are you?"),
                date: Date().addingTimeInterval(-300),
                isOutgoing: false,
                isRead: true,
                replyToMessageId: nil,
                forwardInfo: nil
            ),
            unreadCount: 0,
            isPinned: false,
            isMuted: false,
            isHidden: false,
            members: nil
        )

        let chat2 = Chat(
            id: 2,
            title: "Alice Smith",
            type: .privateChat(userId: 2),
            photo: nil,
            lastMessage: Message(
                id: 2,
                chatId: 2,
                senderId: 2,
                content: .text("Can we meet tomorrow?"),
                date: Date().addingTimeInterval(-1800),
                isOutgoing: false,
                isRead: false,
                replyToMessageId: nil,
                forwardInfo: nil
            ),
            unreadCount: 1,
            isPinned: true,
            isMuted: false,
            isHidden: false,
            members: nil
        )

        let chat3 = Chat(
            id: 3,
            title: "Dev Team",
            type: .group(groupId: 3),
            photo: nil,
            lastMessage: Message(
                id: 3,
                chatId: 3,
                senderId: 1,
                content: .text("Meeting at 3 PM"),
                date: Date().addingTimeInterval(-7200),
                isOutgoing: true,
                isRead: true,
                replyToMessageId: nil,
                forwardInfo: nil
            ),
            unreadCount: 5,
            isPinned: false,
            isMuted: false,
            isHidden: false,
            members: [user1, user2]
        )

        // Create an archived chat
        let chat4 = Chat(
            id: 4,
            title: "Old Project Chat",
            type: .group(groupId: 4),
            photo: nil,
            lastMessage: Message(
                id: 4,
                chatId: 4,
                senderId: 1,
                content: .text("Project completed successfully!"),
                date: Date().addingTimeInterval(-86400), // 1 day ago
                isOutgoing: true,
                isRead: true,
                replyToMessageId: nil,
                forwardInfo: nil
            ),
            unreadCount: 0,
            isPinned: false,
            isMuted: false,
            isHidden: false,
            isArchived: true, // This chat is archived
            members: [user1, user2]
        )

        chats = [chat1, chat2, chat3, chat4]
        isAuthenticated = true

        // Create current user for Saved Messages
        let currentUser = User(
            id: 999,
            firstName: "Me",
            lastName: "",
            username: "me",
            phoneNumber: "+1111111111",
            bio: "This is me",
            profilePhoto: nil,
            isContact: false,
            isMutualContact: false,
            isVerified: false,
            isPremium: false,
            status: .online
        )
        users[999] = currentUser

        // Create Saved Messages chat
        ensureSavedMessagesChat()
    }
}

enum AuthorizationState {
    case waitTdlibParameters
    case waitPhoneNumber
    case waitCode
    case waitPassword
    case ready
    case loggingOut
    case closing
    case closed
}
