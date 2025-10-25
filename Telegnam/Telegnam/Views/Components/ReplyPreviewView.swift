//  ReplyPreviewView.swift
//  Telegnam

import SwiftUI

struct ReplyPreviewView: View {
    let message: Message
    let onCancel: () -> Void

    var body: some View {
        HStack(spacing: TelegramSpacing.md) {
            // Vertical line
            Rectangle()
                .fill(TelegramColors.blue)
                .frame(width: 3)

            VStack(alignment: .leading, spacing: 2) {
                // Sender name
                Text(senderName)
                    .font(TelegramFonts.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(TelegramColors.blue)

                // Message preview
                Text(message.content.preview)
                    .font(TelegramFonts.subheadline)
                    .foregroundColor(TelegramColors.secondaryText)
                    .lineLimit(1)
            }

            Spacer()

            // Cancel button
            Button(action: onCancel) {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(TelegramColors.secondaryText)
                    .frame(width: 20, height: 20)
            }
        }
        .padding(TelegramSpacing.md)
        .background(TelegramColors.cardBackground)
        .overlay(
            Rectangle()
                .frame(height: 0.5)
                .foregroundColor(TelegramColors.separator),
            alignment: .bottom
        )
    }

    private var senderName: String {
        if message.isOutgoing {
            return "You"
        } else {
            // In real app, get sender's name from TDLibService
            return "User"
        }
    }
}

#Preview {
    VStack {
        ReplyPreviewView(
            message: Message(
                id: 1,
                chatId: 1,
                senderId: 1,
                content: .text("This is the message being replied to"),
                date: Date(),
                isOutgoing: false,
                isRead: true,
                replyToMessageId: nil,
                forwardInfo: nil
            ),
            onCancel: {}
        )
        Spacer()
    }
}
