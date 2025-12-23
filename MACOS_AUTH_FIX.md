# macOS Firebase Auth Keychain Fix

## Problem
Firebase Auth on macOS has known issues with keychain access during development, causing errors like:
- `SecItemCopyMatching` errors
- `OSStatus error -25300`  
- Keychain access denied errors

## Solutions Implemented

### 1. **Platform-Aware Authentication Service**
- Created `PlatformAuthService` that detects macOS and handles auth differently
- Automatically disables Firebase Auth persistence on macOS
- Provides graceful error handling for keychain issues

### 2. **Session-Only Authentication**
- Firebase Auth persistence is set to `NONE` on macOS
- Users stay logged in during app session but won't persist between app restarts
- Eliminates keychain dependency entirely

### 3. **Enhanced Error Handling**
- Keychain errors are caught and handled gracefully
- User-friendly messages explain the session-only mode
- App continues to function despite keychain warnings

### 4. **Modified Entitlements**
- Simplified `DebugProfile.entitlements` and `Release.entitlements`
- Removed app sandbox requirement
- Only includes necessary network access permissions

## Files Modified

### Core Authentication
- `lib/services/platform_auth_service.dart` - New platform-aware auth wrapper
- `lib/services/firebase_auth_service.dart` - Enhanced macOS error handling
- `lib/main.dart` - Platform-specific Firebase initialization

### UI Updates  
- `lib/screens/login_screen.dart` - Uses platform auth service
- `lib/screens/register_screen.dart` - Uses platform auth service

### Configuration
- `macos/Runner/DebugProfile.entitlements` - Simplified permissions
- `macos/Runner/Release.entitlements` - Simplified permissions

## Usage

### Automatic Setup
Run the setup script:
```bash
./setup_macos_auth.sh
```

### Manual Testing
```bash
flutter clean
flutter pub get
flutter build macos
flutter run -d macos
```

## Expected Behavior

### ✅ What Works
- User registration and login
- Session persistence during app runtime
- All app functionality except keychain persistence
- Graceful error messages

### ⚠️ What to Expect
- Firebase Auth warnings in console (can be ignored)
- Users need to log in again after app restart
- Session-only authentication mode message

### ❌ What's Different from iOS/Android
- No persistent login between app sessions
- Keychain access is disabled
- Auth state doesn't survive app termination

## Alternative Approaches Considered

1. **Code Signing** - Requires Apple Developer account
2. **Keychain Entitlements** - Complex and often breaks in development
3. **Custom Keychain Access** - Overkill for development needs
4. **Session Auth** - ✅ Implemented - Simple and effective

## Production Considerations

For production macOS apps:
1. Implement proper code signing
2. Add appropriate keychain entitlements
3. Test with signed build
4. Consider alternative auth persistence strategies

## Troubleshooting

### Still seeing keychain errors?
1. Run `flutter clean`
2. Clear Xcode derived data: `rm -rf ~/Library/Developer/Xcode/DerivedData/*`
3. Rebuild: `flutter build macos --verbose`

### Authentication not working?
1. Check console for specific error messages
2. Verify Firebase project configuration
3. Ensure internet connectivity
4. Try the platform-specific auth methods

### Build failures?
1. Check disk space: `df -h`
2. Clear build cache: `flutter clean`
3. Update dependencies: `flutter pub upgrade`

## Status

- ✅ App builds successfully
- ✅ Authentication works in session mode
- ✅ Keychain issues bypassed
- ✅ User experience maintained
- ⚠️ Session-only auth (no persistence between restarts)
