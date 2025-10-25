//  ChatView.swift
//  Telegnam

import SwiftUI

struct ChatView: View {
    let chat: Chat
    @State private var messageText: String = ""
    @State private var messages: [Message] = []
    @State private var isLoadingMessages = false
    @State private var showMediaPicker = false
    @State private var replyingTo: Message?
    @State private var showForwardSheet = false
    @State private var messagesToForward: [Message] = []
    @State private var isSelectionMode = false
    @State private var selectedMessageIds: Set<Int64> = []
    @State private var isRecordingVoice = false
    @State private var showMediaViewer = false
    @State private var mediaViewerMessage: Message?
    @State private var isLoadingHistory = false
    @State private var hasMoreMessages = true
    @StateObject private var hiddenChatsManager = HiddenChatsManager.shared
    @StateObject private var tdLibService = TDLibService.shared

    var body: some View {
        VStack(spacing: 0) {
            // Pinned message banner
            if let pinnedMessage = tdLibService.getPinnedMessage(for: chat.id) {
                PinnedMessageBanner(message: pinnedMessage) {
                    // Scroll to pinned message
                    // TODO: Implement scroll to message
                } onClose: {
                    // Unpin message
                    tdLibService.togglePinMessage(chatId: chat.id, messageId: pinnedMessage.id)
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }

            // Messages list
            ScrollViewReader { scrollProxy in
                ScrollView {
                    if shouldShowEmptyState {
                        // Empty chat state for hidden chats
                        VStack(spacing: 16) {
                            Spacer()

                            Image(systemName: "message")
                                .font(.system(size: 64))
                                .foregroundColor(.secondary.opacity(0.5))

                            Text("No messages here yet...")
                                .font(TelegramFonts.title)
                                .foregroundColor(TelegramColors.secondaryText)

                            Text("Send a message to start the conversation")
                                .font(TelegramFonts.subheadline)
                                .foregroundColor(TelegramColors.secondaryText)
                                .multilineTextAlignment(.center)

                            Spacer()
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        LazyVStack(spacing: TelegramSpacing.xs) {
                            // Loading indicator at top
                            if isLoadingHistory {
                                HStack {
                                    Spacer()
                                    ProgressView()
                                        .padding()
                                    Spacer()
                                }
                                .id("loading")
                            }

                            ForEach(Array(messages.enumerated()), id: \.element.id) { index, message in
                                Group {
                                    if isSelectionMode {
                                        // In selection mode, show messages without swipe gesture
                                        MessageBubble(
                                            message: message,
                                            onForward: { handleForward(message: message) },
                                            onMediaTap: { handleMediaTap(message: message) },
                                            isSelectionMode: isSelectionMode,
                                            isSelected: selectedMessageIds.contains(message.id),
                                            onLongPress: { enterSelectionMode(with: message.id) },
                                            onToggleSelection: { toggleMessageSelection(message.id) }
                                        )
                                    } else {
                                        // Normal mode with swipe-to-reply
                                        SwipeableMessageView(message: message, onReply: {
                                            handleReply(to: message)
                                        }) {
                                            MessageBubble(
                                                message: message,
                                                onForward: { handleForward(message: message) },
                                                onMediaTap: { handleMediaTap(message: message) },
                                                isSelectionMode: isSelectionMode,
                                                isSelected: selectedMessageIds.contains(message.id),
                                                onLongPress: { enterSelectionMode(with: message.id) },
                                                onToggleSelection: { toggleMessageSelection(message.id) }
                                            )
                                        }
                                    }
                                }
                                .id(message.id)
                                .onAppear {
                                    // Load more when first message appears
                                    if index == 0 && hasMoreMessages && !isLoadingHistory {
                                        loadMoreMessages()
                                    }
                                }
                            }
                    }
                    .padding(.horizontal, TelegramSpacing.sm)
                    .padding(.vertical, TelegramSpacing.md)
                }
            }
            .background(Color.chatBackground)

            // Reply preview
            if let replyMessage = replyingTo {
                ReplyPreviewView(message: replyMessage) {
                    replyingTo = nil
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            // Input bar, Voice recording, or Selection toolbar
            if isRecordingVoice {
                VoiceRecordingView(
                    onSend: { url in
                        sendVoiceMessage(url: url)
                    },
                    onCancel: {
                        isRecordingVoice = false
                    }
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
            } else if isSelectionMode {
                SelectionToolbar(
                    selectedCount: selectedMessageIds.count,
                    onDelete: deleteSelectedMessages,
                    onForward: forwardSelectedMessages,
                    onCancel: exitSelectionMode
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                VStack(spacing: 0) {
                    HStack(spacing: TelegramSpacing.sm) {
                    // Attach button
                    Button(action: { showMediaPicker = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(TelegramColors.blue)
                    }

                    // Text field
                    TextField("Message", text: $messageText, axis: .vertical)
                        .padding(.horizontal, TelegramSpacing.md)
                        .padding(.vertical, TelegramSpacing.sm)
                        .background(TelegramColors.cardBackground)
                        .cornerRadius(TelegramRadius.lg)
                        .overlay(
                            RoundedRectangle(cornerRadius: TelegramRadius.lg)
                                .stroke(TelegramColors.separator, lineWidth: 0.5)
                        )
                        .submitLabel(.send)
                        .onSubmit {
                            sendMessage()
                        }

                    // Send/Voice button
                    if !messageText.isEmpty {
                        Button(action: sendMessage) {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(TelegramColors.blue)
                        }
                        .transition(.scale.combined(with: .opacity))
                    } else {
                        Image(systemName: "mic.fill")
                            .font(.system(size: 24))
                            .foregroundColor(TelegramColors.blue)
                            .onLongPressGesture(minimumDuration: 0.3) {
                                // Starts after 0.3s hold
                            } onPressingChanged: { isPressing in
                                if isPressing {
                                    startVoiceRecording()
                                } else if isRecordingVoice {
                                    stopVoiceRecording()
                                }
                            }
                            .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .padding(.horizontal, TelegramSpacing.md)
                    .padding(.vertical, TelegramSpacing.sm)
                }
                .background(
                    TelegramColors.cardBackground
                        .shadow(color: TelegramShadows.card(), radius: 8, y: -2)
                )
                .animation(TelegramAnimations.quick, value: messageText.isEmpty)
                .animation(TelegramAnimations.smooth, value: replyingTo != nil)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                ChatTitleView(
                    chat: chat,
                    isTyping: tdLibService.isUserTyping(in: chat.id)
                )
            }

            ToolbarItem(placement: .navigationBarTrailing) {
                if isSelectionMode {
                    Button("Cancel") {
                        exitSelectionMode()
                    }
                    .foregroundColor(TelegramColors.blue)
                } else {
                    // Show user profile for private chats, chat profile for groups
                    if case .privateChat(let userId) = chat.type,
                       let user = tdLibService.getUser(byId: userId) {
                        NavigationLink(destination: UserProfileView(user: user)) {
                            Image(systemName: "info.circle")
                                .foregroundColor(TelegramColors.blue)
                        }
                    } else {
                        NavigationLink(destination: ChatProfileView(chat: chat)) {
                            Image(systemName: "info.circle")
                                .foregroundColor(TelegramColors.blue)
                        }
                    }
                }
            }

            ToolbarItem(placement: .navigationBarLeading) {
                if isSelectionMode {
                    Text("\(selectedMessageIds.count) selected")
                        .font(TelegramFonts.caption)
                        .foregroundColor(TelegramColors.secondaryText)
                }
            }
        }
        .onAppear {
            loadMessages()
            // Simulate typing for demo (remove in production)
            simulateTypingForDemo()
        }
        .onChange(of: messageText) { oldValue, newValue in
            handleTypingStatus(newValue)
        }
        .sheet(isPresented: $showMediaPicker) {
            MediaPickerView(chatId: chat.id, isPresented: $showMediaPicker)
        }
        .sheet(isPresented: $showForwardSheet) {
            ForwardMessageView(messages: messagesToForward, isPresented: $showForwardSheet)
        }
        .fullScreenCover(isPresented: $showMediaViewer) {
            if let message = mediaViewerMessage {
                MediaViewerView(message: message, isPresented: $showMediaViewer)
            }
        }
    }

    private var shouldShowEmptyState: Bool {
        // Show empty state if chat is hidden and hidden chats are not revealed
        return hiddenChatsManager.isChatHidden(chat.id) && messages.isEmpty
    }

    private func loadMessages() {
        isLoadingMessages = true

        tdLibService.loadChatHistory(chatId: chat.id) { loadedMessages in
            DispatchQueue.main.async {
                if !loadedMessages.isEmpty {
                    self.messages = loadedMessages
                } else if let lastMessage = chat.lastMessage, !hiddenChatsManager.isChatHidden(chat.id) {
                    // Fallback to last message if no history loaded
                    self.messages = [lastMessage]
                }
                self.isLoadingMessages = false
            }
        }
    }

    private func loadMoreMessages() {
        guard !isLoadingHistory, hasMoreMessages else { return }
        guard let oldestMessage = messages.first else { return }

        isLoadingHistory = true

        // Load older messages
        tdLibService.loadChatHistory(chatId: chat.id, fromMessageId: oldestMessage.id, limit: 20) { olderMessages in
            DispatchQueue.main.async {
                if olderMessages.isEmpty {
                    self.hasMoreMessages = false
                } else {
                    // Prepend older messages
                    self.messages.insert(contentsOf: olderMessages, at: 0)
                }
                self.isLoadingHistory = false
            }
        }
    }

    private func sendMessage() {
        guard !messageText.isEmpty else { return }

        let textToSend = messageText
        let replyToId = replyingTo?.id
        messageText = ""
        replyingTo = nil

        // Optimistically add message to UI
        let optimisticMessage = Message(
            id: Int64.random(in: 1000...9999999),
            chatId: chat.id,
            senderId: tdLibService.getCurrentUser()?.id ?? 0,
            content: .text(textToSend),
            date: Date(),
            isOutgoing: true,
            isRead: false,
            replyToMessageId: replyToId,
            forwardInfo: nil
        )
        messages.append(optimisticMessage)

        // Send via TDLib
        tdLibService.sendMessage(to: chat.id, text: textToSend)
    }

    private func handleReply(to message: Message) {
        print("📝 Replying to message: \(message.content.preview)")

        // Set the replying message
        withAnimation(TelegramAnimations.smooth) {
            replyingTo = message
        }

        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    private func handleForward(message: Message) {
        print("📤 Forwarding message: \(message.content.preview)")

        // Set the messages to forward
        messagesToForward = [message]
        showForwardSheet = true

        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    private func handleMediaTap(message: Message) {
        // Only open media viewer for photo/video messages
        switch message.content {
        case .photo, .video:
            mediaViewerMessage = message
            showMediaViewer = true
        default:
            break
        }
    }

    private func handleTypingStatus(_ text: String) {
        // Send typing indicator when user types
        if !text.isEmpty {
            tdLibService.setTyping(in: chat.id, isTyping: true)
        } else {
            tdLibService.setTyping(in: chat.id, isTyping: false)
        }
    }

    private func simulateTypingForDemo() {
        // Simulate other user typing after 2 seconds (for demo)
        if case .privateChat(let userId) = chat.type {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                tdLibService.simulateTyping(in: chat.id, userId: userId)
            }
        }
    }

    // MARK: - Selection Mode

    private func enterSelectionMode(with messageId: Int64) {
        withAnimation {
            isSelectionMode = true
            selectedMessageIds.insert(messageId)
        }

        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    private func exitSelectionMode() {
        withAnimation {
            isSelectionMode = false
            selectedMessageIds.removeAll()
        }
    }

    private func toggleMessageSelection(_ messageId: Int64) {
        withAnimation {
            if selectedMessageIds.contains(messageId) {
                selectedMessageIds.remove(messageId)
            } else {
                selectedMessageIds.insert(messageId)
            }
        }

        // Haptic feedback
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }

    private func deleteSelectedMessages() {
        print("🗑️ Deleting \(selectedMessageIds.count) messages")

        // Remove from local cache
        messages.removeAll { selectedMessageIds.contains($0.id) }

        // TODO: Delete via TDLib
        // for messageId in selectedMessageIds {
        //     tdLibService.deleteMessage(chatId: chat.id, messageId: messageId)
        // }

        // Haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)

        exitSelectionMode()
    }

    private func forwardSelectedMessages() {
        let messagestoForward = messages.filter { selectedMessageIds.contains($0.id) }

        messagesToForward = messagestoForward
        showForwardSheet = true

        exitSelectionMode()
    }

    // MARK: - Voice Recording

    private func startVoiceRecording() {
        withAnimation {
            isRecordingVoice = true
        }
    }

    private func stopVoiceRecording() {
        VoiceRecorderManager.shared.stopRecording { [self] url in
            if let url = url {
                sendVoiceMessage(url: url)
            }
            withAnimation {
                isRecordingVoice = false
            }
        }
    }

    private func sendVoiceMessage(url: URL) {
        tdLibService.sendVoiceMessage(to: chat.id, voicePath: url.path)
        withAnimation {
            isRecordingVoice = false
        }
    }
}

struct MessageBubble: View {
    let message: Message
    let onForward: () -> Void
    let onMediaTap: () -> Void
    let isSelectionMode: Bool
    let isSelected: Bool
    let onLongPress: () -> Void
    let onToggleSelection: () -> Void
    @State private var showEditSheet = false
    @State private var showReactionPicker = false

    var body: some View {
        HStack(alignment: .bottom, spacing: TelegramSpacing.sm) {
            // Selection checkbox (leading for all messages in selection mode)
            if isSelectionMode {
                Button(action: onToggleSelection) {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 24))
                        .foregroundColor(isSelected ? TelegramColors.blue : TelegramColors.secondaryText.opacity(0.3))
                }
                .buttonStyle(.plain)
                .transition(.scale.combined(with: .opacity))
            }

            if message.isOutgoing && !isSelectionMode {
                Spacer(minLength: 60)
            }

            VStack(alignment: message.isOutgoing ? .trailing : .leading, spacing: 2) {
                VStack(alignment: .leading, spacing: 0) {
                    // Forwarded message header (if any)
                    if let forwardInfo = message.forwardInfo {
                        ForwardedMessageHeader(forwardInfo: forwardInfo)
                            .padding(.horizontal, 12)
                            .padding(.top, 8)
                    }

                    // Replied message (if any)
                    if let replyToId = message.replyToMessageId {
                        RepliedMessageView(messageId: replyToId)
                            .padding(.horizontal, 12)
                            .padding(.top, message.forwardInfo == nil ? 8 : 4)
                    }

                    // Message content
                    HStack(alignment: .bottom, spacing: 4) {
                        // Content based on message type
                        switch message.content {
                        case .photo(let photoContent):
                            MediaPreview(content: .photo(photoContent))
                                .onTapGesture {
                                    if !isSelectionMode {
                                        onMediaTap()
                                    }
                                }
                        case .video(let videoContent):
                            MediaPreview(content: .video(videoContent))
                                .onTapGesture {
                                    if !isSelectionMode {
                                        onMediaTap()
                                    }
                                }
                        case .voice(let voiceContent):
                            VoiceMessageView(
                                voiceContent: voiceContent,
                                isOutgoing: message.isOutgoing
                            )
                        case .text(let text):
                            VStack(alignment: .leading, spacing: 8) {
                                Text(text)
                                    .font(TelegramFonts.messageText)
                                    .foregroundColor(
                                        message.isOutgoing ? TelegramColors.textOnOutgoing : TelegramColors.textOnIncoming
                                    )
                                    .fixedSize(horizontal: false, vertical: true)

                                // Link preview
                                if let linkPreview = message.linkPreview {
                                    LinkPreviewView(
                                        linkPreview: linkPreview,
                                        isOutgoing: message.isOutgoing
                                    )
                                }
                            }
                        default:
                            Text(message.content.preview)
                                .font(TelegramFonts.messageText)
                                .foregroundColor(
                                    message.isOutgoing ? TelegramColors.textOnOutgoing : TelegramColors.textOnIncoming
                                )
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        // Time and status (only for text messages)
                        if case .voice = message.content {
                            // Voice messages show duration inside VoiceMessageView
                        } else if case .photo = message.content {
                            // Photos show time inside preview
                        } else if case .video = message.content {
                            // Videos show time inside preview
                        } else {
                            // Time and status for text
                        HStack(spacing: 2) {
                            // Edited label
                            if message.isEdited {
                                Text("edited")
                                    .font(TelegramFonts.messageTime)
                                    .foregroundColor(
                                        message.isOutgoing
                                            ? TelegramColors.textOnOutgoing.opacity(0.7)
                                            : TelegramColors.secondaryText
                                    )
                            }

                            Text(message.date, style: .time)
                                .font(TelegramFonts.messageTime)
                                .foregroundColor(
                                    message.isOutgoing
                                        ? TelegramColors.textOnOutgoing.opacity(0.7)
                                        : TelegramColors.secondaryText
                                )

                            if message.isOutgoing {
                                Image(systemName: message.isRead ? "checkmark.circle.fill" : "checkmark.circle")
                                    .font(.system(size: 12))
                                    .foregroundColor(
                                        message.isRead
                                            ? TelegramColors.textOnOutgoing.opacity(0.9)
                                            : TelegramColors.textOnOutgoing.opacity(0.6)
                                    )
                            }
                        }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                }
                .background(
                    BubbleShape(isOutgoing: message.isOutgoing)
                        .fill(message.isOutgoing ? Color.outgoingMessage : Color.incomingMessage)
                )
                .contextMenu {
                    Button {
                        // Reply handled by swipe gesture
                    } label: {
                        Label("Reply", systemImage: "arrowshape.turn.up.left")
                    }

                    Button {
                        showReactionPicker = true
                    } label: {
                        Label("Add Reaction", systemImage: "face.smiling")
                    }

                    Button {
                        copyMessage()
                    } label: {
                        Label("Copy", systemImage: "doc.on.doc")
                    }

                    Button {
                        onForward()
                    } label: {
                        Label("Forward", systemImage: "arrowshape.turn.up.right")
                    }

                    Button {
                        togglePin()
                    } label: {
                        Label(message.isPinned ? "Unpin" : "Pin",
                              systemImage: message.isPinned ? "pin.slash" : "pin")
                    }

                    if message.isOutgoing {
                        Button {
                            showEditSheet = true
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                    }

                    Button(role: .destructive) {
                        deleteMessage()
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }

                // Reactions display
                if message.hasReactions {
                    ReactionsView(reactions: message.reactions) { emoji in
                        TDLibService.shared.toggleReaction(
                            chatId: message.chatId,
                            messageId: message.id,
                            emoji: emoji
                        )
                    }
                    .padding(.top, 4)
                }
            }

            if !message.isOutgoing && !isSelectionMode {
                Spacer(minLength: 60)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            if isSelectionMode {
                onToggleSelection()
            }
        }
        .onLongPressGesture {
            if !isSelectionMode {
                onLongPress()
            }
        }
        .sheet(isPresented: $showEditSheet) {
            EditMessageView(message: message, isPresented: $showEditSheet)
        }
        .sheet(isPresented: $showReactionPicker) {
            ReactionPickerView(message: message, isPresented: $showReactionPicker)
                .presentationDetents([.height(400)])
                .presentationDragIndicator(.visible)
        }
    }

    private func copyMessage() {
        UIPasteboard.general.string = message.content.preview
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    private func deleteMessage() {
        print("🗑️ Deleting message: \(message.id)")
        // TODO: Implement message deletion via TDLib
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
    }

    private func togglePin() {
        print("📌 \(message.isPinned ? "Unpinning" : "Pinning") message: \(message.id)")
        TDLibService.shared.togglePinMessage(chatId: message.chatId, messageId: message.id)

        // Haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}

// MARK: - Forwarded Message Header

struct ForwardedMessageHeader: View {
    let forwardInfo: ForwardInfo
    @StateObject private var tdLibService = TDLibService.shared

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "arrowshape.turn.up.right.fill")
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.7))

            VStack(alignment: .leading, spacing: 2) {
                Text("Forwarded from")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.8))

                Text(forwardOriginName)
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.9))
                    .lineLimit(1)
            }

            Spacer()
        }
        .padding(.vertical, 6)
    }

    private var forwardOriginName: String {
        switch forwardInfo.origin {
        case .user(let userId):
            if let user = tdLibService.users[userId] {
                return user.displayName
            }
            return "User \(userId)"
        case .channel(let chatId, let authorSignature):
            if let chat = tdLibService.getChat(byId: chatId) {
                return chat.title
            }
            return authorSignature ?? "Channel"
        case .hiddenUser(let senderName):
            return senderName
        }
    }
}

// MARK: - Replied Message View

struct RepliedMessageView: View {
    let messageId: Int64

    var body: some View {
        HStack(spacing: 8) {
            Rectangle()
                .fill(Color.white.opacity(0.5))
                .frame(width: 3)

            VStack(alignment: .leading, spacing: 2) {
                Text("Replied to")
                    .font(.system(size: 12, weight: .semibold))
                    .opacity(0.8)

                Text("Message \(messageId)")
                    .font(.system(size: 13))
                    .opacity(0.7)
                    .lineLimit(1)
            }

            Spacer()
        }
        .padding(.vertical, 6)
    }
}

// MARK: - Media Preview

struct MediaPreview: View {
    let content: MessageContent

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Media thumbnail
            ZStack(alignment: .bottomTrailing) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.31, green: 0.69, blue: 0.96),
                                Color(red: 0.21, green: 0.56, blue: 0.93)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        mediaIcon
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                    )

                // Tap to view hint
                HStack(spacing: 4) {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                        .font(.system(size: 10))
                    Text("Tap to view")
                        .font(.system(size: 11))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.black.opacity(0.5))
                .cornerRadius(8)
                .padding(8)
            }
            .frame(width: 200, height: 150)

            // Caption if exists
            if let caption = captionText, !caption.isEmpty {
                Text(caption)
                    .font(TelegramFonts.body)
                    .foregroundColor(TelegramColors.primaryText)
                    .padding(.top, 8)
            }
        }
    }

    private var mediaIcon: some View {
        Group {
            switch content {
            case .photo:
                Image(systemName: "photo.fill")
            case .video:
                Image(systemName: "play.circle.fill")
            default:
                Image(systemName: "doc.fill")
            }
        }
    }

    private var captionText: String? {
        switch content {
        case .photo(let photoContent):
            return photoContent.caption
        case .video(let videoContent):
            return videoContent.caption
        default:
            return nil
        }
    }
}

// MARK: - Reactions View

struct ReactionsView: View {
    let reactions: [MessageReaction]
    let onReactionTap: (String) -> Void

    var body: some View {
        HStack(spacing: 4) {
            ForEach(reactions) { reaction in
                ReactionBadge(reaction: reaction, onTap: {
                    onReactionTap(reaction.emoji)
                })
            }
        }
    }
}

struct ReactionBadge: View {
    let reaction: MessageReaction
    let onTap: () -> Void

    var body: some View {
        Button(action: {
            onTap()
            // Haptic feedback
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
        }) {
            HStack(spacing: 2) {
                Text(reaction.emoji)
                    .font(.system(size: 14))

                if reaction.count > 1 {
                    Text("\(reaction.count)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(reaction.isChosen ? .white : TelegramColors.secondaryText)
                }
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(reaction.isChosen ? TelegramColors.blue : TelegramColors.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(reaction.isChosen ? Color.clear : TelegramColors.separator, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .scaleEffect(reaction.isChosen ? 1.05 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: reaction.isChosen)
    }
}

// MARK: - Pinned Message Banner

struct PinnedMessageBanner: View {
    let message: Message
    let onTap: () -> Void
    let onClose: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: TelegramSpacing.sm) {
                // Pin icon
                Image(systemName: "pin.fill")
                    .font(.system(size: 14))
                    .foregroundColor(TelegramColors.blue)
                    .rotationEffect(.degrees(45))

                // Message preview
                VStack(alignment: .leading, spacing: 2) {
                    Text("Pinned message")
                        .font(TelegramFonts.caption)
                        .foregroundColor(TelegramColors.blue)

                    Text(message.content.preview)
                        .font(TelegramFonts.subheadline)
                        .foregroundColor(TelegramColors.primaryText)
                        .lineLimit(1)
                }

                Spacer()

                // Close button
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14))
                        .foregroundColor(TelegramColors.secondaryText)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, TelegramSpacing.md)
            .padding(.vertical, TelegramSpacing.sm)
            .background(TelegramColors.cardBackground)
            .overlay(
                Rectangle()
                    .fill(TelegramColors.separator)
                    .frame(height: 0.5),
                alignment: .bottom
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Selection Toolbar

struct SelectionToolbar: View {
    let selectedCount: Int
    let onDelete: () -> Void
    let onForward: () -> Void
    let onCancel: () -> Void

    var body: some View {
        HStack(spacing: TelegramSpacing.lg) {
            // Delete button
            Button(action: onDelete) {
                VStack(spacing: 4) {
                    Image(systemName: "trash")
                        .font(.system(size: 24))
                    Text("Delete")
                        .font(TelegramFonts.caption)
                }
                .foregroundColor(.red)
                .frame(maxWidth: .infinity)
            }
            .disabled(selectedCount == 0)
            .opacity(selectedCount == 0 ? 0.5 : 1.0)

            Divider()
                .frame(height: 40)

            // Forward button
            Button(action: onForward) {
                VStack(spacing: 4) {
                    Image(systemName: "arrowshape.turn.up.right")
                        .font(.system(size: 24))
                    Text("Forward")
                        .font(TelegramFonts.caption)
                }
                .foregroundColor(TelegramColors.blue)
                .frame(maxWidth: .infinity)
            }
            .disabled(selectedCount == 0)
            .opacity(selectedCount == 0 ? 0.5 : 1.0)
        }
        .padding(.horizontal, TelegramSpacing.lg)
        .padding(.vertical, TelegramSpacing.md)
        .background(
            TelegramColors.cardBackground
                .shadow(color: TelegramShadows.card(), radius: 8, y: -2)
        )
    }
}

// MARK: - Bubble Shape

struct BubbleShape: Shape {
    let isOutgoing: Bool

    func path(in rect: CGRect) -> Path {
        let radius: CGFloat = TelegramRadius.lg
        let tailSize: CGFloat = 8

        var path = Path()

        if isOutgoing {
            // Outgoing bubble (right side with tail on bottom-right)
            path.move(to: CGPoint(x: rect.minX + radius, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX - radius, y: rect.minY))
            path.addArc(
                center: CGPoint(x: rect.maxX - radius, y: rect.minY + radius),
                radius: radius,
                startAngle: .degrees(-90),
                endAngle: .degrees(0),
                clockwise: false
            )
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - radius - tailSize))
            path.addArc(
                center: CGPoint(x: rect.maxX - radius, y: rect.maxY - radius - tailSize),
                radius: radius,
                startAngle: .degrees(0),
                endAngle: .degrees(90),
                clockwise: false
            )
            // Tail
            path.addLine(to: CGPoint(x: rect.maxX - radius + tailSize, y: rect.maxY - tailSize))
            path.addQuadCurve(
                to: CGPoint(x: rect.maxX, y: rect.maxY),
                control: CGPoint(x: rect.maxX - 2, y: rect.maxY - 2)
            )
            // Continue
            path.addLine(to: CGPoint(x: rect.minX + radius, y: rect.maxY))
            path.addArc(
                center: CGPoint(x: rect.minX + radius, y: rect.maxY - radius),
                radius: radius,
                startAngle: .degrees(90),
                endAngle: .degrees(180),
                clockwise: false
            )
            path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + radius))
            path.addArc(
                center: CGPoint(x: rect.minX + radius, y: rect.minY + radius),
                radius: radius,
                startAngle: .degrees(180),
                endAngle: .degrees(270),
                clockwise: false
            )
        } else {
            // Incoming bubble (left side with tail on bottom-left)
            path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.addQuadCurve(
                to: CGPoint(x: rect.minX + radius - tailSize, y: rect.maxY - tailSize),
                control: CGPoint(x: rect.minX + 2, y: rect.maxY - 2)
            )
            path.addLine(to: CGPoint(x: rect.minX + radius, y: rect.maxY - tailSize))
            path.addArc(
                center: CGPoint(x: rect.minX + radius, y: rect.maxY - radius - tailSize),
                radius: radius,
                startAngle: .degrees(90),
                endAngle: .degrees(180),
                clockwise: false
            )
            path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + radius))
            path.addArc(
                center: CGPoint(x: rect.minX + radius, y: rect.minY + radius),
                radius: radius,
                startAngle: .degrees(180),
                endAngle: .degrees(270),
                clockwise: false
            )
            path.addLine(to: CGPoint(x: rect.maxX - radius, y: rect.minY))
            path.addArc(
                center: CGPoint(x: rect.maxX - radius, y: rect.minY + radius),
                radius: radius,
                startAngle: .degrees(-90),
                endAngle: .degrees(0),
                clockwise: false
            )
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - radius))
            path.addArc(
                center: CGPoint(x: rect.maxX - radius, y: rect.maxY - radius),
                radius: radius,
                startAngle: .degrees(0),
                endAngle: .degrees(90),
                clockwise: false
            )
        }

        path.closeSubpath()
        return path
    }
}

#Preview {
    NavigationStack {
        ChatView(chat: Chat(
            id: 1,
            title: "John Doe",
            type: .privateChat(userId: 1),
            photo: nil,
            lastMessage: nil,
            unreadCount: 0,
            isPinned: false,
            isMuted: false,
            isHidden: false,
            members: nil
        ))
    }
}
