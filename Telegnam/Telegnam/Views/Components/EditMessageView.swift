//  EditMessageView.swift
//  Telegnam

import SwiftUI

struct EditMessageView: View {
    let message: Message
    @Binding var isPresented: Bool

    @StateObject private var tdLibService = TDLibService.shared
    @State private var editedText: String
    @FocusState private var isTextFieldFocused: Bool

    init(message: Message, isPresented: Binding<Bool>) {
        self.message = message
        self._isPresented = isPresented

        // Initialize with current message text
        _editedText = State(initialValue: message.content.preview)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Text editor
                TextEditor(text: $editedText)
                    .font(TelegramFonts.body)
                    .padding(TelegramSpacing.md)
                    .frame(minHeight: 150)
                    .focused($isTextFieldFocused)
                    .scrollContentBackground(.hidden)
                    .background(TelegramColors.background)

                Spacer()

                // Character count
                HStack {
                    Spacer()

                    Text("\(editedText.count)")
                        .font(TelegramFonts.caption)
                        .foregroundColor(TelegramColors.secondaryText)
                        .padding(.horizontal, TelegramSpacing.md)
                        .padding(.bottom, TelegramSpacing.sm)
                }
            }
            .navigationTitle("Edit Message")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                    .foregroundColor(TelegramColors.blue)
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        saveEditedMessage()
                    }
                    .foregroundColor(TelegramColors.blue)
                    .disabled(editedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || editedText == message.content.preview)
                }
            }
            .onAppear {
                // Auto-focus text field
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    isTextFieldFocused = true
                }
            }
        }
    }

    private func saveEditedMessage() {
        let trimmedText = editedText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedText.isEmpty, trimmedText != message.content.preview else {
            isPresented = false
            return
        }

        // Edit message via TDLibService
        tdLibService.editMessage(
            chatId: message.chatId,
            messageId: message.id,
            newText: trimmedText
        )

        // Haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)

        // Close sheet
        isPresented = false
    }
}

#Preview {
    EditMessageView(
        message: Message(
            id: 1,
            chatId: 1,
            senderId: 1,
            content: .text("Hello, this is a test message that I want to edit!"),
            date: Date(),
            isOutgoing: true,
            isRead: true,
            replyToMessageId: nil,
            forwardInfo: nil
        ),
        isPresented: .constant(true)
    )
}
