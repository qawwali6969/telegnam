//  ChatProfileView.swift
//  Telegnam

import SwiftUI

struct ChatProfileView: View {
    let chat: Chat
    @StateObject private var hiddenChatsManager = HiddenChatsManager.shared
    @StateObject private var passcodeManager = PasscodeManager.shared
    @State private var showHideConfirmation = false
    @State private var showPasscodeSetup = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List {
            // Header section
            Section {
                VStack(spacing: 12) {
                    Circle()
                        .fill(Color.blue.opacity(0.3))
                        .frame(width: 80, height: 80)
                        .overlay(
                            Text(chat.title.prefix(1))
                                .font(.largeTitle)
                                .foregroundColor(.blue)
                        )

                    Text(chat.title)
                        .font(.title2)
                        .bold()

                    Text(chat.type.displayName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical)
            }

            // Actions section
            Section {
                Button(action: { }) {
                    Label("Search", systemImage: "magnifyingglass")
                }

                Button(action: { }) {
                    Label("Notifications", systemImage: "bell")
                }

                if chat.type.isGroup {
                    Button(action: { }) {
                        Label("Members", systemImage: "person.2")
                    }
                }
            }

            // Privacy section
            Section {
                Toggle(isOn: .constant(chat.isMuted)) {
                    Label("Mute", systemImage: "speaker.slash")
                }

                // Hide chat button
                Button(action: handleHideChat) {
                    HStack {
                        Label(
                            isHidden ? "Unhide Chat" : "Hide Chat",
                            systemImage: isHidden ? "eye" : "eye.slash"
                        )

                        Spacer()

                        if !passcodeManager.isPasscodeSet && !isHidden {
                            Image(systemName: "lock.fill")
                                .foregroundColor(.secondary)
                                .font(.caption)
                        }
                    }
                }
                .foregroundColor(isHidden ? .blue : .red)
            } header: {
                Text("Privacy")
            } footer: {
                if !passcodeManager.isPasscodeSet && !isHidden {
                    Text("You need to set up a passcode before hiding chats")
                }
            }

            // Other actions
            Section {
                Button(role: .destructive, action: { }) {
                    Label("Clear History", systemImage: "trash")
                }

                Button(role: .destructive, action: { }) {
                    Label("Delete Chat", systemImage: "trash.fill")
                }
            }
        }
        .navigationTitle("Info")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Hide this chat?", isPresented: $showHideConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Hide", role: .destructive) {
                hiddenChatsManager.hideChat(chat.id)
                dismiss()
            }
        } message: {
            Text("This chat will be completely hidden. You can reveal it by entering your passcode in Settings > Privacy and Security.")
        }
        .sheet(isPresented: $showPasscodeSetup) {
            NavigationStack {
                SetupPasscodeView(isPresented: $showPasscodeSetup)
            }
        }
    }

    private var isHidden: Bool {
        hiddenChatsManager.getAllHiddenChatIds().contains(chat.id)
    }

    private func handleHideChat() {
        if isHidden {
            // Unhide chat
            hiddenChatsManager.unhideChat(chat.id)
        } else {
            // Check if passcode is set
            if !passcodeManager.isPasscodeSet {
                showPasscodeSetup = true
            } else {
                showHideConfirmation = true
            }
        }
    }
}

#Preview {
    NavigationStack {
        ChatProfileView(chat: Chat(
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
        ))
    }
}
