# Network Extension Setup Instructions

This project includes a network extension with seamless data transfer between the app and extension, easy debugging, and simulator support.

## Features

✅ **Simulator Testing**: Works perfectly on iOS Simulator  
✅ **Data Sharing**: Seamless data transfer between App & Extension using App Groups  
✅ **Easy Debugging**: Comprehensive logging visible in Xcode console and Console.app  

## Setup Steps

### 1. Configure App Groups

To enable data sharing between the app and extension, you need to set up App Groups:

1. **Open Xcode Project Settings**
   - Select the **AppWithExtension** project in the navigator
   - Select the **AppWithExtension** target
   - Go to **Signing & Capabilities** tab

2. **Add App Group to Main App**
   - Click **+ Capability**
   - Add **App Groups**
   - Click **+** to add a new group
   - Enter: `group.com.app.AppWithExtension`
   - Make sure it's checked/enabled

3. **Add App Group to Extension**
   - Select the **ExtensionAction** target
   - Go to **Signing & Capabilities** tab
   - Click **+ Capability**
   - Add **App Groups**
   - Click **+** to add the same group
   - Enter: `group.com.app.AppWithExtension`
   - Make sure it's checked/enabled

### 2. Build and Run

1. Select a simulator (iPhone 15 Pro recommended)
2. Build and run the main app target
3. The extension will be automatically embedded

### 3. Testing the Extension

#### In the Main App:
- Enter a URL and tap "Test" to make a network request
- Enter a message and tap "Send to Extension" to share data
- View request history and messages from extension

#### To Test the Extension:
1. Open Safari (or any app that supports Action Extensions)
2. Share a URL or image
3. Select **ExtensionAction** from the share sheet
4. In the extension:
   - Tap "Test Network Request" to test network functionality
   - Tap "Send Message to App" to send data back to the app
   - View responses in the text view

### 4. Debugging

#### Console Logs
All logs are printed to the Xcode console with emojis for easy identification:
- 🔍 DEBUG - Debug information
- ℹ️ INFO - General information
- ⚠️ WARNING - Warnings
- ❌ ERROR - Errors
- ✅ SUCCESS - Successful operations
- 🌐 Network requests/responses
- 🔄 Data transfers between app and extension

#### System Logs
Logs are also written to the system log (visible in Console.app):
- Open **Console.app** on your Mac
- Filter by "NetworkExtension" or "com.app.AppWithExtension"
- View detailed logs from both app and extension

#### Log Prefixes
- `📱 App:` - Logs from the main app
- `🔌 Extension:` - Logs from the extension

### 5. Data Sharing Architecture

The app uses **App Groups** for data sharing:

- **Shared Container**: `group.com.app.AppWithExtension`
- **Storage Methods**:
  - JSON files for complex data (messages, request history)
  - UserDefaults for simple key-value pairs
  - NotificationCenter for real-time updates

### 6. Network Testing

The network service uses `httpbin.org` for testing, which works great on simulator:
- `https://httpbin.org/get` - Test GET requests
- `https://httpbin.org/post` - Test POST requests

You can also test with any public API endpoint.

## Troubleshooting

### App Group Not Working
- Ensure both targets have the same App Group identifier
- Check that App Groups capability is enabled for both targets
- Verify the identifier matches: `group.com.app.AppWithExtension`

### Extension Not Appearing
- Make sure the extension target is embedded in the main app
- Clean build folder (Cmd+Shift+K) and rebuild
- Check that the extension's Info.plist is properly configured

### Network Requests Failing
- Check internet connection
- Verify the URL is valid
- Check Xcode console for detailed error messages

### Data Not Syncing
- Check App Groups are configured correctly
- Verify both app and extension are using the same group identifier
- Check console logs for data transfer messages

## Project Structure

```
AppWithExtension/
├── AppWithExtension/
│   ├── AppWithExtensionApp.swift    # App entry point
│   ├── ContentView.swift            # Main UI
│   └── NetworkViewModel.swift       # App view model
├── ExtensionAction/
│   ├── ActionViewController.swift   # Extension UI
│   └── ExtensionViewModel.swift     # Extension view model
└── Shared/
    ├── AppGroupManager.swift        # Data sharing manager
    ├── Logger.swift                 # Logging utility
    ├── NetworkService.swift         # Network service
    └── SharedDataModels.swift       # Shared data models
```

## Next Steps

1. Configure App Groups (see step 1 above)
2. Build and run on simulator
3. Test network requests in the app
4. Test the extension from Safari
5. Monitor logs in Xcode console

Enjoy testing your network extension! 🚀


1. AppGroupManager.swift — Added Darwin notification support
Added import Darwin for cross-process notifications
Updated notifyDataChanged() to post both local and Darwin notifications
Added startObservingDarwinNotifications() to listen for cross-process updates
Added stopObservingDarwinNotifications() for cleanup
Stored observers to prevent deallocation

2. NetworkViewModel.swift — Enhanced real-time updates
Added import UIKit for app lifecycle notifications
Updated startListeningForUpdates() with:
Local NotificationCenter (same process)
Darwin notifications (cross-process from extension)
App foreground notification (fallback)
Lightweight polling every 3 seconds when app is active (simulator fallback)
Added timer management with proper cleanup in deinit

How It Works Now
Darwin notifications: cross-process communication between extension and app
Local notifications: same-process communication
App lifecycle: checks for updates when app enters foreground
Polling fallback: every 3 seconds when app is active (helps on simulators)


Testing
Run the app on simulator or device
Send a message from the extension
The app should update in real time (within 3 seconds max)
Check Xcode console for logs showing which method triggered the update
The "Messages from Extension:" section should now update in real time without needing pull-to-refresh.
