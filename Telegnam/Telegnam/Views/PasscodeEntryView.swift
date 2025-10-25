//  PasscodeEntryView.swift
//  Telegnam

import SwiftUI

struct PasscodeEntryView: View {
    @Binding var isPresented: Bool
    let onSuccess: () -> Void

    @StateObject private var passcodeManager = PasscodeManager.shared
    @StateObject private var biometricManager = BiometricManager.shared

    @State private var passcode: String = ""
    @State private var showError: Bool = false
    @State private var showRecoveryCodeEntry: Bool = false
    @State private var attemptCount: Int = 0

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // Icon
            Image(systemName: "lock.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)

            // Title
            Text("Enter Passcode")
                .font(.title2)
                .bold()

            // Passcode input
            VStack(spacing: 16) {
                SecureField("Passcode", text: $passcode)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.numberPad)
                    .font(.title3)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .onChange(of: passcode) { oldValue, newValue in
                        if newValue.count >= 4 {
                            verifyPasscode()
                        }
                    }

                // Passcode dots
                HStack(spacing: 12) {
                    ForEach(0..<6, id: \.self) { index in
                        Circle()
                            .fill(index < passcode.count ? Color.blue : Color.gray.opacity(0.3))
                            .frame(width: 12, height: 12)
                    }
                }

                if showError {
                    Text("Incorrect passcode. Try again.")
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }

            Spacer()

            // Recovery options
            VStack(spacing: 12) {
                if passcodeManager.isBiometricEnabled && biometricManager.isBiometricAvailable() {
                    Button(action: authenticateWithBiometric) {
                        HStack {
                            Image(systemName: biometricManager.availableBiometricType() == .faceID ? "faceid" : "touchid")
                            Text("Use \(biometricManager.getBiometricTypeString())")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                    }
                }

                Button(action: { showRecoveryCodeEntry = true }) {
                    Text("Forgot Passcode?")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }

                Button("Cancel") {
                    isPresented = false
                }
                .foregroundColor(.red)
            }
            .padding()
        }
        .sheet(isPresented: $showRecoveryCodeEntry) {
            RecoveryCodeEntryView(isPresented: $showRecoveryCodeEntry, onSuccess: {
                onSuccess()
                isPresented = false
            })
        }
        .onAppear {
            // Auto-trigger biometric if enabled
            if passcodeManager.isBiometricEnabled && biometricManager.isBiometricAvailable() {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    authenticateWithBiometric()
                }
            }
        }
    }

    private func verifyPasscode() {
        if passcodeManager.verifyPasscode(passcode) {
            onSuccess()
            isPresented = false
        } else {
            showError = true
            attemptCount += 1
            passcode = ""

            // Reset error after delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                showError = false
            }
        }
    }

    private func authenticateWithBiometric() {
        biometricManager.authenticateWithBiometric(reason: "Unlock hidden chats") { success, error in
            if success {
                onSuccess()
                isPresented = false
            }
        }
    }
}

struct RecoveryCodeEntryView: View {
    @Binding var isPresented: Bool
    let onSuccess: () -> Void

    @State private var recoveryCode: String = ""
    @State private var showError: Bool = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "key.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                    .padding(.top, 40)

                Text("Enter Recovery Code")
                    .font(.title2)
                    .bold()

                Text("Enter the recovery code that was sent to your Saved Messages")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                TextField("Recovery code", text: $recoveryCode, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(.body, design: .monospaced))
                    .autocapitalization(.none)
                    .padding()

                if showError {
                    Text("Invalid recovery code")
                        .font(.caption)
                        .foregroundColor(.red)
                }

                Button(action: verifyRecoveryCode) {
                    Text("Recover Access")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(recoveryCode.isEmpty ? Color.gray : Color.blue)
                        .cornerRadius(12)
                }
                .disabled(recoveryCode.isEmpty)
                .padding()

                Spacer()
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

    private func verifyRecoveryCode() {
        if RecoveryCodeManager.shared.verifyRecoveryCode(recoveryCode) {
            onSuccess()
            isPresented = false
        } else {
            showError = true
        }
    }
}

#Preview {
    PasscodeEntryView(isPresented: .constant(true), onSuccess: {})
}
