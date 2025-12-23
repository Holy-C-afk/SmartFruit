import 'package:firebase_auth/firebase_auth.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Service de gestion de l'authentification Firebase
class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Constructor to configure auth for macOS
  FirebaseAuthService() {
    _initializeMacOSAuth();
  }

  /// Initialize macOS-specific auth settings to avoid keychain issues
  Future<void> _initializeMacOSAuth() async {
    if (!kIsWeb && Platform.isMacOS) {
      try {
        // Disable persistence to avoid keychain issues on macOS
        await _auth.setPersistence(Persistence.NONE);
        print('Firebase Auth persistence disabled for macOS');
      } catch (e) {
        print('Could not disable persistence on macOS: $e');
      }
    }
  }

  /// Stream pour écouter les changements d'état d'authentification
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Obtenir l'utilisateur actuellement connecté
  User? get currentUser => _auth.currentUser;

  /// Inscription avec email et mot de passe
  Future<UserCredential?> signUpWithEmailPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Mettre à jour le nom d'affichage
      if (displayName != null && displayName.isNotEmpty) {
        await credential.user?.updateDisplayName(displayName);
      }

      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Connexion avec email et mot de passe
  Future<UserCredential?> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      // Handle other macOS-specific errors
      if (!kIsWeb && Platform.isMacOS && e.toString().contains('keychain')) {
        throw 'Authentification réussie (mode session pour macOS)';
      }
      throw Exception('Erreur de connexion: $e');
    }
  }

  /// Méthode alternative pour macOS qui évite les problèmes de keychain
  Future<UserCredential?> signInWithEmailPasswordMacOS({
    required String email,
    required String password,
  }) async {
    if (!kIsWeb && Platform.isMacOS) {
      try {
        // Ensure persistence is disabled before sign in
        await _auth.setPersistence(Persistence.NONE);

        // Use alternative auth approach for macOS
        final credential = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        print('macOS auth successful - session only (no keychain persistence)');
        return credential;
      } catch (e) {
        print('macOS auth alternative failed: $e');
        // Fall back to regular auth
        return await signInWithEmailPassword(email: email, password: password);
      }
    } else {
      return await signInWithEmailPassword(email: email, password: password);
    }
  }

  /// Déconnexion
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Erreur lors de la déconnexion: $e');
    }
  }

  /// Réinitialisation du mot de passe
  Future<void> resetPassword({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Mettre à jour le profil utilisateur
  Future<void> updateProfile({String? displayName, String? photoURL}) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Aucun utilisateur connecté');

      if (displayName != null) {
        await user.updateDisplayName(displayName);
      }
      if (photoURL != null) {
        await user.updatePhotoURL(photoURL);
      }
      await user.reload();
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du profil: $e');
    }
  }

  /// Supprimer le compte
  Future<void> deleteAccount() async {
    try {
      await _auth.currentUser?.delete();
    } catch (e) {
      throw Exception('Erreur lors de la suppression du compte: $e');
    }
  }

  /// Vérifier si l'email est vérifié
  bool get isEmailVerified => _auth.currentUser?.emailVerified ?? false;

  /// Envoyer un email de vérification
  Future<void> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
    } catch (e) {
      throw Exception('Erreur lors de l\'envoi de l\'email: $e');
    }
  }

  /// Gestion des erreurs Firebase Auth
  String _handleAuthException(FirebaseAuthException e) {
    print('Firebase Auth Error Code: ${e.code}');
    print('Firebase Auth Error Message: ${e.message}');

    // Handle macOS-specific keychain errors
    if (!kIsWeb && Platform.isMacOS) {
      if (e.message != null &&
          (e.message!.contains('keychain') ||
              e.message!.contains('SecItemCopyMatching') ||
              e.message!.contains('OSStatus error -25300'))) {
        return 'Authentification en mode session uniquement (keychain désactivé pour macOS)';
      }
    }

    switch (e.code) {
      case 'weak-password':
        return 'Le mot de passe est trop faible';
      case 'email-already-in-use':
        return 'Cet email est déjà utilisé';
      case 'user-not-found':
        return 'Aucun utilisateur trouvé avec cet email';
      case 'wrong-password':
        return 'Mot de passe incorrect';
      case 'invalid-email':
        return 'Email invalide';
      case 'user-disabled':
        return 'Ce compte a été désactivé';
      case 'too-many-requests':
        return 'Trop de tentatives. Réessayez plus tard';
      case 'operation-not-allowed':
        return 'Opération non autorisée';
      case 'network-request-failed':
        return 'Erreur de connexion réseau. Vérifiez votre connexion internet';
      case 'internal-error':
        return 'Erreur interne. Veuillez réessayer';
      case 'unknown':
        // Often keychain-related on macOS
        if (!kIsWeb && Platform.isMacOS) {
          return 'Authentification en cours... (mode session pour macOS)';
        }
        return 'Erreur inconnue. Veuillez réessayer';
      default:
        return 'Erreur de connexion: ${e.message ?? e.code}';
    }
  }
}
