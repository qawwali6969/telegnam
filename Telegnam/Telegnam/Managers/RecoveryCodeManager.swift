//  RecoveryCodeManager.swift
//  Telegnam

import Foundation
import Security

class RecoveryCodeManager {
    static let shared = RecoveryCodeManager()

    private let keychainService = "com.telegram.clone.recovery"
    private let recoveryCodeKey = "recovery_code"

    private init() {}

    // MARK: - Public Methods

    func generateRecoveryCode() -> String {
        // Generate a 12-word recovery phrase (similar to crypto wallets)
        let words = Self.wordList.shuffled().prefix(12)
        return words.joined(separator: " ")
    }

    func saveRecoveryCode(_ code: String) {
        saveToKeychain(code, forKey: recoveryCodeKey)

        // Also send to Saved Messages in Telegram
        sendRecoveryCodeToSavedMessages(code)
    }

    func verifyRecoveryCode(_ code: String) -> Bool {
        guard let savedCode = loadFromKeychain(forKey: recoveryCodeKey) else {
            return false
        }
        return code.lowercased().trimmingCharacters(in: .whitespacesAndNewlines) ==
               savedCode.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func getRecoveryCode() -> String? {
        return loadFromKeychain(forKey: recoveryCodeKey)
    }

    private func sendRecoveryCodeToSavedMessages(_ code: String) {
        // This will be implemented to send message to Saved Messages via TDLib
        let message = """
        🔐 Hidden Chats Recovery Code

        Save this recovery code in a safe place. You'll need it if you forget your passcode.

        Recovery Code:
        \(code)

        ⚠️ Keep this code secret! Anyone with this code can access your hidden chats.
        """

        TDLibService.shared.sendMessageToSavedMessages(message)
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

        SecItemDelete(query as CFDictionary)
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

    // MARK: - Word List for Recovery Phrases

    private static let wordList = [
        "abandon", "ability", "able", "about", "above", "absent", "absorb", "abstract",
        "absurd", "abuse", "access", "accident", "account", "accuse", "achieve", "acid",
        "acoustic", "acquire", "across", "act", "action", "actor", "actress", "actual",
        "adapt", "add", "addict", "address", "adjust", "admit", "adult", "advance",
        "advice", "aerobic", "affair", "afford", "afraid", "again", "age", "agent",
        "agree", "ahead", "aim", "air", "airport", "aisle", "alarm", "album",
        "alcohol", "alert", "alien", "all", "alley", "allow", "almost", "alone",
        "alpha", "already", "also", "alter", "always", "amateur", "amazing", "among",
        "amount", "amused", "analyst", "anchor", "ancient", "anger", "angle", "angry",
        "animal", "ankle", "announce", "annual", "another", "answer", "antenna", "antique",
        "anxiety", "any", "apart", "apology", "appear", "apple", "approve", "april",
        "arch", "arctic", "area", "arena", "argue", "arm", "armed", "armor",
        "army", "around", "arrange", "arrest", "arrive", "arrow", "art", "artefact",
        "artist", "artwork", "ask", "aspect", "assault", "asset", "assist", "assume",
        "asthma", "athlete", "atom", "attack", "attend", "attitude", "attract", "auction",
        "audit", "august", "aunt", "author", "auto", "autumn", "average", "avocado",
        "avoid", "awake", "aware", "away", "awesome", "awful", "awkward", "axis"
    ]
}
