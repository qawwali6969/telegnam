# Telegnam - Telegram iOS Client

Full-featured Telegram iOS client built with SwiftUI and TDLib, featuring a unique **Hidden Chats** functionality for enhanced privacy.

## 📊 Project Statistics

- **43** Swift files
- **8,966** lines of code
- **Full feature set** implemented
- **SwiftUI + TDLib** architecture

## Features

### Core Messaging
- ✅ Real-time text messaging
- ✅ Photo & Video messages with preview
- ✅ Voice messages with waveform visualization
- ✅ Reply to messages (swipe gesture + haptic feedback)
- ✅ Forward messages to multiple chats
- ✅ Edit messages with "edited" label
- ✅ Delete messages
- ✅ Message reactions (70+ emoji)
- ✅ Link previews (title, description, image)
- ✅ Typing indicators with animation
- ✅ Read receipts
- ✅ Infinite scroll with pagination
- ✅ Optimistic UI updates

### Chat Management
- ✅ Private chats, groups, channels
- ✅ Archived chats with separate view
- ✅ Pinned chats
- ✅ Pin messages with banner
- ✅ Search chats and messages
- ✅ Saved Messages (personal cloud)
- ✅ Create new chats with contact selection
- ✅ Contact list with search
- ✅ Chat profiles with settings

### Media Support
- ✅ Fullscreen media viewer (images & videos)
- ✅ Pinch to zoom (1x-4x)
- ✅ Drag to pan
- ✅ Double-tap zoom
- ✅ Swipe down to dismiss
- ✅ Photo picker integration
- ✅ Video playback
- ✅ Voice recording with waveform

### User Features
- ✅ Detailed user profiles
- ✅ Online status indicators
- ✅ Last seen timestamps
- ✅ Verification badges
- ✅ Premium badges
- ✅ Phone numbers & usernames
- ✅ User bios

### Hidden Chats Feature (Unique)
- 🔒 **Complete Chat Hiding**: Hide any chat, group, channel, or bot completely from the app
- 👻 **Empty Chat Masking**: Hidden chats show as empty conversations (like you never talked)
- 🔐 **Passcode Protection**: Secure hidden chats with a passcode stored in iOS Keychain
- 👆 **Biometric Authentication**: Unlock with Face ID or Touch ID
- 🔑 **Recovery Code System**: Generate and store recovery codes in Saved Messages
- ⚡ **Auto-Hide**: Chats automatically hide when app goes to background
- 📱 **Stealth Mode**: No one knows hidden chats exist unless they have the passcode

## Architecture

### Project Structure
```
Telegnam/
├── Models/              # Data models
│   ├── AppState.swift
│   ├── User.swift
│   ├── Chat.swift
│   └── Message.swift
├── Views/               # SwiftUI views (12 files)
│   ├── ContentView.swift
│   ├── ChatListView.swift
│   ├── ChatView.swift
│   ├── ChatProfileView.swift
│   ├── MediaPickerView.swift      # NEW: Media selection
│   ├── SettingsView.swift
│   ├── PrivacySecurityView.swift
│   ├── SetupPasscodeView.swift
│   ├── PasscodeEntryView.swift
│   ├── PasscodeSettingsView.swift
│   ├── HiddenChatsOnboardingView.swift
│   ├── AuthenticationView.swift
│   └── ContactsView.swift
├── Managers/            # Business logic managers
│   ├── HiddenChatsManager.swift
│   ├── PasscodeManager.swift
│   ├── BiometricManager.swift
│   └── RecoveryCodeManager.swift
├── Services/            # API and data services
│   └── TDLibService.swift         # Updated: Full TDLib integration
├── TDLib/               # TDLib client wrapper
│   └── TDLibClient.swift          # NEW: TDLib client
├── Utilities/           # Helper utilities
│   └── TelegramConfig.swift       # NEW: API configuration
└── Resources/           # Assets and resources
```

### Key Components

#### HiddenChatsManager
Manages the hiding and revealing of chats:
- Stores hidden chat IDs locally
- Controls visibility state
- Notifies views when state changes

#### PasscodeManager
Handles passcode security:
- Stores passcode securely in iOS Keychain
- Verifies passcode on entry
- Manages biometric authentication settings

#### BiometricManager
Handles Face ID/Touch ID:
- Detects available biometric type
- Performs biometric authentication
- Provides fallback to passcode

#### RecoveryCodeManager
Manages recovery codes:
- Generates 12-word recovery phrases
- Stores codes securely in Keychain
- Sends recovery code to Saved Messages

## How Hidden Chats Work

### Hiding a Chat
1. Open any chat, group, or channel
2. Tap the info button (top right)
3. Scroll to "Privacy" section
4. Tap "Hide Chat"
5. If no passcode is set, you'll be prompted to create one
6. Confirm hiding the chat

### First Time Setup
1. Create a passcode (4+ digits)
2. Confirm passcode
3. Choose to enable Face ID/Touch ID (optional)
4. Recovery code is generated and sent to Saved Messages
5. Passcode is now active

### Revealing Hidden Chats
1. Go to Settings → Privacy and Security
2. Tap "Passcode Lock"
3. Enter your passcode (or use biometric)
4. Tap "Reveal Hidden Chats"
5. Hidden chats will appear in chat list

### Auto-Hide Behavior
- Chats automatically hide when app goes to background
- Chats remain hidden until passcode is entered
- No indication that chats are hidden

### Recovery Options
- **Biometric**: Use Face ID/Touch ID if enabled
- **Recovery Code**: Use the code from Saved Messages
- **Passcode**: Standard passcode entry

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+
- TDLib (Telegram Database Library) - Optional for development

## Quick Start

### Option 1: Development Mode (No Setup Required)

1. **Clone and Open:**
```bash
git clone <repository-url>
cd tele-gram
open Telegnam/Telegnam.xcodeproj
```

2. **Run:**
   - Press Cmd+R
   - Tap "Skip (Development)" on login screen
   - Start exploring with mock data!

### Option 2: Real Telegram API

For connecting to real Telegram:

1. **Get API Credentials:**
   - Go to [https://my.telegram.org](https://my.telegram.org)
   - Create an application
   - Get your API ID and API Hash
   - See [SETUP_GUIDE.md](SETUP_GUIDE.md) for detailed instructions

2. **Configure App:**
   - Open `Telegnam/Utilities/TelegramConfig.swift`
   - Add your API ID and API Hash:
   ```swift
   static let apiId: Int32 = YOUR_API_ID
   static let apiHash: String = "YOUR_API_HASH"
   ```

3. **Run:**
   - Press Cmd+R
   - Enter your phone number
   - Enter verification code
   - You're connected!

**📖 Full Setup Guide:** See [SETUP_GUIDE.md](SETUP_GUIDE.md) for complete instructions including TDLib integration.

## Usage Guide

### Setting Up Hidden Chats

#### First Time Setup
1. Open any chat you want to hide
2. Tap info button → "Hide Chat"
3. Follow the setup wizard:
   - Create a passcode
   - Enable Face ID/Touch ID (optional)
   - Save recovery code

#### Hiding More Chats
1. Open chat profile
2. Tap "Hide Chat"
3. Confirm hiding

### Managing Hidden Chats

#### View Hidden Chats Status
Settings → Privacy and Security → Passcode Lock
- See how many chats are hidden
- Reveal/hide all at once

#### Change Passcode
Settings → Privacy and Security → Passcode Lock → Change Passcode

#### View Recovery Code
Settings → Privacy and Security → Passcode Lock → View Recovery Code

#### Remove Passcode
Settings → Privacy and Security → Passcode Lock → Remove Passcode
⚠️ This will unhide all chats

### Security Best Practices

1. **Choose a Strong Passcode**: Use 6+ digits
2. **Save Recovery Code**: Store it securely (it's in Saved Messages)
3. **Enable Biometric**: For quick access
4. **Don't Share Passcode**: Keep it private
5. **Regular Backups**: Back up your recovery code

## Technical Details

### Data Storage
- **Passcode**: Stored in iOS Keychain (encrypted)
- **Recovery Code**: Stored in iOS Keychain + Saved Messages
- **Hidden Chat IDs**: Stored in UserDefaults (local)
- **Biometric Settings**: Stored in UserDefaults

### Security Features
- Keychain storage with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`
- No server-side storage of hidden chats list
- Passcode verification before any sensitive operations
- Biometric authentication with LAContext
- Auto-hide on app background

### Privacy
- Hidden chats are stored locally only
- No telemetry or analytics on hidden chats
- Recovery code stored only on device and Saved Messages
- No third-party access

## Development

### Building from Source
```bash
# Clone repository
git clone <repository-url>
cd tele-gram/Telegnam

# Open in Xcode
open Telegnam.xcodeproj

# Build
xcodebuild -scheme Telegnam -configuration Debug
```

### Testing
- Unit tests: `Cmd+U`
- UI tests: Coming soon
- Manual testing: Use development mode

### Contributing
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## Implemented Features ✅

All core Telegram features are fully implemented:
- ✅ Complete messaging system
- ✅ Media support (photos, videos, voice)
- ✅ Chat management and organization
- ✅ User profiles and contacts
- ✅ Privacy features (Hidden Chats)
- ✅ Exact Telegram design system
- ✅ Smooth animations and haptics

## Future Enhancements

Potential additions:
- [ ] Stickers and animated emoji
- [ ] Video/voice calls
- [ ] Stories
- [ ] Telegram Premium features
- [ ] Multiple languages
- [ ] iPad optimization

## License

This is a demonstration project for educational purposes.
Telegram® is a trademark of Telegram FZ-LLC.

## Support

For issues and questions:
- Create an issue on GitHub
- Check existing issues for solutions

## Credits

Built with:
- SwiftUI
- TDLib (Telegram Database Library)
- LocalAuthentication (Face ID/Touch ID)
- Security framework (Keychain)

---

**Note**: This is a clone/demonstration project. For the official Telegram app, visit https://telegram.org
