//  ArchivedChatsView.swift
//  Telegnam

import SwiftUI

struct ArchivedChatsView: View {
    @ObservedObject private var tdLibService = TDLibService.shared
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    var archivedChats: [Chat] {
        let archived = tdLibService.getArchivedChats()
        if searchText.isEmpty {
            return archived
        }
        return archived.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                TelegramColors.background
                    .ignoresSafeArea()

                if archivedChats.isEmpty {
                    // Empty state
                    VStack(spacing: 16) {
                        Image(systemName: "archivebox")
                            .font(.system(size: 64))
                            .foregroundColor(TelegramColors.secondaryText.opacity(0.5))

                        Text("No Archived Chats")
                            .font(TelegramFonts.title)
                            .foregroundColor(TelegramColors.primaryText)

                        Text("Archived chats will appear here")
                            .font(TelegramFonts.body)
                            .foregroundColor(TelegramColors.secondaryText)
                    }
                } else {
                    List {
                        ForEach(archivedChats) { chat in
                            NavigationLink(destination: ChatView(chat: chat)) {
                                ChatRow(chat: chat)
                            }
                            .listRowBackground(TelegramColors.background)
                            .listRowSeparator(.hidden)
                            .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                Button {
                                    unarchiveChat(chat)
                                } label: {
                                    Label("Unarchive", systemImage: "tray.and.arrow.up")
                                }
                                .tint(TelegramColors.blue)
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Archived Chats")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(TelegramColors.blue)
                }
            }
        }
    }

    private func unarchiveChat(_ chat: Chat) {
        withAnimation(TelegramAnimations.smooth) {
            tdLibService.unarchiveChat(chat.id)
        }

        // Haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}

#Preview {
    ArchivedChatsView()
}
