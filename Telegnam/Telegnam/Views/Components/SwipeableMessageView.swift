//  SwipeableMessageView.swift
//  Telegnam

import SwiftUI

struct SwipeableMessageView<Content: View>: View {
    let message: Message
    let content: Content
    let onReply: () -> Void

    @State private var offset: CGFloat = 0
    @State private var replyIconOpacity: Double = 0

    private let maxSwipe: CGFloat = 60
    private let triggerDistance: CGFloat = 40

    init(message: Message, onReply: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.message = message
        self.onReply = onReply
        self.content = content()
    }

    var body: some View {
        ZStack(alignment: message.isOutgoing ? .trailing : .leading) {
            // Reply icon background
            HStack {
                if !message.isOutgoing {
                    Image(systemName: "arrowshape.turn.up.left.fill")
                        .font(.system(size: 20))
                        .foregroundColor(TelegramColors.blue)
                        .opacity(replyIconOpacity)
                        .padding(.leading, TelegramSpacing.lg)

                    Spacer()
                }

                if message.isOutgoing {
                    Spacer()

                    Image(systemName: "arrowshape.turn.up.left.fill")
                        .font(.system(size: 20))
                        .foregroundColor(TelegramColors.blue)
                        .opacity(replyIconOpacity)
                        .padding(.trailing, TelegramSpacing.lg)
                }
            }

            // Message content
            content
                .offset(x: offset)
                .gesture(
                    DragGesture()
                        .onChanged { gesture in
                            handleDragChanged(translation: gesture.translation.width)
                        }
                        .onEnded { gesture in
                            handleDragEnded(translation: gesture.translation.width)
                        }
                )
        }
    }

    private func handleDragChanged(translation: CGFloat) {
        // Allow swipe right for incoming messages, left for outgoing
        let allowedSwipe = message.isOutgoing ? -translation : translation

        if allowedSwipe > 0 {
            // Damping effect: slower as you swipe further
            let progress = min(allowedSwipe / maxSwipe, 1.0)
            let dampedOffset = maxSwipe * (1 - pow(1 - progress, 2))

            offset = message.isOutgoing ? -dampedOffset : dampedOffset

            // Update reply icon opacity
            replyIconOpacity = Double(progress)
        }
    }

    private func handleDragEnded(translation: CGFloat) {
        let allowedSwipe = message.isOutgoing ? -translation : translation

        if allowedSwipe >= triggerDistance {
            // Trigger reply
            withAnimation(TelegramAnimations.spring) {
                offset = 0
                replyIconOpacity = 0
            }

            // Haptic feedback
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()

            // Call reply action
            onReply()
        } else {
            // Return to original position
            withAnimation(TelegramAnimations.spring) {
                offset = 0
                replyIconOpacity = 0
            }
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        SwipeableMessageView(
            message: Message(
                id: 1,
                chatId: 1,
                senderId: 1,
                content: .text("Swipe me to reply!"),
                date: Date(),
                isOutgoing: false,
                isRead: true,
                replyToMessageId: nil,
                forwardInfo: nil
            ),
            onReply: {
                print("Reply tapped!")
            }
        ) {
            MessageBubble(
                message: Message(
                    id: 1,
                    chatId: 1,
                    senderId: 1,
                    content: .text("Swipe me to reply!"),
                    date: Date(),
                    isOutgoing: false,
                    isRead: true,
                    replyToMessageId: nil,
                    forwardInfo: nil
                )
            )
        }

        SwipeableMessageView(
            message: Message(
                id: 2,
                chatId: 1,
                senderId: 0,
                content: .text("Swipe me too!"),
                date: Date(),
                isOutgoing: true,
                isRead: true,
                replyToMessageId: nil,
                forwardInfo: nil
            ),
            onReply: {
                print("Reply tapped!")
            }
        ) {
            MessageBubble(
                message: Message(
                    id: 2,
                    chatId: 1,
                    senderId: 0,
                    content: .text("Swipe me too!"),
                    date: Date(),
                    isOutgoing: true,
                    isRead: true,
                    replyToMessageId: nil,
                    forwardInfo: nil
                )
            )
        }
    }
    .padding()
}
