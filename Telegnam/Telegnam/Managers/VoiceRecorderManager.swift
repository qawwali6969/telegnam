//  VoiceRecorderManager.swift
//  Telegnam

import Foundation
import AVFoundation
import Combine

class VoiceRecorderManager: NSObject, ObservableObject {
    static let shared = VoiceRecorderManager()

    @Published private(set) var isRecording = false
    @Published private(set) var recordingDuration: TimeInterval = 0
    @Published private(set) var audioLevels: [Float] = []
    @Published private(set) var currentAudioLevel: Float = 0

    private var audioRecorder: AVAudioRecorder?
    private var recordingTimer: Timer?
    private var levelTimer: Timer?
    private var recordingURL: URL?

    private override init() {
        super.init()
        setupAudioSession()
    }

    private func setupAudioSession() {
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try audioSession.setActive(true)
            print("✅ Audio session configured")
        } catch {
            print("❌ Failed to setup audio session: \(error)")
        }
    }

    func startRecording() {
        guard !isRecording else { return }

        // Generate temporary file URL
        let tempDir = FileManager.default.temporaryDirectory
        let filename = "voice_\(UUID().uuidString).m4a"
        let fileURL = tempDir.appendingPathComponent(filename)
        recordingURL = fileURL

        // Configure recording settings
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100.0,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        do {
            audioRecorder = try AVAudioRecorder(url: fileURL, settings: settings)
            audioRecorder?.delegate = self
            audioRecorder?.isMeteringEnabled = true
            audioRecorder?.prepareToRecord()

            guard audioRecorder?.record() == true else {
                print("❌ Failed to start recording")
                return
            }

            isRecording = true
            recordingDuration = 0
            audioLevels = []

            // Start duration timer
            recordingTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
                self?.updateRecordingDuration()
            }

            // Start level metering timer
            levelTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
                self?.updateAudioLevel()
            }

            print("🎤 Recording started: \(fileURL.path)")

            // Haptic feedback
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()

        } catch {
            print("❌ Failed to create audio recorder: \(error)")
        }
    }

    func stopRecording(completion: @escaping (URL?) -> Void) {
        guard isRecording else {
            completion(nil)
            return
        }

        isRecording = false
        recordingTimer?.invalidate()
        levelTimer?.invalidate()
        recordingTimer = nil
        levelTimer = nil

        audioRecorder?.stop()

        let url = recordingURL
        recordingURL = nil
        audioLevels = []
        currentAudioLevel = 0

        print("🎤 Recording stopped: \(url?.path ?? "nil")")

        // Haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)

        completion(url)
    }

    func cancelRecording() {
        guard isRecording else { return }

        isRecording = false
        recordingTimer?.invalidate()
        levelTimer?.invalidate()
        recordingTimer = nil
        levelTimer = nil

        audioRecorder?.stop()
        audioRecorder?.deleteRecording()

        // Delete temp file
        if let url = recordingURL {
            try? FileManager.default.removeItem(at: url)
        }

        recordingURL = nil
        recordingDuration = 0
        audioLevels = []
        currentAudioLevel = 0

        print("🎤 Recording cancelled")

        // Haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
    }

    private func updateRecordingDuration() {
        guard let recorder = audioRecorder, recorder.isRecording else { return }
        recordingDuration = recorder.currentTime

        // Auto-stop at 10 minutes (Telegram's limit)
        if recordingDuration >= 600 {
            stopRecording { _ in }
        }
    }

    private func updateAudioLevel() {
        guard let recorder = audioRecorder, recorder.isRecording else { return }

        recorder.updateMeters()
        let power = recorder.averagePower(forChannel: 0)

        // Convert dB to linear scale (0.0 to 1.0)
        let normalizedLevel = powf(10.0, power / 20.0)
        currentAudioLevel = min(max(normalizedLevel, 0.0), 1.0)

        // Store for waveform visualization
        audioLevels.append(currentAudioLevel)

        // Keep only last 50 levels
        if audioLevels.count > 50 {
            audioLevels.removeFirst()
        }
    }

    func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

extension VoiceRecorderManager: AVAudioRecorderDelegate {
    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        if !flag {
            print("❌ Recording finished unsuccessfully")
            cancelRecording()
        }
    }

    func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        print("❌ Recording encode error: \(error?.localizedDescription ?? "unknown")")
        cancelRecording()
    }
}
