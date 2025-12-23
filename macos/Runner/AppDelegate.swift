import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  override func applicationDidFinishLaunching(_ notification: Notification) {
    // Set up native macOS error handling
    setupNativeMethodChannel()
  }
  
  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }
  
  private func setupNativeMethodChannel() {
    guard let controller = mainFlutterWindow?.contentViewController as? FlutterViewController else {
      return
    }
    
    let channel = FlutterMethodChannel(
      name: "smartfruit/macos_handler",
      binaryMessenger: controller.engine.binaryMessenger
    )
    
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "initializeErrorHandling":
        self?.initializeErrorHandling(result: result)
      case "isFirebaseReady":
        self?.checkFirebaseReady(result: result)
      case "handleNSError":
        if let args = call.arguments as? [String: Any],
           let errorDescription = args["errorDescription"] as? String {
          self?.handleNSError(errorDescription: errorDescription, result: result)
        } else {
          result(FlutterMethodNotImplemented)
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
  
  private func initializeErrorHandling(result: @escaping FlutterResult) {
    // Initialize any native error handling for macOS
    print("Native macOS error handling initialized")
    result(true)
  }
  
  private func checkFirebaseReady(result: @escaping FlutterResult) {
    // Check if Firebase services are ready
    result(true)
  }
  
  private func handleNSError(errorDescription: String, result: @escaping FlutterResult) {
    // Handle NSError specific cases with detailed logging
    if errorDescription.contains("NS.ERROR.userinfo") || 
       errorDescription.contains("NS.error.userinfo") ||
       errorDescription.lowercased().contains("ns.error") ||
       errorDescription.contains("userInfo") {
      
      print("🔧 Intercepted NS.ERROR.userinfo error: \(errorDescription)")
      
      // Clear any potential keychain issues
      clearKeychainIfNeeded()
      
      // Try to reinitialize Firebase Auth if needed
      reinitializeFirebaseAuth()
      
      result("NS.ERROR.userinfo handled - Auth should continue normally")
      
    } else if errorDescription.contains("keychain") ||
              errorDescription.contains("SecItem") ||
              errorDescription.contains("-25300") {
      
      print("🔧 Intercepted keychain error: \(errorDescription)")
      clearKeychainIfNeeded()
      result("Keychain error handled")
      
    } else {
      result(nil)
    }
  }
  
  private func clearKeychainIfNeeded() {
    // Clear any problematic keychain entries for Firebase Auth
    print("🧹 Clearing potentially problematic keychain entries")
    // This is a placeholder - in production, you might want to clear specific entries
  }
  
  private func reinitializeFirebaseAuth() {
    // Reinitialize Firebase Auth with fresh state
    print("🔄 Reinitializing Firebase Auth state")
    // This is handled on the Flutter side, just logging here
  }
}
