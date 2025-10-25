//  PasscodeManager.swift
//  Telegnam

import Foundation
import Security

class PasscodeManager: ObservableObject {
    static let shared = PasscodeManager()

    @Published private(set) var isPasscodeSet: Bool = false
    @Published private(set) var isBiometricEnabled: Bool = false

    private let keychainService = "com.telegram.clone.passcode"
    private let passcodeKey = "user_passcode"
    private let biometricKey = "biometric_enabled"

    private init() {
        checkPasscodeStatus()
        loadBiometricSetting()
    }

    // MARK: - Public Methods

    func setPasscode(_ passcode: String) {
        saveToKeychain(passcode, forKey: passcodeKey)
        isPasscodeSet = true

        // Generate and save recovery code to Saved Messages
        let recoveryCode = RecoveryCodeManager.shared.generateRecoveryCode()
        RecoveryCodeManager.shared.saveRecoveryCode(recoveryCode)
    }

    func changePasscode(oldPasscode: String, newPasscode: String) -> Bool {
        guard verifyPasscode(oldPasscode) else {
            return false
        }
        setPasscode(newPasscode)
        return true
    }

    func verifyPasscode(_ passcode: String) -> Bool {
        guard let savedPasscode = loadFromKeychain(forKey: passcodeKey) else {
            return false
        }
        return passcode == savedPasscode
    }

    func removePasscode(withPasscode passcode: String) -> Bool {
        guard verifyPasscode(passcode) else {
            return false
        }
        deleteFromKeychain(forKey: passcodeKey)
        isPasscodeSet = false
        isBiometricEnabled = false
        UserDefaults.standard.removeObject(forKey: biometricKey)

        // Remove all hidden chats
        HiddenChatsManager.shared.clearAllHiddenChats()

        return true
    }

    func enableBiometric(_ enabled: Bool) {
        isBiometricEnabled = enabled
        UserDefaults.standard.set(enabled, forKey: biometricKey)
    }

    func recoverWithCode(_ recoveryCode: String) -> Bool {
        return RecoveryCodeManager.shared.verifyRecoveryCode(recoveryCode)
    }

    func resetPasscodeWithRecoveryCode(_ recoveryCode: String, newPasscode: String) -> Bool {
        guard recoverWithCode(recoveryCode) else {
            return false
        }
        setPasscode(newPasscode)
        return true
    }

    // MARK: - Private Methods

    private func checkPasscodeStatus() {
        isPasscodeSet = loadFromKeychain(forKey: passcodeKey) != nil
    }

    private func loadBiometricSetting() {
        isBiometricEnabled = UserDefaults.standard.bool(forKey: biometricKey)
    }

    // MARK: - Keychain Operations

    private func saveToKeychain(_ value: String, forKey key: String) {
        guard let data = value.data(using: .utf8) else { return }

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]

        // Delete existing item
        SecItemDelete(query as CFDictionary)

        // Add new item
        SecItemAdd(query as CFDictionary, nil)
    }

    private func loadFromKeychain(forKey key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess,
              let data = result as? Data,
              let value = String(data: data, encoding: .utf8) else {
            return nil
        }

        return value
    }

    private func deleteFromKeychain(forKey key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: key
        ]

        SecItemDelete(query as CFDictionary)
    }
}
