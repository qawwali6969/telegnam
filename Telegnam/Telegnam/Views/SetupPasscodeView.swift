//  SetupPasscodeView.swift
//  Telegnam

import SwiftUI

struct SetupPasscodeView: View {
    @Binding var isPresented: Bool
    @StateObject private var passcodeManager = PasscodeManager.shared
    @StateObject private var biometricManager = BiometricManager.shared

    @State private var passcode: String = ""
    @State private var confirmPasscode: String = ""
    @State private var step: SetupStep = .initial
    @State private var showBiometricOption = false
    @State private var enableBiometric = false
    @State private var showRecoveryCode = false
    @State private var recoveryCode: String = ""

    enum SetupStep {
        case initial
        case confirm
        case biometric
        case complete
    }

    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 8) {
                Image(systemName: stepIcon)
                    .font(.system(size: 60))
                    .foregroundColor(.blue)

                Text(stepTitle)
                    .font(.title2)
                    .bold()

                Text(stepDescription)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding(.top, 40)

            Spacer()

            // Content based on step
            switch step {
            case .initial, .confirm:
                PasscodeInputView(passcode: $passcode, placeholder: stepPlaceholder)

            case .biometric:
                VStack(spacing: 20) {
                    Toggle(isOn: $enableBiometric) {
                        HStack {
                            Image(systemName: biometricManager.availableBiometricType() == .faceID ? "faceid" : "touchid")
                                .font(.title)

                            VStack(alignment: .leading) {
                                Text("Enable \(biometricManager.getBiometricTypeString())")
                                    .font(.headline)

                                Text("Unlock hidden chats with \(biometricManager.getBiometricTypeString())")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                .padding()

            case .complete:
                VStack(spacing: 16) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.green)

                    Text("Passcode Set Successfully!")
                        .font(.title3)
                        .bold()

                    if !recoveryCode.isEmpty {
                        VStack(spacing: 12) {
                            Text("Your Recovery Code")
                                .font(.headline)

                            Text(recoveryCode)
                                .font(.system(.body, design: .monospaced))
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(8)
                                .textSelection(.enabled)

                            Text("This code has been saved to your Saved Messages. Keep it safe!")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding()
                    }
                }
            }

            Spacer()

            // Action buttons
            VStack(spacing: 12) {
                Button(action: handleNext) {
                    Text(buttonTitle)
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isNextEnabled ? Color.blue : Color.gray)
                        .cornerRadius(12)
                }
                .disabled(!isNextEnabled)

                if step != .complete {
                    Button("Cancel") {
                        isPresented = false
                    }
                    .foregroundColor(.red)
                }
            }
            .padding()
        }
        .onAppear {
            showBiometricOption = biometricManager.isBiometricAvailable()
        }
    }

    // MARK: - Computed Properties

    private var stepIcon: String {
        switch step {
        case .initial:
            return "lock.circle"
        case .confirm:
            return "checkmark.circle"
        case .biometric:
            return biometricManager.availableBiometricType() == .faceID ? "faceid" : "touchid"
        case .complete:
            return "checkmark.circle.fill"
        }
    }

    private var stepTitle: String {
        switch step {
        case .initial:
            return "Set Passcode"
        case .confirm:
            return "Confirm Passcode"
        case .biometric:
            return "Biometric Authentication"
        case .complete:
            return "All Set!"
        }
    }

    private var stepDescription: String {
        switch step {
        case .initial:
            return "Create a passcode to protect your hidden chats"
        case .confirm:
            return "Enter your passcode again to confirm"
        case .biometric:
            return "Use biometric authentication for quick access"
        case .complete:
            return "Your hidden chats are now protected"
        }
    }

    private var stepPlaceholder: String {
        switch step {
        case .initial:
            return "Enter passcode"
        case .confirm:
            return "Confirm passcode"
        default:
            return ""
        }
    }

    private var buttonTitle: String {
        switch step {
        case .initial, .confirm:
            return "Continue"
        case .biometric:
            return "Continue"
        case .complete:
            return "Done"
        }
    }

    private var isNextEnabled: Bool {
        switch step {
        case .initial, .confirm:
            return passcode.count >= 4
        case .biometric, .complete:
            return true
        }
    }

    // MARK: - Actions

    private func handleNext() {
        switch step {
        case .initial:
            confirmPasscode = passcode
            passcode = ""
            step = .confirm

        case .confirm:
            if passcode == confirmPasscode {
                // Save passcode
                passcodeManager.setPasscode(passcode)

                // Get recovery code
                if let code = RecoveryCodeManager.shared.getRecoveryCode() {
                    recoveryCode = code
                }

                if showBiometricOption {
                    step = .biometric
                } else {
                    step = .complete
                }
            } else {
                // Passcodes don't match
                passcode = ""
                confirmPasscode = ""
                step = .initial
            }

        case .biometric:
            passcodeManager.enableBiometric(enableBiometric)
            step = .complete

        case .complete:
            isPresented = false
        }
    }
}

struct PasscodeInputView: View {
    @Binding var passcode: String
    let placeholder: String
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(spacing: 16) {
            SecureField(placeholder, text: $passcode)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.numberPad)
                .font(.title3)
                .multilineTextAlignment(.center)
                .focused($isFocused)
                .padding(.horizontal, 40)

            // Passcode dots indicator
            HStack(spacing: 12) {
                ForEach(0..<6, id: \.self) { index in
                    Circle()
                        .fill(index < passcode.count ? Color.blue : Color.gray.opacity(0.3))
                        .frame(width: 12, height: 12)
                }
            }
        }
        .onAppear {
            isFocused = true
        }
    }
}

#Preview {
    SetupPasscodeView(isPresented: .constant(true))
}
