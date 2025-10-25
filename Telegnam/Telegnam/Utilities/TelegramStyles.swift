//  TelegramStyles.swift
//  Telegnam

import SwiftUI

// MARK: - Typography

struct TelegramFonts {
    /// Title font (18pt, semibold)
    static let title = Font.system(size: 18, weight: .semibold)

    /// Large title (28pt, bold)
    static let largeTitle = Font.system(size: 28, weight: .bold)

    /// Headline (17pt, semibold)
    static let headline = Font.system(size: 17, weight: .semibold)

    /// Body text (17pt, regular)
    static let body = Font.system(size: 17, weight: .regular)

    /// Subheadline (15pt, regular)
    static let subheadline = Font.system(size: 15, weight: .regular)

    /// Caption (13pt, regular)
    static let caption = Font.system(size: 13, weight: .regular)

    /// Caption 2 (11pt, regular)
    static let caption2 = Font.system(size: 11, weight: .regular)

    /// Message text (17pt, regular)
    static let messageText = Font.system(size: 17, weight: .regular)

    /// Message time (12pt, regular)
    static let messageTime = Font.system(size: 12, weight: .regular)
}

// MARK: - Spacing

struct TelegramSpacing {
    /// Extra small spacing (4pt)
    static let xs: CGFloat = 4

    /// Small spacing (8pt)
    static let sm: CGFloat = 8

    /// Medium spacing (12pt)
    static let md: CGFloat = 12

    /// Large spacing (16pt)
    static let lg: CGFloat = 16

    /// Extra large spacing (24pt)
    static let xl: CGFloat = 24

    /// 2X large spacing (32pt)
    static let xxl: CGFloat = 32
}

// MARK: - Corner Radius

struct TelegramRadius {
    /// Small radius (8pt) - buttons, small elements
    static let sm: CGFloat = 8

    /// Medium radius (12pt) - cards, cells
    static let md: CGFloat = 12

    /// Large radius (18pt) - message bubbles
    static let lg: CGFloat = 18

    /// Extra large radius (24pt)
    static let xl: CGFloat = 24

    /// Circle radius
    static let circle: CGFloat = 1000
}

// MARK: - Shadows

struct TelegramShadows {
    /// Light shadow for cards
    static let card = {
        Color.black.opacity(0.05)
    }

    /// Medium shadow for popups
    static let popup = {
        Color.black.opacity(0.10)
    }

    /// Heavy shadow for modals
    static let modal = {
        Color.black.opacity(0.20)
    }
}

// MARK: - Animations

struct TelegramAnimations {
    /// Quick animation (0.2s)
    static let quick = Animation.easeOut(duration: 0.2)

    /// Standard animation (0.3s)
    static let standard = Animation.easeInOut(duration: 0.3)

    /// Smooth animation (0.4s)
    static let smooth = Animation.easeInOut(duration: 0.4)

    /// Spring animation
    static let spring = Animation.spring(response: 0.4, dampingFraction: 0.7, blendDuration: 0)

    /// Bouncy spring
    static let bouncy = Animation.spring(response: 0.3, dampingFraction: 0.6, blendDuration: 0)
}

// MARK: - Sizes

struct TelegramSizes {
    /// Avatar sizes
    struct Avatar {
        static let small: CGFloat = 40
        static let medium: CGFloat = 56
        static let large: CGFloat = 80
        static let xlarge: CGFloat = 120
    }

    /// Icon sizes
    struct Icon {
        static let small: CGFloat = 16
        static let medium: CGFloat = 24
        static let large: CGFloat = 32
    }

    /// Badge sizes
    struct Badge {
        static let small: CGFloat = 20
        static let medium: CGFloat = 24
    }
}

// MARK: - Custom View Modifiers

struct MessageBubbleStyle: ViewModifier {
    let isOutgoing: Bool

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, TelegramSpacing.md)
            .padding(.vertical, TelegramSpacing.sm)
            .background(
                isOutgoing ? Color.outgoingMessage : Color.incomingMessage
            )
            .foregroundColor(
                isOutgoing ? TelegramColors.textOnOutgoing : TelegramColors.textOnIncoming
            )
            .cornerRadius(TelegramRadius.lg)
    }
}

struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(TelegramColors.cardBackground)
            .cornerRadius(TelegramRadius.md)
            .shadow(color: TelegramShadows.card(), radius: 8, y: 2)
    }
}

struct TelegramButtonStyle: ButtonStyle {
    var color: Color = TelegramColors.blue
    var isDestructive: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(TelegramFonts.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, TelegramSpacing.md)
            .background(
                isDestructive ? TelegramColors.error : color
            )
            .cornerRadius(TelegramRadius.md)
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(TelegramAnimations.quick, value: configuration.isPressed)
    }
}

// MARK: - View Extensions

extension View {
    /// Apply message bubble style
    func messageBubbleStyle(isOutgoing: Bool) -> some View {
        modifier(MessageBubbleStyle(isOutgoing: isOutgoing))
    }

    /// Apply card style
    func cardStyle() -> some View {
        modifier(CardStyle())
    }

    /// Telegram button style
    func telegramButtonStyle(color: Color = TelegramColors.blue, isDestructive: Bool = false) -> some View {
        buttonStyle(TelegramButtonStyle(color: color, isDestructive: isDestructive))
    }
}
