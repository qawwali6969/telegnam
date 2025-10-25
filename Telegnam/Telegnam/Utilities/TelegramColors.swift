//  TelegramColors.swift
//  Telegnam

import SwiftUI

/// Telegram color scheme
struct TelegramColors {

    // MARK: - Primary Colors

    /// Main Telegram blue color
    static let blue = Color(red: 0.21, green: 0.56, blue: 0.93) // #3390EC

    /// Light blue for backgrounds
    static let lightBlue = Color(red: 0.85, green: 0.93, blue: 1.0) // #D9EEFF

    /// Dark blue for pressed states
    static let darkBlue = Color(red: 0.18, green: 0.47, blue: 0.78) // #2E78C6

    // MARK: - Message Bubbles

    /// Outgoing message bubble (user's messages)
    static let outgoingBubble = Color(red: 0.53, green: 0.82, blue: 0.44) // #87D266

    /// Incoming message bubble
    static let incomingBubble = Color(red: 0.95, green: 0.95, blue: 0.96) // #F2F2F5

    /// Outgoing bubble in dark mode
    static let outgoingBubbleDark = Color(red: 0.38, green: 0.63, blue: 0.31) // #61A04F

    /// Incoming bubble in dark mode
    static let incomingBubbleDark = Color(red: 0.18, green: 0.18, blue: 0.20) // #2E2E33

    // MARK: - Text Colors

    /// Primary text color
    static let primaryText = Color(red: 0.0, green: 0.0, blue: 0.0) // #000000

    /// Secondary text color
    static let secondaryText = Color(red: 0.56, green: 0.56, blue: 0.58) // #8E8E93

    /// Text on blue background
    static let textOnBlue = Color.white

    /// Text on outgoing bubble
    static let textOnOutgoing = Color.white

    /// Text on incoming bubble
    static let textOnIncoming = Color(red: 0.0, green: 0.0, blue: 0.0) // #000000

    // MARK: - Background Colors

    /// Main background
    static let background = Color(red: 0.98, green: 0.98, blue: 0.98) // #FAFAFA

    /// Chat background
    static let chatBackground = Color(red: 0.80, green: 0.84, blue: 0.85) // #CCD6DD (with pattern)

    /// Card/Cell background
    static let cardBackground = Color.white

    /// Separator color
    static let separator = Color(red: 0.78, green: 0.78, blue: 0.80) // #C6C6C8

    // MARK: - Avatar Gradients

    static let avatarGradients: [[Color]] = [
        // Red
        [Color(red: 0.95, green: 0.42, blue: 0.42), Color(red: 0.93, green: 0.24, blue: 0.24)],
        // Orange
        [Color(red: 0.98, green: 0.62, blue: 0.31), Color(red: 0.96, green: 0.49, blue: 0.18)],
        // Yellow
        [Color(red: 0.99, green: 0.82, blue: 0.24), Color(red: 0.98, green: 0.74, blue: 0.09)],
        // Green
        [Color(red: 0.53, green: 0.82, blue: 0.44), Color(red: 0.38, green: 0.74, blue: 0.29)],
        // Cyan
        [Color(red: 0.31, green: 0.81, blue: 0.89), Color(red: 0.20, green: 0.71, blue: 0.81)],
        // Blue
        [Color(red: 0.21, green: 0.56, blue: 0.93), Color(red: 0.15, green: 0.48, blue: 0.84)],
        // Purple
        [Color(red: 0.69, green: 0.48, blue: 0.96), Color(red: 0.60, green: 0.38, blue: 0.89)],
        // Pink
        [Color(red: 0.96, green: 0.42, blue: 0.69), Color(red: 0.93, green: 0.30, blue: 0.60)]
    ]

    // MARK: - Status Colors

    /// Online indicator
    static let online = Color(red: 0.38, green: 0.74, blue: 0.29) // #61BD4A

    /// Unread badge
    static let unreadBadge = Color(red: 0.58, green: 0.58, blue: 0.60) // #959598

    /// Unread mention badge
    static let mentionBadge = blue

    /// Pinned chat indicator
    static let pinned = secondaryText

    /// Muted indicator
    static let muted = secondaryText

    /// Verified badge
    static let verified = blue

    /// Premium badge
    static let premium = Color(red: 0.67, green: 0.47, blue: 0.96) // #AB78F5

    // MARK: - Service Colors

    /// Success/Done
    static let success = Color(red: 0.38, green: 0.74, blue: 0.29) // #61BD4A

    /// Error/Destructive
    static let error = Color(red: 0.93, green: 0.24, blue: 0.24) // #EE3D3D

    /// Warning
    static let warning = Color(red: 0.98, green: 0.62, blue: 0.31) // #FA9F4F

    // MARK: - Helper Functions

    /// Get avatar gradient for user ID
    static func avatarGradient(for userId: Int64) -> LinearGradient {
        let index = abs(Int(userId) % avatarGradients.count)
        let colors = avatarGradients[index]
        return LinearGradient(
            colors: colors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    /// Get adaptive color (light/dark mode)
    static func adaptive(light: Color, dark: Color) -> Color {
        return Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }
}

// MARK: - Color Extensions

extension Color {
    /// Telegram blue
    static let telegramBlue = TelegramColors.blue

    /// Outgoing message bubble
    static let outgoingMessage = TelegramColors.adaptive(
        light: TelegramColors.outgoingBubble,
        dark: TelegramColors.outgoingBubbleDark
    )

    /// Incoming message bubble
    static let incomingMessage = TelegramColors.adaptive(
        light: TelegramColors.incomingBubble,
        dark: TelegramColors.incomingBubbleDark
    )

    /// Chat background
    static let chatBackground = TelegramColors.chatBackground
}
