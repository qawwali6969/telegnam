//  VoiceRecordingView.swift
//  Telegnam

import SwiftUI

struct VoiceRecordingView: View {
    @StateObject private var recorder = VoiceRecorderManager.shared
    @State private var dragOffset: CGFloat = 0
    @State private var showCancelHint = false

    let onSend: (URL) -> Void
    let onCancel: () -> Void

    private let cancelThreshold: CGFloat = -120

    var body: some View {
        HStack(spacing: TelegramSpacing.md) {
            // Cancel hint
            if dragOffset < -30 {
                VStack(spacing: 4) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.red)

                    Text("Release to cancel")
                        .font(TelegramFonts.caption)
                        .foregroundColor(.red)
                }
                .opacity(min(1.0, abs(dragOffset) / 100))
                .transition(.opacity)
            }

            Spacer()

            // Waveform visualization
            HStack(alignment: .center, spacing: 2) {
                ForEach(Array(recorder.audioLevels.enumerated()), id: \.offset) { index, level in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(TelegramColors.blue)
                        .frame(width: 3, height: max(4, CGFloat(level) * 30))
                        .animation(.easeOut(duration: 0.1), value: level)
                }
            }
            .frame(height: 30)

            // Duration
            Text(recorder.formatDuration(recorder.recordingDuration))
                .font(TelegramFonts.body.monospacedDigit())
                .foregroundColor(dragOffset < cancelThreshold / 2 ? .red : TelegramColors.primaryText)
                .animation(.easeOut, value: dragOffset)

            // Microphone button
            Circle()
                .fill(dragOffset < cancelThreshold / 2 ? Color.red : TelegramColors.blue)
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: "mic.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                )
                .scaleEffect(recorder.isRecording ? 1.0 + (Double(recorder.currentAudioLevel) * 0.2) : 1.0)
                .animation(.easeOut(duration: 0.1), value: recorder.currentAudioLevel)
                .offset(x: dragOffset)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            // Only allow left drag
                            if value.translation.width < 0 {
                                dragOffset = value.translation.width
                            }
                        }
                        .onEnded { value in
                            if dragOffset < cancelThreshold {
                                cancelRecording()
                            } else {
                                withAnimation(.spring()) {
                                    dragOffset = 0
                                }
                            }
                        }
                )
        }
        .padding(.horizontal, TelegramSpacing.md)
        .padding(.vertical, TelegramSpacing.sm)
        .background(
            TelegramColors.cardBackground
                .shadow(color: TelegramShadows.card(), radius: 8, y: -2)
        )
        .onAppear {
            recorder.startRecording()
        }
    }

    private func cancelRecording() {
        recorder.cancelRecording()
        onCancel()
    }
}

#Preview {
    VoiceRecordingView(
        onSend: { _ in },
        onCancel: {}
    )
}
