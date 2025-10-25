//  AuthenticationView.swift
//  Telegnam

import SwiftUI

struct AuthenticationView: View {
    @StateObject private var tdLibService = TDLibService.shared
    @State private var phoneNumber: String = ""
    @State private var verificationCode: String = ""
    @State private var authStep: AuthStep = .phoneNumber

    enum AuthStep {
        case phoneNumber
        case verificationCode
        case password
    }

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // Logo
            Image(systemName: "paperplane.fill")
                .font(.system(size: 80))
                .foregroundColor(.blue)

            Text("Telegram")
                .font(.largeTitle)
                .bold()

            Spacer()

            // Authentication form
            VStack(spacing: 20) {
                switch authStep {
                case .phoneNumber:
                    PhoneNumberInput(phoneNumber: $phoneNumber, onSubmit: submitPhoneNumber)

                case .verificationCode:
                    VerificationCodeInput(code: $verificationCode, onSubmit: submitCode)

                case .password:
                    PasswordInput(onSubmit: { _ in })
                }
            }
            .padding(.horizontal, 32)

            Spacer()

            // Skip auth for development
            Button("Skip (Development)") {
                tdLibService.isAuthenticated = true
            }
            .font(.caption)
            .foregroundColor(.secondary)
            .padding(.bottom)
        }
    }

    private func submitPhoneNumber() {
        tdLibService.setAuthenticationPhoneNumber(phoneNumber)
        authStep = .verificationCode
    }

    private func submitCode() {
        tdLibService.setAuthenticationCode(verificationCode)
        // In real implementation, would check if 2FA is enabled
    }
}

struct PhoneNumberInput: View {
    @Binding var phoneNumber: String
    let onSubmit: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("Enter your phone number")
                .font(.title3)
                .bold()

            Text("Please confirm your country code and enter your phone number")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            TextField("Phone number", text: $phoneNumber)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.phonePad)
                .font(.title3)
                .padding(.top)

            Button(action: onSubmit) {
                Text("Next")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(phoneNumber.isEmpty ? Color.gray : Color.blue)
                    .cornerRadius(12)
            }
            .disabled(phoneNumber.isEmpty)
        }
    }
}

struct VerificationCodeInput: View {
    @Binding var code: String
    let onSubmit: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("Enter verification code")
                .font(.title3)
                .bold()

            Text("We've sent you a code via SMS")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            TextField("Code", text: $code)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.numberPad)
                .font(.title3)
                .multilineTextAlignment(.center)
                .padding(.top)

            Button(action: onSubmit) {
                Text("Next")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(code.isEmpty ? Color.gray : Color.blue)
                    .cornerRadius(12)
            }
            .disabled(code.isEmpty)
        }
    }
}

struct PasswordInput: View {
    let onSubmit: (String) -> Void
    @State private var password: String = ""

    var body: some View {
        VStack(spacing: 16) {
            Text("Enter your password")
                .font(.title3)
                .bold()

            Text("Your account is protected with Two-Step Verification")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            SecureField("Password", text: $password)
                .textFieldStyle(.roundedBorder)
                .font(.title3)
                .padding(.top)

            Button(action: { onSubmit(password) }) {
                Text("Next")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(password.isEmpty ? Color.gray : Color.blue)
                    .cornerRadius(12)
            }
            .disabled(password.isEmpty)
        }
    }
}

#Preview {
    AuthenticationView()
}
