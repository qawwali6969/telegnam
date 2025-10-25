//  ReactionPickerView.swift
//  Telegnam

import SwiftUI

struct ReactionPickerView: View {
    let message: Message
    @Binding var isPresented: Bool

    @StateObject private var tdLibService = TDLibService.shared

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Reactions")
                    .font(TelegramFonts.headline)
                    .foregroundColor(TelegramColors.primaryText)

                Spacer()

                Button(action: { isPresented = false }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(TelegramColors.secondaryText)
                }
            }
            .padding(.horizontal, TelegramSpacing.md)
            .padding(.vertical, TelegramSpacing.sm)

            Divider()

            // Reactions grid
            ScrollView {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(MessageReaction.availableReactions, id: \.self) { emoji in
                        ReactionButton(
                            emoji: emoji,
                            isSelected: isReactionChosen(emoji),
                            count: reactionCount(emoji)
                        ) {
                            selectReaction(emoji)
                        }
                    }
                }
                .padding(TelegramSpacing.md)
            }
        }
        .frame(height: 400)
        .background(TelegramColors.background)
        .cornerRadius(TelegramRadius.xl, corners: [.topLeft, .topRight])
    }

    private func isReactionChosen(_ emoji: String) -> Bool {
        message.reactions.first(where: { $0.emoji == emoji })?.isChosen ?? false
    }

    private func reactionCount(_ emoji: String) -> Int {
        message.reactions.first(where: { $0.emoji == emoji })?.count ?? 0
    }

    private func selectReaction(_ emoji: String) {
        tdLibService.toggleReaction(
            chatId: message.chatId,
            messageId: message.id,
            emoji: emoji
        )

        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()

        // Close picker after selection
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            isPresented = false
        }
    }
}

struct ReactionButton: View {
    let emoji: String
    let isSelected: Bool
    let count: Int
    let onTap: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
            }
            onTap()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation {
                    isPressed = false
                }
            }
        }) {
            VStack(spacing: 4) {
                Text(emoji)
                    .font(.system(size: 32))
                    .scaleEffect(isPressed ? 1.2 : (isSelected ? 1.1 : 1.0))

                if count > 0 {
                    Text("\(count)")
                        .font(TelegramFonts.caption)
                        .foregroundColor(isSelected ? TelegramColors.blue : TelegramColors.secondaryText)
                }
            }
            .frame(width: 50, height: 50)
            .background(
                RoundedRectangle(cornerRadius: TelegramRadius.md)
                    .fill(isSelected ? TelegramColors.blue.opacity(0.1) : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: TelegramRadius.md)
                    .stroke(isSelected ? TelegramColors.blue : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

// Custom corner radius modifier
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

#Preview {
    ReactionPickerView(
        message: Message(
            id: 1,
            chatId: 1,
            senderId: 1,
            content: .text("Test message"),
            date: Date(),
            isOutgoing: true,
            isRead: true,
            replyToMessageId: nil,
            forwardInfo: nil
        ),
        isPresented: .constant(true)
    )
}
