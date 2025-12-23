import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
// Add platform check import
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:smartfruit/screens/login_screen.dart';
import 'package:smartfruit/screens/register_screen.dart';
import 'package:smartfruit/screens/home_screen.dart';
import 'package:smartfruit/screens/fruit_classifier_screen.dart';
import 'package:smartfruit/screens/voice_assistant_screen.dart';
import 'package:smartfruit/screens/profile_screen.dart';
import 'package:smartfruit/widgets/enhanced_auth_wrapper.dart';
import 'package:smartfruit/services/macos_native_handler.dart';
import 'package:smartfruit/services/platform_auth_service.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize native macOS handlers first
  if (!kIsWeb && Platform.isMacOS) {
    await MacOSNativeHandler.initializeNativeHandler();
  }
  
  // Platform-specific Firebase initialization
  try {
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } else if (Platform.isMacOS) {
      // Alternative approach for macOS to avoid keychain issues
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: 'AIzaSyAQclLiXs-yCsZ5eWDPF9yYkSWHO5bVhsg',
          appId: '1:299763877276:ios:eca22afbaebc68823bf459',
          messagingSenderId: '299763877276',
          projectId: 'smartfruit-14b77',
          storageBucket: 'smartfruit-14b77.firebasestorage.app',
          iosBundleId: 'com.example.smartfruit',
          // Remove persistence settings for macOS
        ),
      );
      
      // Disable Firebase Auth persistence on macOS to avoid keychain issues
      await FirebaseAuth.instance.setPersistence(Persistence.NONE);
    } else {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    print('Firebase initialized successfully');
  } catch (e) {
    print('Firebase initialization error: $e');
    // Continue with app initialization even if Firebase fails
  }
  
  runApp(const SmartFruitApp());
}

class SmartFruitApp extends StatelessWidget {
  const SmartFruitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartFruit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        cardTheme: const CardThemeData(elevation: 2),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.green, width: 2),
          ),
        ),
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
        '/classifier': (context) => const FruitClassifierScreen(),
        '/voice-assistant': (context) => const VoiceAssistantScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
      home: EnhancedAuthWrapper(
        child: const HomeScreen(),
        fallback: const AuthWrapper(),
      ),
    );
  }
}

/// Widget pour gérer l'état d'authentification
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = PlatformAuthService();

    return StreamBuilder(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(authService.getPlatformAuthMessage()),
                ],
              ),
            ),
          );
        }

        if (snapshot.hasData) {
          return const HomeScreen();
        }

        return const LoginScreen();
      },
    );
  }
}
