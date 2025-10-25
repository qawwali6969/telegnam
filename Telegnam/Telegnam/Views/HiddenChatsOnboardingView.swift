//  HiddenChatsOnboardingView.swift
//  Telegnam

import SwiftUI

struct HiddenChatsOnboardingView: View {
    @Binding var isPresented: Bool
    @State private var currentPage = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "eye.slash.fill",
            title: "Hide Chats Completely",
            description: "Hide any chat, group, or channel. They will disappear from everywhere - not in archive, nowhere to be found.",
            color: .blue
        ),
        OnboardingPage(
            icon: "message",
            title: "Empty Chat Masking",
            description: "When a chat is hidden, an empty conversation appears instead. It looks like you just haven't talked yet.",
            color: .green
        ),
        OnboardingPage(
            icon: "lock.shield.fill",
            title: "Secure with Passcode",
            description: "Set a passcode to protect your hidden chats. Use Face ID or Touch ID for quick access.",
            color: .orange
        ),
        OnboardingPage(
            icon: "key.fill",
            title: "Recovery Code",
            description: "Get a recovery code saved to your Saved Messages. Use it if you forget your passcode.",
            color: .purple
        ),
        OnboardingPage(
            icon: "sparkles",
            title: "Auto-Hide Feature",
            description: "Hidden chats automatically hide when you close the app. No one will know they exist.",
            color: .pink
        )
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Page indicator
            HStack(spacing: 8) {
                ForEach(0..<pages.count, id: \.self) { index in
                    Capsule()
                        .fill(index == currentPage ? Color.blue : Color.gray.opacity(0.3))
                        .frame(width: index == currentPage ? 24 : 8, height: 8)
                        .animation(.spring(), value: currentPage)
                }
            }
            .padding(.top, 20)
            .padding(.bottom, 40)

            // Content
            TabView(selection: $currentPage) {
                ForEach(0..<pages.count, id: \.self) { index in
                    OnboardingPageView(page: pages[index])
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            // Buttons
            VStack(spacing: 12) {
                if currentPage == pages.count - 1 {
                    Button(action: { isPresented = false }) {
                        Text("Get Started")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(12)
                    }
                } else {
                    Button(action: { withAnimation { currentPage += 1 } }) {
                        Text("Next")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(12)
                    }
                }

                Button(action: { isPresented = false }) {
                    Text("Skip")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
        }
    }
}

struct OnboardingPage {
    let icon: String
    let title: String
    let description: String
    let color: Color
}

struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            // Icon
            ZStack {
                Circle()
                    .fill(page.color.opacity(0.2))
                    .frame(width: 120, height: 120)

                Image(systemName: page.icon)
                    .font(.system(size: 50))
                    .foregroundColor(page.color)
            }

            // Title
            Text(page.title)
                .font(.title)
                .bold()
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            // Description
            Text(page.description)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Spacer()
        }
    }
}

#Preview {
    HiddenChatsOnboardingView(isPresented: .constant(true))
}
