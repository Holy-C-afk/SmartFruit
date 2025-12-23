import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smartfruit/services/platform_auth_service.dart';
import 'package:smartfruit/services/firebase_auth_error_handler.dart';
import 'package:smartfruit/services/macos_native_handler.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Enhanced auth wrapper that handles macOS-specific errors gracefully
class EnhancedAuthWrapper extends StatefulWidget {
  final Widget child;
  final Widget fallback;
  
  const EnhancedAuthWrapper({
    super.key,
    required this.child,
    required this.fallback,
  });

  @override
  State<EnhancedAuthWrapper> createState() => _EnhancedAuthWrapperState();
}

class _EnhancedAuthWrapperState extends State<EnhancedAuthWrapper> {
  final PlatformAuthService _authService = PlatformAuthService();
  bool _hasError = false;
  String? _errorMessage;
  
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges,
      builder: (context, snapshot) {
        // Handle errors
        if (snapshot.hasError) {
          _handleAuthError(snapshot.error);
        }
        
        // Show loading with platform-specific message
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingScreen();
        }
        
        // Handle authentication state
        if (snapshot.hasData && !_hasError) {
          return widget.child;
        }
        
        return widget.fallback;
      },
    );
  }
  
  Widget _buildLoadingScreen() {
    String message = 'Chargement...';
    
    if (!kIsWeb && Platform.isMacOS) {
      message = 'Initialisation de l\'authentification macOS...';
    }
    
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              message,
              style: const TextStyle(fontSize: 16),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.orange.shade700,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  void _handleAuthError(dynamic error) async {
    setState(() {
      _hasError = true;
    });
    
    // Try to handle the error gracefully
    if (!kIsWeb && Platform.isMacOS) {
      if (FirebaseAuthErrorHandler.isMacOSSystemError(error)) {
        // Try native handler
        final nativeResult = await MacOSNativeHandler.handleNSError(error.toString());
        if (nativeResult != null) {
          setState(() {
            _errorMessage = 'Mode de compatibilité macOS activé';
            _hasError = false;
          });
          return;
        }
      }
    }
    
    setState(() {
      _errorMessage = FirebaseAuthErrorHandler.getFriendlyMessage(error);
    });
    
    // Auto-retry after a delay
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _hasError = false;
          _errorMessage = null;
        });
      }
    });
  }
}
