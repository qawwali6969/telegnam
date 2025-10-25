//  ChatListView.swift
//  Telegnam

import SwiftUI

struct ChatListView: View {
    @StateObject private var tdLibService = TDLibService.shared
    @StateObject private var hiddenChatsManager = HiddenChatsManager.shared
    @EnvironmentObject var appState: AppState
    @State private var searchText: String = ""
    @State private var showNewChatView = false
    @State private var showArchivedChats = false

    private var archivedChatsCount: Int {
        tdLibService.getArchivedChats().count
    }

    var body: some View {
        List {
            // Archived chats row
            if archivedChatsCount > 0 && searchText.isEmpty {
                Button(action: {
                    showArchivedChats = true
                }) {
                    HStack(spacing: TelegramSpacing.md) {
                        // Archive icon
                        Image(systemName: "archivebox.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.gray)
                            .frame(width: TelegramSizes.Avatar.medium, height: TelegramSizes.Avatar.medium)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Archived")
                                .font(TelegramFonts.headline)
                                .foregroundColor(TelegramColors.primaryText)

                            Text("\(archivedChatsCount) chat\(archivedChatsCount == 1 ? "" : "s")")
                                .font(TelegramFonts.body)
                                .foregroundColor(TelegramColors.secondaryText)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(TelegramColors.secondaryText)
                    }
                    .padding(.vertical, 4)
                }
                .buttonStyle(.plain)
            }

            // Regular chats
            ForEach(filteredChats) { chat in
                NavigationLink(destination: ChatView(chat: chat)) {
                    ChatRowView(chat: chat)
                }
                .swipeActions(edge: .leading, allowsFullSwipe: true) {
                    Button {
                        archiveChat(chat)
                    } label: {
                        Label("Archive", systemImage: "archivebox")
                    }
                    .tint(.gray)
                }
            }
        }
        .navigationTitle("Chats")
        .searchable(
            text: $searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Search chats"
        )
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showNewChatView = true
                }) {
                    Image(systemName: "square.and.pencil")
                        .foregroundColor(TelegramColors.blue)
                }
            }
        }
        .sheet(isPresented: $showNewChatView) {
            NewChatView(isPresented: $showNewChatView)
        }
        .sheet(isPresented: $showArchivedChats) {
            ArchivedChatsView()
        }
        .onReceive(NotificationCenter.default.publisher(for: .hiddenChatsStateChanged)) { _ in
            // Refresh view when hidden state changes
        }
    }

    private func archiveChat(_ chat: Chat) {
        withAnimation(TelegramAnimations.smooth) {
            tdLibService.archiveChat(chat.id)
        }

        // Haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    private var visibleChats: [Chat] {
        tdLibService.chats.filter { chat in
            // Hide empty chats (they won't appear in list)
            if chat.isEmptyChat {
                return false
            }

            // Filter out hidden chats if they are currently hidden
            if hiddenChatsManager.isChatHidden(chat.id) {
                return false
            }

            // Filter out archived chats
            if chat.isArchived {
                return false
            }

            return true
        }
    }

    private var filteredChats: [Chat] {
        if searchText.isEmpty {
            return visibleChats
        }

        return visibleChats.filter { chat in
            // Search in chat title
            if chat.title.localizedCaseInsensitiveContains(searchText) {
                return true
            }

            // Search in last message
            if let lastMessage = chat.lastMessage {
                if lastMessage.content.preview.localizedCaseInsensitiveContains(searchText) {
                    return true
                }
            }

            return false
        }
    }
}

struct ChatRowView: View {
    let chat: Chat
    @StateObject private var tdLibService = TDLibService.shared

    var body: some View {
        HStack(alignment: .top, spacing: TelegramSpacing.md) {
            // Avatar with online indicator for private chats
            ChatAvatarView(
                chat: chat,
                size: TelegramSizes.Avatar.medium,
                showOnlineIndicator: isPrivateChat && isUserOnline
            )

            VStack(alignment: .leading, spacing: TelegramSpacing.xs) {
                // Title and time
                HStack(alignment: .top) {
                    HStack(spacing: 4) {
                        Text(chat.title)
                            .font(TelegramFonts.headline)
                            .foregroundColor(TelegramColors.primaryText)
                            .lineLimit(1)

                        // Verification badge
                        if isVerified {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 14))
                                .foregroundColor(TelegramColors.verified)
                        }

                        // Premium badge
                        if isPremium {
                            Image(systemName: "star.fill")
                                .font(.system(size: 12))
                                .foregroundColor(TelegramColors.premium)
                        }
                    }

                    Spacer(minLength: TelegramSpacing.sm)

                    // Time
                    if let lastMessage = chat.lastMessage {
                        Text(lastMessage.date, style: .time)
                            .font(TelegramFonts.caption)
                            .foregroundColor(
                                chat.unreadCount > 0
                                    ? TelegramColors.blue
                                    : TelegramColors.secondaryText
                            )
                    }
                }

                // Message preview and badges
                HStack(alignment: .center, spacing: TelegramSpacing.xs) {
                    // Message preview
                    if let lastMessage = chat.lastMessage {
                        HStack(spacing: 4) {
                            // Outgoing message indicator
                            if lastMessage.isOutgoing {
                                Image(systemName: lastMessage.isRead ? "checkmark.circle.fill" : "checkmark.circle")
                                    .font(.system(size: 14))
                                    .foregroundColor(
                                        lastMessage.isRead
                                            ? TelegramColors.blue
                                            : TelegramColors.secondaryText
                                    )
                            }

                            // Draft indicator
                            // if hasDraft {
                            //     Text("Draft:")
                            //         .foregroundColor(TelegramColors.error)
                            // }

                            Text(lastMessage.content.preview)
                                .font(TelegramFonts.subheadline)
                                .foregroundColor(TelegramColors.secondaryText)
                                .lineLimit(1)
                        }
                    } else {
                        Text("No messages yet")
                            .font(TelegramFonts.subheadline)
                            .foregroundColor(TelegramColors.secondaryText)
                            .lineLimit(1)
                    }

                    Spacer(minLength: 0)

                    // Badges
                    HStack(spacing: 6) {
                        // Mute indicator
                        if chat.isMuted {
                            Image(systemName: "speaker.slash.fill")
                                .font(.system(size: 14))
                                .foregroundColor(TelegramColors.muted)
                        }

                        // Pin indicator
                        if chat.isPinned {
                            Image(systemName: "pin.fill")
                                .font(.system(size: 14))
                                .foregroundColor(TelegramColors.pinned)
                        }

                        // Unread count
                        if chat.unreadCount > 0 {
                            Text("\(chat.unreadCount)")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(
                                    chat.isMuted
                                        ? TelegramColors.unreadBadge
                                        : TelegramColors.blue
                                )
                                .clipShape(Capsule())
                        }
                    }
                }
            }
        }
        .padding(.vertical, TelegramSpacing.sm)
        .background(TelegramColors.cardBackground)
    }

    // MARK: - Helper Properties

    private var isPrivateChat: Bool {
        if case .privateChat = chat.type {
            return true
        }
        return false
    }

    private var isUserOnline: Bool {
        guard case .privateChat(let userId) = chat.type,
              let user = tdLibService.getUser(byId: userId) else {
            return false
        }

        if case .online = user.status {
            return true
        }
        return false
    }

    private var isVerified: Bool {
        guard case .privateChat(let userId) = chat.type,
              let user = tdLibService.getUser(byId: userId) else {
            return false
        }
        return user.isVerified
    }

    private var isPremium: Bool {
        guard case .privateChat(let userId) = chat.type,
              let user = tdLibService.getUser(byId: userId) else {
            return false
        }
        return user.isPremium
    }
}

#Preview {
    NavigationStack {
        ChatListView()
            .environmentObject(AppState())
    }
}
