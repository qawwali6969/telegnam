//  UserProfileView.swift
//  Telegnam

import SwiftUI

struct UserProfileView: View {
    let user: User
    @Environment(\.dismiss) private var dismiss
    @StateObject private var tdLibService = TDLibService.shared

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Header with avatar and name
                VStack(spacing: TelegramSpacing.md) {
                    // Large avatar
                    AvatarView(
                        user: user,
                        size: TelegramSizes.Avatar.extraLarge,
                        showOnlineIndicator: true
                    )
                    .padding(.top, TelegramSpacing.lg)

                    // Name
                    HStack(spacing: 6) {
                        Text(user.fullName)
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(TelegramColors.primaryText)

                        // Verification badge
                        if user.isVerified {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 20))
                                .foregroundColor(TelegramColors.verified)
                        }

                        // Premium badge
                        if user.isPremium {
                            Image(systemName: "star.fill")
                                .font(.system(size: 18))
                                .foregroundColor(TelegramColors.premium)
                        }
                    }

                    // Status
                    Text(statusText)
                        .font(TelegramFonts.body)
                        .foregroundColor(statusColor)

                    // Username
                    if let username = user.username {
                        Text("@\(username)")
                            .font(TelegramFonts.body)
                            .foregroundColor(TelegramColors.blue)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, TelegramSpacing.lg)
                .background(TelegramColors.background)

                // Info sections
                VStack(spacing: TelegramSpacing.md) {
                    // Phone number
                    InfoRow(
                        icon: "phone.fill",
                        title: user.phoneNumber,
                        subtitle: "Phone"
                    )

                    // Bio
                    if let bio = user.bio, !bio.isEmpty {
                        InfoRow(
                            icon: "info.circle.fill",
                            title: bio,
                            subtitle: "Bio"
                        )
                    }

                    // Username
                    if let username = user.username {
                        InfoRow(
                            icon: "at",
                            title: "@\(username)",
                            subtitle: "Username"
                        )
                    }
                }
                .padding(.vertical, TelegramSpacing.lg)

                // Action buttons
                VStack(spacing: TelegramSpacing.sm) {
                    // Message button
                    ProfileActionButton(
                        icon: "message.fill",
                        title: "Send Message",
                        color: TelegramColors.blue
                    ) {
                        sendMessage()
                    }

                    // Call button
                    ProfileActionButton(
                        icon: "phone.fill",
                        title: "Call",
                        color: TelegramColors.green
                    ) {
                        makeCall()
                    }

                    // Video call button
                    ProfileActionButton(
                        icon: "video.fill",
                        title: "Video Call",
                        color: TelegramColors.blue
                    ) {
                        makeVideoCall()
                    }
                }
                .padding(.horizontal, TelegramSpacing.lg)
                .padding(.vertical, TelegramSpacing.md)

                // Shared media section
                VStack(alignment: .leading, spacing: TelegramSpacing.sm) {
                    Text("Media, Links and Docs")
                        .font(TelegramFonts.caption)
                        .foregroundColor(TelegramColors.secondaryText)
                        .padding(.horizontal, TelegramSpacing.lg)

                    Button(action: {
                        // Show shared media
                    }) {
                        HStack {
                            Label("Shared Media", systemImage: "photo.on.rectangle")
                                .foregroundColor(TelegramColors.primaryText)

                            Spacer()

                            Text("0")
                                .foregroundColor(TelegramColors.secondaryText)

                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(TelegramColors.secondaryText)
                        }
                        .padding()
                        .background(TelegramColors.background)
                    }
                }
                .padding(.top, TelegramSpacing.lg)

                Spacer(minLength: 50)
            }
        }
        .background(TelegramColors.secondaryBackground)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: {
                        // Share contact
                    }) {
                        Label("Share Contact", systemImage: "square.and.arrow.up")
                    }

                    Button(action: {
                        // Edit contact
                    }) {
                        Label("Edit", systemImage: "pencil")
                    }

                    Button(role: .destructive, action: {
                        // Block user
                    }) {
                        Label("Block User", systemImage: "hand.raised.fill")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundColor(TelegramColors.blue)
                }
            }
        }
    }

    private var statusText: String {
        switch user.status {
        case .online:
            return "online"
        case .offline(let lastSeen):
            if let lastSeen = lastSeen {
                let formatter = RelativeDateTimeFormatter()
                formatter.unitsStyle = .full
                return "last seen \(formatter.localizedString(for: lastSeen, relativeTo: Date()))"
            }
            return "last seen recently"
        case .recently:
            return "last seen recently"
        case .withinWeek:
            return "last seen within a week"
        case .withinMonth:
            return "last seen within a month"
        case .longTimeAgo:
            return "last seen a long time ago"
        }
    }

    private var statusColor: Color {
        switch user.status {
        case .online:
            return TelegramColors.online
        default:
            return TelegramColors.secondaryText
        }
    }

    private func sendMessage() {
        // Create or open chat with user
        tdLibService.createPrivateChat(with: user)
        dismiss()
        print("💬 Opening chat with \(user.displayName)")
    }

    private func makeCall() {
        print("📞 Calling \(user.displayName)")
        // TODO: Implement voice call
    }

    private func makeVideoCall() {
        print("📹 Video calling \(user.displayName)")
        // TODO: Implement video call
    }
}

struct InfoRow: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(alignment: .top, spacing: TelegramSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(TelegramColors.secondaryText)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(TelegramFonts.body)
                    .foregroundColor(TelegramColors.primaryText)

                Text(subtitle)
                    .font(TelegramFonts.caption)
                    .foregroundColor(TelegramColors.secondaryText)
            }

            Spacer()
        }
        .padding(.horizontal, TelegramSpacing.lg)
        .padding(.vertical, TelegramSpacing.sm)
        .background(TelegramColors.background)
    }
}

struct ProfileActionButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: TelegramSpacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))

                Text(title)
                    .font(TelegramFonts.body)
                    .fontWeight(.semibold)

                Spacer()
            }
            .foregroundColor(.white)
            .padding()
            .background(color)
            .cornerRadius(12)
        }
    }
}

#Preview {
    NavigationStack {
        UserProfileView(
            user: User(
                id: 1,
                firstName: "John",
                lastName: "Doe",
                username: "johndoe",
                phoneNumber: "+1 234 567 8900",
                bio: "Hey there! I'm using Telegram. This is my bio where I share a bit about myself.",
                profilePhoto: nil,
                isContact: true,
                isMutualContact: true,
                isVerified: true,
                isPremium: true,
                status: .online
            )
        )
    }
}
