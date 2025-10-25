//  NewChatView.swift
//  Telegnam

import SwiftUI

struct NewChatView: View {
    @Binding var isPresented: Bool
    @StateObject private var tdLibService = TDLibService.shared
    @State private var searchText: String = ""

    var body: some View {
        NavigationStack {
            List {
                // Create Group button
                Button(action: {
                    // TODO: Open create group flow
                }) {
                    HStack(spacing: TelegramSpacing.md) {
                        Circle()
                            .fill(TelegramColors.blue)
                            .frame(width: TelegramSizes.Avatar.medium, height: TelegramSizes.Avatar.medium)
                            .overlay(
                                Image(systemName: "person.2.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.white)
                            )

                        Text("New Group")
                            .font(TelegramFonts.body)
                            .foregroundColor(TelegramColors.primaryText)
                    }
                    .padding(.vertical, TelegramSpacing.xs)
                }
                .buttonStyle(.plain)

                // Create Channel button
                Button(action: {
                    // TODO: Open create channel flow
                }) {
                    HStack(spacing: TelegramSpacing.md) {
                        Circle()
                            .fill(TelegramColors.blue)
                            .frame(width: TelegramSizes.Avatar.medium, height: TelegramSizes.Avatar.medium)
                            .overlay(
                                Image(systemName: "megaphone.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.white)
                            )

                        Text("New Channel")
                            .font(TelegramFonts.body)
                            .foregroundColor(TelegramColors.primaryText)
                    }
                    .padding(.vertical, TelegramSpacing.xs)
                }
                .buttonStyle(.plain)

                // Contacts section
                if !filteredContacts.isEmpty {
                    Section("Contacts") {
                        ForEach(filteredContacts) { user in
                            ContactChatRow(user: user) {
                                startChatWithUser(user)
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .searchable(
                text: $searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Search contacts"
            )
            .navigationTitle("New Chat")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                    .foregroundColor(TelegramColors.blue)
                }
            }
        }
    }

    private var filteredContacts: [User] {
        let contacts = tdLibService.users.values.filter { $0.isContact }

        if searchText.isEmpty {
            return Array(contacts).sorted { $0.displayName < $1.displayName }
        }

        return contacts.filter { user in
            user.displayName.localizedCaseInsensitiveContains(searchText) ||
            (user.username?.localizedCaseInsensitiveContains(searchText) ?? false)
        }.sorted { $0.displayName < $1.displayName }
    }

    private func startChatWithUser(_ user: User) {
        // Check if chat already exists
        if let existingChat = tdLibService.chats.first(where: {
            if case .privateChat(let userId) = $0.type {
                return userId == user.id
            }
            return false
        }) {
            // Chat exists, just close this view
            // The user will see it in the chat list
            isPresented = false
            return
        }

        // Create new chat
        tdLibService.createPrivateChat(with: user)

        // Close view
        isPresented = false

        // Haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}

struct ContactChatRow: View {
    let user: User
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: TelegramSpacing.md) {
                // Avatar
                AvatarView(user: user, size: TelegramSizes.Avatar.medium, showOnlineIndicator: true)

                // User info
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(user.displayName)
                            .font(TelegramFonts.body)
                            .foregroundColor(TelegramColors.primaryText)

                        if user.isVerified {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 14))
                                .foregroundColor(TelegramColors.verified)
                        }

                        if user.isPremium {
                            Image(systemName: "star.fill")
                                .font(.system(size: 14))
                                .foregroundColor(TelegramColors.premium)
                        }
                    }

                    if let username = user.username {
                        Text("@\(username)")
                            .font(TelegramFonts.caption)
                            .foregroundColor(TelegramColors.secondaryText)
                    } else {
                        Text(user.status.displayText)
                            .font(TelegramFonts.caption)
                            .foregroundColor(TelegramColors.secondaryText)
                    }
                }

                Spacer()

                // Arrow
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(TelegramColors.secondaryText.opacity(0.3))
            }
            .padding(.vertical, TelegramSpacing.xs)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NewChatView(isPresented: .constant(true))
}
