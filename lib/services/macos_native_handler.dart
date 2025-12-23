import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Method channel to handle macOS specific operations
class MacOSNativeHandler {
  static const MethodChannel _channel = MethodChannel('smartfruit/macos_handler');
  
  /// Initialize native macOS error handling
  static Future<void> initializeNativeHandler() async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS) {
      try {
        await _channel.invokeMethod('initializeErrorHandling');
        print('Native macOS error handling initialized');
      } catch (e) {
        print('Could not initialize native macOS handler: $e');
        // Continue without native handler
      }
    }
  }
  
  /// Check if Firebase is ready on macOS
  static Future<bool> isFirebaseReady() async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS) {
      try {
        final result = await _channel.invokeMethod('isFirebaseReady');
        return result ?? false;
      } catch (e) {
        print('Could not check Firebase readiness: $e');
        return true; // Assume ready if we can't check
      }
    }
    return true;
  }
  
  /// Handle NSError specifically
  static Future<String?> handleNSError(String errorDescription) async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS) {
      try {
        final result = await _channel.invokeMethod('handleNSError', {
          'errorDescription': errorDescription,
        });
        return result;
      } catch (e) {
        print('Could not handle NSError natively: $e');
        return null;
      }
    }
    return null;
  }
}
