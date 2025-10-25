//  SettingsView.swift
//  Telegnam

import SwiftUI

struct SettingsView: View {
    @StateObject private var tdLibService = TDLibService.shared

    var body: some View {
        List {
            // User profile section
            Section {
                HStack(spacing: 16) {
                    Circle()
                        .fill(Color.blue.opacity(0.3))
                        .frame(width: 60, height: 60)
                        .overlay(
                            Text(currentUser?.firstName.prefix(1) ?? "U")
                                .font(.title)
                                .foregroundColor(.blue)
                        )

                    VStack(alignment: .leading, spacing: 4) {
                        Text(currentUser?.fullName ?? "User")
                            .font(.headline)

                        if let username = currentUser?.username {
                            Text("@\(username)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        if let phoneNumber = currentUser?.phoneNumber {
                            Text(phoneNumber)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }

                    Spacer()
                }
                .padding(.vertical, 8)
            }

            // Account settings
            Section {
                NavigationLink(destination: Text("Account")) {
                    Label("Account", systemImage: "person.circle")
                }

                NavigationLink(destination: PrivacySecurityView()) {
                    Label("Privacy and Security", systemImage: "lock.shield")
                }

                NavigationLink(destination: Text("Data and Storage")) {
                    Label("Data and Storage", systemImage: "internaldrive")
                }

                NavigationLink(destination: Text("Chat Settings")) {
                    Label("Chat Settings", systemImage: "message")
                }
            }

            // Appearance
            Section {
                NavigationLink(destination: Text("Appearance")) {
                    Label("Appearance", systemImage: "paintbrush")
                }

                NavigationLink(destination: Text("Notifications")) {
                    Label("Notifications and Sounds", systemImage: "bell")
                }
            }

            // Help
            Section {
                NavigationLink(destination: Text("Help")) {
                    Label("Help", systemImage: "questionmark.circle")
                }

                NavigationLink(destination: Text("FAQ")) {
                    Label("Telegram FAQ", systemImage: "book")
                }
            }
        }
        .navigationTitle("Settings")
    }

    private var currentUser: User? {
        tdLibService.getCurrentUser()
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
