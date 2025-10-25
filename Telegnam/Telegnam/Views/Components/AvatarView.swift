//  AvatarView.swift
//  Telegnam

import SwiftUI

struct AvatarView: View {
    let user: User?
    let size: CGFloat
    let showOnlineIndicator: Bool

    init(user: User?, size: CGFloat = TelegramSizes.Avatar.medium, showOnlineIndicator: Bool = false) {
        self.user = user
        self.size = size
        self.showOnlineIndicator = showOnlineIndicator
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // Avatar circle
            if let photoUrl = user?.profilePhoto?.small {
                // TODO: Load actual image from URL
                placeholderAvatar
            } else {
                placeholderAvatar
            }

            // Online indicator
            if showOnlineIndicator && isOnline {
                Circle()
                    .fill(TelegramColors.online)
                    .frame(width: size * 0.28, height: size * 0.28)
                    .overlay(
                        Circle()
                            .stroke(Color.white, lineWidth: 2)
                    )
                    .offset(x: size * 0.05, y: size * 0.05)
            }
        }
        .frame(width: size, height: size)
    }

    private var placeholderAvatar: some View {
        Circle()
            .fill(gradient)
            .overlay(
                Text(initials)
                    .font(.system(size: size * 0.4, weight: .medium))
                    .foregroundColor(.white)
            )
    }

    private var gradient: LinearGradient {
        if let userId = user?.id {
            return TelegramColors.avatarGradient(for: userId)
        }
        return LinearGradient(
            colors: [TelegramColors.blue, TelegramColors.darkBlue],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var initials: String {
        guard let user = user else { return "?" }

        let firstName = user.firstName.prefix(1).uppercased()
        if let lastName = user.lastName?.prefix(1).uppercased() {
            return firstName + lastName
        }
        return firstName
    }

    private var isOnline: Bool {
        guard let user = user else { return false }
        if case .online = user.status {
            return true
        }
        return false
    }
}

// MARK: - Chat Avatar

struct ChatAvatarView: View {
    let chat: Chat
    let size: CGFloat
    let showOnlineIndicator: Bool

    init(chat: Chat, size: CGFloat = TelegramSizes.Avatar.medium, showOnlineIndicator: Bool = false) {
        self.chat = chat
        self.size = size
        self.showOnlineIndicator = showOnlineIndicator
    }

    var body: some View {
        ZStack {
            // Check if this is Saved Messages
            if isSavedMessages {
                savedMessagesAvatar
            } else if case .privateChat(let userId) = chat.type {
                // For private chats, show user avatar
                let user = TDLibService.shared.getUser(byId: userId)
                AvatarView(user: user, size: size, showOnlineIndicator: showOnlineIndicator)
            } else if case .group = chat.type {
                // Group avatar
                groupAvatar
            } else if case .supergroup = chat.type {
                // Supergroup/Channel avatar
                groupAvatar
            } else if case .channel = chat.type {
                // Channel avatar
                channelAvatar
            } else {
                // Default avatar
                defaultAvatar
            }
        }
    }

    private var isSavedMessages: Bool {
        // Saved Messages has chatId == current user ID
        guard case .privateChat(let userId) = chat.type else { return false }
        guard let currentUser = TDLibService.shared.getCurrentUser() else { return false }
        return userId == currentUser.id && chat.id == currentUser.id
    }

    private var savedMessagesAvatar: some View {
        Circle()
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
                Image(systemName: "bookmark.fill")
                    .font(.system(size: size * 0.5))
                    .foregroundColor(.white)
            )
    }

    private var groupAvatar: some View {
        Circle()
            .fill(
                LinearGradient(
                    colors: [
                        Color(red: 0.53, green: 0.82, blue: 0.44),
                        Color(red: 0.38, green: 0.74, blue: 0.29)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                Image(systemName: "person.2.fill")
                    .font(.system(size: size * 0.45))
                    .foregroundColor(.white)
            )
    }

    private var channelAvatar: some View {
        Circle()
            .fill(
                LinearGradient(
                    colors: [
                        Color(red: 0.21, green: 0.56, blue: 0.93),
                        Color(red: 0.15, green: 0.48, blue: 0.84)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                Image(systemName: "megaphone.fill")
                    .font(.system(size: size * 0.45))
                    .foregroundColor(.white)
            )
    }

    private var defaultAvatar: some View {
        Circle()
            .fill(
                LinearGradient(
                    colors: [
                        TelegramColors.blue,
                        TelegramColors.darkBlue
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                Text(String(chat.title.prefix(1)).uppercased())
                    .font(.system(size: size * 0.4, weight: .medium))
                    .foregroundColor(.white)
            )
    }
}

// MARK: - Previews

#Preview("User Avatar") {
    VStack(spacing: 20) {
        AvatarView(
            user: User(
                id: 1,
                firstName: "John",
                lastName: "Doe",
                username: "johndoe",
                phoneNumber: "+1234567890",
                bio: nil,
                profilePhoto: nil,
                isContact: true,
                isMutualContact: true,
                isVerified: false,
                isPremium: false,
                status: .online
            ),
            size: TelegramSizes.Avatar.small,
            showOnlineIndicator: true
        )

        AvatarView(
            user: User(
                id: 2,
                firstName: "Alice",
                lastName: nil,
                username: "alice",
                phoneNumber: "+1234567890",
                bio: nil,
                profilePhoto: nil,
                isContact: true,
                isMutualContact: true,
                isVerified: false,
                isPremium: false,
                status: .offline(lastSeen: nil)
            ),
            size: TelegramSizes.Avatar.medium
        )

        AvatarView(
            user: User(
                id: 3,
                firstName: "Bob",
                lastName: "Smith",
                username: nil,
                phoneNumber: "+1234567890",
                bio: nil,
                profilePhoto: nil,
                isContact: true,
                isMutualContact: true,
                isVerified: false,
                isPremium: false,
                status: .recently
            ),
            size: TelegramSizes.Avatar.large
        )
    }
    .padding()
}
