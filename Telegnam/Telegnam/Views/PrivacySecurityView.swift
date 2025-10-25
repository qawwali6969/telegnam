//  PrivacySecurityView.swift
//  Telegnam

import SwiftUI

struct PrivacySecurityView: View {
    @StateObject private var passcodeManager = PasscodeManager.shared
    @StateObject private var hiddenChatsManager = HiddenChatsManager.shared
    @State private var showPasscodeSetup = false
    @State private var showPasscodeEntry = false
    @State private var showOnboarding = false
    @EnvironmentObject var appState: AppState

    var body: some View {
        List {
            // Privacy section
            Section {
                NavigationLink(destination: Text("Blocked Users")) {
                    Label("Blocked Users", systemImage: "hand.raised")
                }

                NavigationLink(destination: Text("Phone Number")) {
                    Label("Phone Number", systemImage: "phone")
                }

                NavigationLink(destination: Text("Last Seen")) {
                    Label("Last Seen & Online", systemImage: "eye")
                }

                NavigationLink(destination: Text("Profile Photo")) {
                    Label("Profile Photo", systemImage: "photo")
                }
            } header: {
                Text("Privacy")
            }

            // Security section - Passcode
            Section {
                if passcodeManager.isPasscodeSet {
                    // Passcode is set
                    Button(action: { showPasscodeEntry = true }) {
                        HStack {
                            Label("Passcode Lock", systemImage: "lock.fill")
                                .foregroundColor(.primary)

                            Spacer()

                            Text("On")
                                .foregroundColor(.secondary)

                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }

                    // Hidden chats indicator
                    if !hiddenChatsManager.getAllHiddenChatIds().isEmpty {
                        Button(action: revealHiddenChats) {
                            HStack {
                                Label("Hidden Chats", systemImage: appState.hiddenChatsRevealed ? "eye" : "eye.slash")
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
                    }
                } else {
                    // Passcode not set
                    Button(action: { showPasscodeSetup = true }) {
                        HStack {
                            Label("Passcode Lock", systemImage: "lock")
                                .foregroundColor(.primary)

                            Spacer()

                            Text("Off")
                                .foregroundColor(.secondary)

                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            } header: {
                Text("Security")
            } footer: {
                if !passcodeManager.isPasscodeSet {
                    Button(action: { showOnboarding = true }) {
                        Text("Learn about Hidden Chats feature")
                            .font(.footnote)
                    }
                }
            }

            // Other security settings
            Section {
                NavigationLink(destination: Text("Two-Step Verification")) {
                    Label("Two-Step Verification", systemImage: "checkmark.shield")
                }

                NavigationLink(destination: Text("Active Sessions")) {
                    Label("Active Sessions", systemImage: "rectangle.stack")
                }
            }
        }
        .navigationTitle("Privacy and Security")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPasscodeSetup) {
            NavigationStack {
                SetupPasscodeView(isPresented: $showPasscodeSetup)
            }
        }
        .sheet(isPresented: $showPasscodeEntry) {
            NavigationStack {
                PasscodeSettingsView()
            }
        }
        .sheet(isPresented: $showOnboarding) {
            HiddenChatsOnboardingView(isPresented: $showOnboarding)
        }
    }

    private func revealHiddenChats() {
        if appState.hiddenChatsRevealed {
            // Hide chats again
            appState.hideChatsAutomatically()
        } else {
            // Show passcode entry
            showPasscodeEntry = true
        }
    }
}

#Preview {
    NavigationStack {
        PrivacySecurityView()
            .environmentObject(AppState())
    }
}
