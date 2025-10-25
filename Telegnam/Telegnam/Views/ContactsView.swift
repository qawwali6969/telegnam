//  ContactsView.swift
//  Telegnam

import SwiftUI

struct ContactsView: View {
    @StateObject private var tdLibService = TDLibService.shared

    var body: some View {
        List {
            Section {
                NavigationLink(destination: Text("Invite Friends")) {
                    Label("Invite Friends", systemImage: "person.badge.plus")
                        .font(TelegramFonts.headline)
                        .foregroundColor(TelegramColors.blue)
                }
            }

            Section {
                ForEach(contacts) { user in
                    NavigationLink(destination: createChatWithUser(user)) {
                        ContactRowView(user: user)
                    }
                }
            } header: {
                Text("Contacts")
            }
        }
        .navigationTitle("Contacts")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { }) {
                    Image(systemName: "plus")
                }
            }
        }
    }

    private var contacts: [User] {
        tdLibService.users.values.filter { $0.isContact }.sorted { $0.firstName < $1.firstName }
    }

    private func createChatWithUser(_ user: User) -> some View {
        // Find or create chat with user
        if let chat = tdLibService.chats.first(where: {
            if case .privateChat(let userId) = $0.type {
                return userId == user.id
            }
            return false
        }) {
            return ChatView(chat: chat)
        } else {
            // Create new chat
            let newChat = Chat(
                id: user.id,
                title: user.fullName,
                type: .privateChat(userId: user.id),
                photo: user.profilePhoto,
                lastMessage: nil,
                unreadCount: 0,
                isPinned: false,
                isMuted: false,
                isHidden: false,
                members: nil
            )
            return ChatView(chat: newChat)
        }
    }
}

struct ContactRowView: View {
    let user: User

    var body: some View {
        HStack(spacing: TelegramSpacing.md) {
            // Avatar with online indicator
            AvatarView(
                user: user,
                size: TelegramSizes.Avatar.medium,
                showOnlineIndicator: isOnline
            )

            VStack(alignment: .leading, spacing: TelegramSpacing.xs) {
                // Name and badges
                HStack(spacing: 4) {
                    Text(user.fullName)
                        .font(TelegramFonts.headline)
                        .foregroundColor(TelegramColors.primaryText)

                    if user.isVerified {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 14))
                            .foregroundColor(TelegramColors.verified)
                    }

                    if user.isPremium {
                        Image(systemName: "star.fill")
                            .font(.system(size: 12))
                            .foregroundColor(TelegramColors.premium)
                    }
                }

                // Status
                Text(user.status.displayText)
                    .font(TelegramFonts.subheadline)
                    .foregroundColor(
                        isOnline ? TelegramColors.blue : TelegramColors.secondaryText
                    )
            }

            Spacer()
        }
        .padding(.vertical, TelegramSpacing.xs)
    }

    private var isOnline: Bool {
        if case .online = user.status {
            return true
        }
        return false
    }
}

#Preview {
    NavigationStack {
        ContactsView()
    }
}
