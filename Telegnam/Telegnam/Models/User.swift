//  User.swift
//  Telegnam

import Foundation

struct User: Identifiable, Codable, Hashable {
    let id: Int64
    var firstName: String
    var lastName: String?
    var username: String?
    var phoneNumber: String?
    var bio: String?
    var profilePhoto: ProfilePhoto?
    var isContact: Bool
    var isMutualContact: Bool
    var isVerified: Bool
    var isPremium: Bool
    var status: UserStatus

    var fullName: String {
        if let lastName = lastName {
            return "\(firstName) \(lastName)"
        }
        return firstName
    }

    var displayName: String {
        if let username = username {
            return "@\(username)"
        }
        return fullName
    }
}

struct ProfilePhoto: Codable, Hashable {
    let small: String?
    let big: String?
}

enum UserStatus: Codable, Hashable {
    case online
    case offline(lastSeen: Date?)
    case recently
    case lastWeek
    case lastMonth

    var displayText: String {
        switch self {
        case .online:
            return "online"
        case .offline(let lastSeen):
            if let date = lastSeen {
                return "last seen \(date.timeAgoString())"
            }
            return "offline"
        case .recently:
            return "last seen recently"
        case .lastWeek:
            return "last seen within a week"
        case .lastMonth:
            return "last seen within a month"
        }
    }
}

extension Date {
    func timeAgoString() -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: self, relativeTo: Date())
    }
}
