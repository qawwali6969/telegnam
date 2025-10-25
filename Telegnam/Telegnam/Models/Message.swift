//  Message.swift
//  Telegnam

import Foundation

struct Message: Identifiable, Codable, Hashable {
    let id: Int64
    let chatId: Int64
    let senderId: Int64
    var content: MessageContent
    var date: Date
    var isOutgoing: Bool
    var isRead: Bool
    var replyToMessageId: Int64?
    var forwardInfo: ForwardInfo?
    var editDate: Date? // When the message was last edited
    var isPinned: Bool = false // Whether the message is pinned
    var reactions: [MessageReaction] = [] // Reactions on this message
    var linkPreview: LinkPreview? // Link preview for URLs in text messages

    var isVisible: Bool {
        // Messages in hidden chats should be invisible when chats are hidden
        true
    }

    var isEdited: Bool {
        editDate != nil
    }

    var hasReactions: Bool {
        !reactions.isEmpty
    }
}

enum MessageContent: Codable, Hashable {
    case text(String)
    case photo(PhotoContent)
    case video(VideoContent)
    case audio(AudioContent)
    case voice(VoiceContent)
    case document(DocumentContent)
    case sticker(StickerContent)
    case animation(AnimationContent)
    case location(LocationContent)
    case contact(ContactContent)
    case poll(PollContent)
    case unsupported

    var preview: String {
        switch self {
        case .text(let text):
            return text
        case .photo:
            return "Photo"
        case .video:
            return "Video"
        case .audio:
            return "Audio"
        case .voice:
            return "Voice message"
        case .document:
            return "Document"
        case .sticker:
            return "Sticker"
        case .animation:
            return "GIF"
        case .location:
            return "Location"
        case .contact:
            return "Contact"
        case .poll:
            return "Poll"
        case .unsupported:
            return "Unsupported message"
        }
    }
}

struct PhotoContent: Codable, Hashable {
    let fileId: String
    let width: Int
    let height: Int
    let caption: String?
}

struct VideoContent: Codable, Hashable {
    let fileId: String
    let duration: Int
    let width: Int
    let height: Int
    let caption: String?
}

struct AudioContent: Codable, Hashable {
    let fileId: String
    let duration: Int
    let title: String?
    let performer: String?
}

struct VoiceContent: Codable, Hashable {
    let fileId: String
    let duration: Int
    let waveform: Data?
}

struct DocumentContent: Codable, Hashable {
    let fileId: String
    let fileName: String
    let mimeType: String
}

struct StickerContent: Codable, Hashable {
    let fileId: String
    let emoji: String?
}

struct AnimationContent: Codable, Hashable {
    let fileId: String
    let width: Int
    let height: Int
}

struct LocationContent: Codable, Hashable {
    let latitude: Double
    let longitude: Double
}

struct ContactContent: Codable, Hashable {
    let phoneNumber: String
    let firstName: String
    let lastName: String?
}

struct PollContent: Codable, Hashable {
    let question: String
    let options: [PollOption]
    let isClosed: Bool
}

struct PollOption: Codable, Hashable {
    let text: String
    let voterCount: Int
}

struct ForwardInfo: Codable, Hashable {
    let origin: ForwardOrigin
    let date: Date
    let fromChatId: Int64?
    let fromMessageId: Int64?
}

enum ForwardOrigin: Codable, Hashable {
    case user(userId: Int64)
    case channel(chatId: Int64, authorSignature: String?)
    case hiddenUser(senderName: String)
}

struct MessageReaction: Codable, Hashable, Identifiable {
    let emoji: String
    var count: Int
    var isChosen: Bool // Whether current user reacted with this emoji

    var id: String { emoji }

    static let availableReactions: [String] = [
        "👍", "👎", "❤️", "🔥", "🥰", "👏",
        "😁", "🤔", "🤯", "😱", "🤬", "😢",
        "🎉", "🤩", "🤮", "💩", "🙏", "👌",
        "🕊", "🤡", "🥱", "🥴", "😍", "🐳",
        "❤️‍🔥", "🌚", "🌭", "💯", "🤣", "⚡️",
        "🍌", "🏆", "💔", "🤨", "😐", "🍓",
        "🍾", "💋", "🖕", "😈", "😴", "😭",
        "🤓", "👻", "👨‍💻", "👀", "🎃", "🙈",
        "😇", "😨", "🤝", "✍️", "🤗", "🫡",
        "🎅", "🎄", "☃️", "💅", "🤪", "🗿",
        "🆒", "💘", "🙉", "🦄", "😘", "💊",
        "🙊", "😎", "👾", "🤷‍♂️", "🤷", "🤷‍♀️"
    ]
}

struct LinkPreview: Codable, Hashable {
    let url: String
    let title: String?
    let description: String?
    let imageUrl: String?
    let siteName: String?
}
