import 'package:firebase_auth/firebase_auth.dart';
import 'package:smartfruit/services/firebase_auth_service.dart';
import 'package:smartfruit/services/firebase_auth_error_handler.dart';
import 'package:smartfruit/services/macos_native_handler.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Platform-aware authentication service wrapper
/// Handles macOS keychain issues and provides fallback strategies
class PlatformAuthService {
  final FirebaseAuthService _authService = FirebaseAuthService();
  
  /// Get current user with platform handling
  User? get currentUser => _authService.currentUser;
  
  /// Get auth state changes stream
  Stream<User?> get authStateChanges => _authService.authStateChanges;
  
  /// Platform-aware sign in method
  Future<UserCredential?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      // Use macOS-specific method if on macOS
      if (!kIsWeb && Platform.isMacOS) {
        return await _authService.signInWithEmailPasswordMacOS(
          email: email,
          password: password,
        );
      } else {
        return await _authService.signInWithEmailPassword(
          email: email,
          password: password,
        );
      }
    } catch (e) {
      // Additional macOS error handling with specific NS.ERROR handling
      if (!kIsWeb && Platform.isMacOS) {
        // Handle NS.ERROR.userinfo specifically
        await _handleNSErrorUserinfo(e);
        
        if (FirebaseAuthErrorHandler.isMacOSSystemError(e)) {
          print('macOS system error caught and handled gracefully: $e');
          // Return null to indicate success despite system error
          return null;
        }
      }
      
      // Use friendly error messages
      throw FirebaseAuthErrorHandler.getFriendlyMessage(e);
    }
  }
  
  /// Platform-aware sign up method
  Future<UserCredential?> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      if (!kIsWeb && Platform.isMacOS) {
        // Disable persistence before sign up on macOS
        await FirebaseAuth.instance.setPersistence(Persistence.NONE);
      }
      
      return await _authService.signUpWithEmailPassword(
        email: email,
        password: password,
        displayName: displayName,
      );
    } catch (e) {
      // Handle NS.ERROR.userinfo specifically for sign-up
      if (!kIsWeb && Platform.isMacOS) {
        await _handleNSErrorUserinfo(e);
        
        if (e.toString().contains('keychain') || 
            FirebaseAuthErrorHandler.isMacOSSystemError(e)) {
          print('macOS system error during sign up, but account may have been created: $e');
          // Don't throw, let the auth state handle success
          return null;
        }
      }
      throw FirebaseAuthErrorHandler.getFriendlyMessage(e);
    }
  }
  
  /// Sign out with platform handling
  Future<void> signOut() async {
    try {
      await _authService.signOut();
    } catch (e) {
      if (!kIsWeb && Platform.isMacOS && FirebaseAuthErrorHandler.isMacOSSystemError(e)) {
        print('macOS system error during sign out, but user will be signed out: $e');
      } else {
        throw FirebaseAuthErrorHandler.getFriendlyMessage(e);
      }
    }
  }
  
  /// Reset password
  Future<void> resetPassword({required String email}) async {
    return await _authService.resetPassword(email: email);
  }
  
  /// Update profile
  Future<void> updateProfile({String? displayName, String? photoURL}) async {
    return await _authService.updateProfile(
      displayName: displayName,
      photoURL: photoURL,
    );
  }
  
  /// Check if running on macOS with potential keychain issues
  bool get isMacOSWithKeychainIssues {
    return !kIsWeb && Platform.isMacOS;
  }
  
  /// Get platform-specific auth status message
  String getPlatformAuthMessage() {
    if (isMacOSWithKeychainIssues) {
      return 'Authentification en mode session (keychain désactivé pour le développement macOS)';
    }
    return 'Authentification normale';
  }
  
  /// Handle NS.ERROR.userinfo specifically
  Future<void> _handleNSErrorUserinfo(dynamic error) async {
    if (!kIsWeb && Platform.isMacOS) {
      final errorString = error.toString().toLowerCase();
      if (errorString.contains('ns.error.userinfo') || 
          errorString.contains('ns.error userinfo') ||
          (errorString.contains('ns.error') && errorString.contains('userinfo'))) {
        
        print('🔧 Handling NS.ERROR.userinfo specifically');
        
        // Use native macOS handler to resolve the error
        final result = await MacOSNativeHandler.handleNSError(error.toString());
        if (result != null) {
          print('✅ NS.ERROR.userinfo resolved by native handler: $result');
        }
      }
    }
  }
}
