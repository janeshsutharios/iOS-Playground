# Quick Start Guide

## 🚀 Get Started in 3 Steps

### Step 1: Configure App Groups (Required)
1. Open project in Xcode
2. Select **AppWithExtension** target → **Signing & Capabilities** → **+ Capability** → **App Groups**
3. Add: `group.com.app.AppWithExtension`
4. Select **ExtensionAction** target → Repeat step 2-3 with same group ID

### Step 2: Build & Run
- Select iPhone Simulator
- Press Cmd+R to build and run

### Step 3: Test
- **In App**: Test network requests and send messages
- **In Extension**: Open Safari → Share → ExtensionAction → Test network

## 📊 Features

| Feature | Status | Description |
|---------|--------|-------------|
| Simulator Testing | ✅ | Works on iOS Simulator |
| Data Sharing | ✅ | App Groups for seamless transfer |
| Debugging | ✅ | Comprehensive logging with emojis |
| Network Service | ✅ | Works with httpbin.org for testing |

## 🔍 Debugging Tips

- **Xcode Console**: See all logs with emoji prefixes
- **Console.app**: Filter by "NetworkExtension" for system logs
- **Log Prefixes**: 
  - `📱 App:` = Main app logs
  - `🔌 Extension:` = Extension logs

## 📝 Key Files

- `Shared/AppGroupManager.swift` - Data sharing
- `Shared/Logger.swift` - Debugging utility
- `Shared/NetworkService.swift` - Network requests
- `SETUP_INSTRUCTIONS.md` - Detailed setup guide

---

**Need help?** Check `SETUP_INSTRUCTIONS.md` for detailed steps.
