//  Chat.swift
//  Telegnam

import Foundation

struct Chat: Identifiable, Codable, Hashable {
    let id: Int64
    var title: String
    var type: ChatType
    var photo: ProfilePhoto?
    var lastMessage: Message?
    var unreadCount: Int
    var isPinned: Bool
    var isMuted: Bool
    var isHidden: Bool // Our custom property for hidden chats
    var isArchived: Bool = false // Whether the chat is archived
    var members: [User]?

    var isEmptyChat: Bool {
        lastMessage == nil
    }
}

enum ChatType: Codable, Hashable {
    case privateChat(userId: Int64)
    case group(groupId: Int64)
    case supergroup(supergroupId: Int64)
    case channel(channelId: Int64)
    case bot(botId: Int64)
    case secretChat(secretChatId: Int64)

    var displayName: String {
        switch self {
        case .privateChat:
            return "Private Chat"
        case .group:
            return "Group"
        case .supergroup:
            return "Supergroup"
        case .channel:
            return "Channel"
        case .bot:
            return "Bot"
        case .secretChat:
            return "Secret Chat"
        }
    }

    var isGroup: Bool {
        switch self {
        case .group, .supergroup:
            return true
        default:
            return false
        }
    }

    var isChannel: Bool {
        if case .channel = self {
            return true
        }
        return false
    }
}
