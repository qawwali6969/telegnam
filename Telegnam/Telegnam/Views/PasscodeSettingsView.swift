//  PasscodeSettingsView.swift
//  Telegnam

import SwiftUI

struct PasscodeSettingsView: View {
    @StateObject private var passcodeManager = PasscodeManager.shared
    @StateObject private var biometricManager = BiometricManager.shared
    @StateObject private var hiddenChatsManager = HiddenChatsManager.shared

    @State private var showChangePasscode = false
    @State private var showRemoveConfirmation = false
    @State private var showPasscodeEntry = false
    @State private var pendingAction: PendingAction?
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var appState: AppState

    enum PendingAction {
        case revealChats
        case changePasscode
        case removePasscode
    }

    var body: some View {
        List {
            // Biometric section
            if biometricManager.isBiometricAvailable() {
                Section {
                    Toggle(isOn: biometricBinding) {
                        HStack {
                            Image(systemName: biometricManager.availableBiometricType() == .faceID ? "faceid" : "touchid")
                                .font(.title3)
                                .foregroundColor(.blue)

                            Text("Unlock with \(biometricManager.getBiometricTypeString())")
                        }
                    }
                } footer: {
                    Text("Use \(biometricManager.getBiometricTypeString()) to quickly unlock hidden chats")
                }
            }

            // Hidden chats section
            if !hiddenChatsManager.getAllHiddenChatIds().isEmpty {
                Section {
                    Button(action: { toggleHiddenChats() }) {
                        HStack {
                            Label(
                                appState.hiddenChatsRevealed ? "Hide Chats Again" : "Reveal Hidden Chats",
                                systemImage: appState.hiddenChatsRevealed ? "eye.slash" : "eye"
                            )
                            .foregroundColor(.primary)

                            Spacer()

                            Text("\(hiddenChatsManager.getAllHiddenChatIds().count)")
                                .foregroundColor(.secondary)

                            if appState.hiddenChatsRevealed {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                            }
                        }
                    }
                } header: {
                    Text("Hidden Chats")
                } footer: {
                    Text("You have \(hiddenChatsManager.getAllHiddenChatIds().count) hidden chat(s). Tap to reveal them.")
                }
            }

            // Passcode management
            Section {
                Button(action: { handleChangePasscode() }) {
                    Label("Change Passcode", systemImage: "key")
                        .foregroundColor(.blue)
                }

                Button(role: .destructive, action: { showRemoveConfirmation = true }) {
                    Label("Remove Passcode", systemImage: "trash")
                }
            } header: {
                Text("Passcode")
            } footer: {
                Text("Removing passcode will also unhide all hidden chats")
            }

            // Recovery code section
            Section {
                NavigationLink(destination: RecoveryCodeView()) {
                    Label("View Recovery Code", systemImage: "key.fill")
                }
            } header: {
                Text("Recovery")
            } footer: {
                Text("Use your recovery code if you forget your passcode")
            }
        }
        .navigationTitle("Passcode Lock")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Remove Passcode?", isPresented: $showRemoveConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Remove", role: .destructive) {
                pendingAction = .removePasscode
                showPasscodeEntry = true
            }
        } message: {
            Text("This will remove passcode protection and unhide all hidden chats. This action cannot be undone.")
        }
        .sheet(isPresented: $showPasscodeEntry) {
            PasscodeEntryView(isPresented: $showPasscodeEntry) {
                handlePasscodeSuccess()
            }
        }
        .sheet(isPresented: $showChangePasscode) {
            ChangePasscodeView(isPresented: $showChangePasscode)
        }
    }

    private var biometricBinding: Binding<Bool> {
        Binding(
            get: { passcodeManager.isBiometricEnabled },
            set: { newValue in
                passcodeManager.enableBiometric(newValue)
            }
        )
    }

    private func toggleHiddenChats() {
        if appState.hiddenChatsRevealed {
            // Hide chats immediately
            appState.hideChatsAutomatically()
        } else {
            // Require passcode to reveal
            pendingAction = .revealChats
            showPasscodeEntry = true
        }
    }

    private func handleChangePasscode() {
        pendingAction = .changePasscode
        showPasscodeEntry = true
    }

    private func handlePasscodeSuccess() {
        guard let action = pendingAction else { return }

        switch action {
        case .revealChats:
            appState.revealHiddenChats()

        case .changePasscode:
            showChangePasscode = true

        case .removePasscode:
            // This would be handled via PasscodeEntryView with verification
            // For now, just dismiss
            dismiss()
        }

        pendingAction = nil
    }
}

struct ChangePasscodeView: View {
    @Binding var isPresented: Bool
    @StateObject private var passcodeManager = PasscodeManager.shared

    @State private var oldPasscode: String = ""
    @State private var newPasscode: String = ""
    @State private var confirmPasscode: String = ""
    @State private var step: ChangeStep = .enterOld
    @State private var showError: Bool = false
    @State private var errorMessage: String = ""

    enum ChangeStep {
        case enterOld
        case enterNew
        case confirmNew
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "key.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                    .padding(.top, 40)

                Text(stepTitle)
                    .font(.title2)
                    .bold()

                Text(stepDescription)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Spacer()

                PasscodeInputView(passcode: currentPasscodeBinding, placeholder: stepPlaceholder)

                if showError {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundColor(.red)
                }

                Spacer()

                Button(action: handleNext) {
                    Text("Continue")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isNextEnabled ? Color.blue : Color.gray)
                        .cornerRadius(12)
                }
                .disabled(!isNextEnabled)
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
            }
        }
    }

    private var stepTitle: String {
        switch step {
        case .enterOld:
            return "Enter Old Passcode"
        case .enterNew:
            return "Enter New Passcode"
        case .confirmNew:
            return "Confirm New Passcode"
        }
    }

    private var stepDescription: String {
        switch step {
        case .enterOld:
            return "Enter your current passcode"
        case .enterNew:
            return "Create a new passcode"
        case .confirmNew:
            return "Enter new passcode again"
        }
    }

    private var stepPlaceholder: String {
        switch step {
        case .enterOld:
            return "Old passcode"
        case .enterNew:
            return "New passcode"
        case .confirmNew:
            return "Confirm passcode"
        }
    }

    private var currentPasscodeBinding: Binding<String> {
        switch step {
        case .enterOld:
            return $oldPasscode
        case .enterNew:
            return $newPasscode
        case .confirmNew:
            return $confirmPasscode
        }
    }

    private var isNextEnabled: Bool {
        switch step {
        case .enterOld:
            return oldPasscode.count >= 4
        case .enterNew:
            return newPasscode.count >= 4
        case .confirmNew:
            return confirmPasscode.count >= 4
        }
    }

    private func handleNext() {
        switch step {
        case .enterOld:
            if passcodeManager.verifyPasscode(oldPasscode) {
                step = .enterNew
                showError = false
            } else {
                showError = true
                errorMessage = "Incorrect passcode"
                oldPasscode = ""
            }

        case .enterNew:
            step = .confirmNew
            showError = false

        case .confirmNew:
            if newPasscode == confirmPasscode {
                if passcodeManager.changePasscode(oldPasscode: oldPasscode, newPasscode: newPasscode) {
                    isPresented = false
                } else {
                    showError = true
                    errorMessage = "Failed to change passcode"
                }
            } else {
                showError = true
                errorMessage = "Passcodes don't match"
                confirmPasscode = ""
            }
        }
    }
}

struct RecoveryCodeView: View {
    @StateObject private var recoveryCodeManager = RecoveryCodeManager.shared
    @State private var recoveryCode: String = ""
    @State private var showCopiedAlert = false

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "key.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)
                .padding(.top, 40)

            Text("Recovery Code")
                .font(.title2)
                .bold()

            Text("Keep this code in a safe place. You'll need it if you forget your passcode.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            if !recoveryCode.isEmpty {
                VStack(spacing: 12) {
                    Text(recoveryCode)
                        .font(.system(.body, design: .monospaced))
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                        .textSelection(.enabled)

                    Button(action: copyRecoveryCode) {
                        Label("Copy Code", systemImage: "doc.on.doc")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(12)
                    }
                }
                .padding()
            } else {
                Text("No recovery code found")
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            recoveryCode = recoveryCodeManager.getRecoveryCode() ?? ""
        }
        .alert("Copied!", isPresented: $showCopiedAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Recovery code copied to clipboard")
        }
    }

    private func copyRecoveryCode() {
        UIPasteboard.general.string = recoveryCode
        showCopiedAlert = true
    }
}

#Preview {
    NavigationStack {
        PasscodeSettingsView()
            .environmentObject(AppState())
    }
}
