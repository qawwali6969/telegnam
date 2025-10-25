//  ForwardMessageView.swift
//  Telegnam

import SwiftUI

struct ForwardMessageView: View {
    let messages: [Message]
    @Binding var isPresented: Bool

    @StateObject private var tdLibService = TDLibService.shared
    @State private var searchText: String = ""
    @State private var selectedChatIds: Set<Int64> = []
    @State private var caption: String = ""
    @State private var showCaption: Bool = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Preview of messages to forward
                if messages.count == 1 {
                    SingleMessagePreview(message: messages[0])
                } else {
                    MultipleMessagesPreview(count: messages.count)
                }

                Divider()

                // Optional caption
                if showCaption {
                    CaptionInputView(caption: $caption)
                }

                // Chat selection list
                List {
                    ForEach(filteredChats) { chat in
                        ChatSelectionRow(
                            chat: chat,
                            isSelected: selectedChatIds.contains(chat.id)
                        ) {
                            toggleChatSelection(chat.id)
                        }
                    }
                }
                .listStyle(.plain)
                .searchable(
                    text: $searchText,
                    placement: .navigationBarDrawer(displayMode: .always),
                    prompt: "Search chats"
                )
            }
            .navigationTitle("Forward to...")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Caption") {
                        withAnimation {
                            showCaption.toggle()
                        }
                    }
                    .foregroundColor(TelegramColors.blue)
                }
            }
            .safeAreaInset(edge: .bottom) {
                if !selectedChatIds.isEmpty {
                    ForwardButton(count: selectedChatIds.count) {
                        forwardMessages()
                    }
                }
            }
        }
    }

    private var filteredChats: [Chat] {
        let chats = tdLibService.chats.filter { chat in
            // Don't show hidden chats in forward list
            !chat.isHidden
        }

        if searchText.isEmpty {
            return chats
        }

        return chats.filter { chat in
            chat.title.localizedCaseInsensitiveContains(searchText)
        }
    }

    private func toggleChatSelection(_ chatId: Int64) {
        if selectedChatIds.contains(chatId) {
            selectedChatIds.remove(chatId)
        } else {
            selectedChatIds.insert(chatId)
        }
    }

    private func forwardMessages() {
        for chatId in selectedChatIds {
            for message in messages {
                tdLibService.forwardMessage(
                    message: message,
                    toChatId: chatId,
                    caption: caption.isEmpty ? nil : caption
                )
            }
        }

        // Haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)

        // Close sheet
        isPresented = false
    }
}

// MARK: - Message Preview Components

struct SingleMessagePreview: View {
    let message: Message

    var body: some View {
        HStack(spacing: TelegramSpacing.md) {
            Image(systemName: "arrowshape.turn.up.right.fill")
                .font(.system(size: 20))
                .foregroundColor(TelegramColors.blue)

            VStack(alignment: .leading, spacing: 4) {
                Text("Forward message")
                    .font(TelegramFonts.headline)
                    .foregroundColor(TelegramColors.primaryText)

                Text(message.content.preview)
                    .font(TelegramFonts.body)
                    .foregroundColor(TelegramColors.secondaryText)
                    .lineLimit(2)
            }

            Spacer()
        }
        .padding(TelegramSpacing.md)
        .background(TelegramColors.cardBackground)
    }
}

struct MultipleMessagesPreview: View {
    let count: Int

    var body: some View {
        HStack(spacing: TelegramSpacing.md) {
            Image(systemName: "arrowshape.turn.up.right.fill")
                .font(.system(size: 20))
                .foregroundColor(TelegramColors.blue)

            VStack(alignment: .leading, spacing: 4) {
                Text("Forward \(count) messages")
                    .font(TelegramFonts.headline)
                    .foregroundColor(TelegramColors.primaryText)

                Text("\(count) messages selected")
                    .font(TelegramFonts.body)
                    .foregroundColor(TelegramColors.secondaryText)
            }

            Spacer()
        }
        .padding(TelegramSpacing.md)
        .background(TelegramColors.cardBackground)
    }
}

struct CaptionInputView: View {
    @Binding var caption: String

    var body: some View {
        VStack(spacing: 0) {
            TextField("Add a caption...", text: $caption, axis: .vertical)
                .padding(TelegramSpacing.md)
                .background(TelegramColors.cardBackground)
                .lineLimit(3)

            Divider()
        }
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}

// MARK: - Chat Selection Row

struct ChatSelectionRow: View {
    let chat: Chat
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: TelegramSpacing.md) {
                // Avatar
                ChatAvatarView(chat: chat, size: TelegramSizes.avatarMedium)

                // Chat info
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(chat.title)
                            .font(TelegramFonts.body)
                            .foregroundColor(TelegramColors.primaryText)

                        if let user = getUser(for: chat) {
                            if user.isVerified {
                                Image(systemName: "checkmark.seal.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(TelegramColors.verified)
                            }
                        }
                    }

                    if let subtitle = chatSubtitle {
                        Text(subtitle)
                            .font(TelegramFonts.caption)
                            .foregroundColor(TelegramColors.secondaryText)
                    }
                }

                Spacer()

                // Selection indicator
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? TelegramColors.blue : TelegramColors.secondaryText.opacity(0.3))
            }
            .padding(.vertical, TelegramSpacing.xs)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func getUser(for chat: Chat) -> User? {
        guard case .privateChat(let userId) = chat.type else {
            return nil
        }
        return TDLibService.shared.users[userId]
    }

    private var chatSubtitle: String? {
        switch chat.type {
        case .privateChat(let userId):
            if let user = TDLibService.shared.users[userId] {
                return user.status.displayText
            }
            return nil
        case .group, .supergroup:
            if let members = chat.members {
                return "\(members.count) members"
            }
            return "Group"
        case .channel:
            if let members = chat.members {
                return "\(members.count) subscribers"
            }
            return "Channel"
        case .bot:
            return "Bot"
        case .secretChat:
            return "Secret chat"
        }
    }
}

// MARK: - Forward Button

struct ForwardButton: View {
    let count: Int
    let onForward: () -> Void

    var body: some View {
        Button(action: onForward) {
            HStack {
                Text("Forward to \(count) \(count == 1 ? "chat" : "chats")")
                    .font(TelegramFonts.headline)
                    .foregroundColor(.white)

                Image(systemName: "arrowshape.turn.up.right.fill")
                    .font(.system(size: 18))
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, TelegramSpacing.md)
            .background(TelegramColors.blue)
            .cornerRadius(TelegramRadius.lg)
        }
        .padding(.horizontal, TelegramSpacing.md)
        .padding(.vertical, TelegramSpacing.sm)
        .background(
            TelegramColors.cardBackground
                .shadow(color: TelegramShadows.card(), radius: 8, y: -2)
        )
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}

#Preview {
    ForwardMessageView(
        messages: [
            Message(
                id: 1,
                chatId: 1,
                senderId: 1,
                content: .text("Hello, this is a test message to forward!"),
                date: Date(),
                isOutgoing: true,
                isRead: true,
                replyToMessageId: nil,
                forwardInfo: nil
            )
        ],
        isPresented: .constant(true)
    )
}
