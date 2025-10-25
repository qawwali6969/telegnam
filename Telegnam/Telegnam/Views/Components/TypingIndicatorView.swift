//  TypingIndicatorView.swift
//  Telegnam

import SwiftUI

struct TypingIndicatorView: View {
    @State private var animating = false

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(TelegramColors.secondaryText)
                    .frame(width: 6, height: 6)
                    .scaleEffect(animating ? 1.0 : 0.6)
                    .animation(
                        Animation.easeInOut(duration: 0.6)
                            .repeatForever()
                            .delay(Double(index) * 0.2),
                        value: animating
                    )
            }

            Text("typing...")
                .font(TelegramFonts.caption)
                .foregroundColor(TelegramColors.secondaryText)
        }
        .onAppear {
            animating = true
        }
    }
}

// MARK: - Chat Title with Typing

struct ChatTitleView: View {
    let chat: Chat
    let isTyping: Bool

    var body: some View {
        VStack(spacing: 2) {
            Text(chat.title)
                .font(TelegramFonts.headline)
                .foregroundColor(TelegramColors.primaryText)

            if isTyping {
                TypingIndicatorView()
            } else if let status = userStatus {
                Text(status)
                    .font(TelegramFonts.caption)
                    .foregroundColor(TelegramColors.secondaryText)
            }
        }
    }

    private var userStatus: String? {
        // Get user status for private chats
        guard case .privateChat(let userId) = chat.type else {
            return memberCount
        }

        guard let user = TDLibService.shared.getUser(byId: userId) else {
            return nil
        }

        return user.status.displayText
    }

    private var memberCount: String? {
        // For groups, show member count
        if case .group = chat.type, let members = chat.members {
            return "\(members.count) members"
        } else if case .supergroup = chat.type, let members = chat.members {
            return "\(members.count) members"
        }
        return nil
    }
}

#Preview("Typing Indicator") {
    VStack(spacing: 20) {
        TypingIndicatorView()

        ChatTitleView(
            chat: Chat(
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
            ),
            isTyping: true
        )

        ChatTitleView(
            chat: Chat(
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
            ),
            isTyping: false
        )
    }
    .padding()
}
