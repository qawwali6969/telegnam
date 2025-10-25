//  VoiceMessageView.swift
//  Telegnam

import SwiftUI
import AVFoundation

struct VoiceMessageView: View {
    let voiceContent: VoiceContent
    let isOutgoing: Bool

    @State private var isPlaying = false
    @State private var progress: Double = 0
    @State private var audioPlayer: AVAudioPlayer?

    var body: some View {
        HStack(spacing: TelegramSpacing.sm) {
            // Play/Pause button
            Button(action: togglePlayback) {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 20))
                    .foregroundColor(isOutgoing ? .white : TelegramColors.blue)
            }
            .buttonStyle(.plain)

            // Waveform or Progress bar
            VStack(alignment: .leading, spacing: 4) {
                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        // Background
                        RoundedRectangle(cornerRadius: 2)
                            .fill(isOutgoing ? Color.white.opacity(0.3) : TelegramColors.separator)
                            .frame(height: 2)

                        // Progress
                        RoundedRectangle(cornerRadius: 2)
                            .fill(isOutgoing ? .white : TelegramColors.blue)
                            .frame(width: geometry.size.width * CGFloat(progress), height: 2)
                    }
                }
                .frame(height: 2)

                // Duration
                Text(formatDuration(voiceContent.duration))
                    .font(TelegramFonts.caption)
                    .foregroundColor(isOutgoing ? .white.opacity(0.8) : TelegramColors.secondaryText)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    private func togglePlayback() {
        if isPlaying {
            audioPlayer?.pause()
            isPlaying = false
        } else {
            playVoiceMessage()
        }
    }

    private func playVoiceMessage() {
        // In real implementation, this would load and play the audio file
        // For now, just simulate playback
        isPlaying = true
        progress = 0

        // Simulate progress
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
            if progress >= 1.0 {
                timer.invalidate()
                isPlaying = false
                progress = 0
            } else {
                progress += 0.01 * (Double(voiceContent.duration) / 10.0)
            }
        }

        print("🎵 Playing voice message: \(voiceContent.fileId)")

        // TODO: Actual playback implementation
        // guard let url = URL(string: voiceContent.fileId) else { return }
        // audioPlayer = try? AVAudioPlayer(contentsOf: url)
        // audioPlayer?.play()
    }

    private func formatDuration(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%d:%02d", minutes, remainingSeconds)
    }
}

#Preview {
    VStack(spacing: 20) {
        VoiceMessageView(
            voiceContent: VoiceContent(
                fileId: "test.m4a",
                duration: 15,
                waveform: nil
            ),
            isOutgoing: true
        )
        .frame(width: 200)
        .padding()
        .background(TelegramColors.outgoingBubble)
        .cornerRadius(18)

        VoiceMessageView(
            voiceContent: VoiceContent(
                fileId: "test.m4a",
                duration: 45,
                waveform: nil
            ),
            isOutgoing: false
        )
        .frame(width: 200)
        .padding()
        .background(TelegramColors.incomingBubble)
        .cornerRadius(18)
    }
    .padding()
}
