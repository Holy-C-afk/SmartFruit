# 📦 SmartFruit - APK Release

## Date de génération

**27 Novembre 2025, 21:01**

---

## ✅ APK Générés avec Succès

### 📱 APK Universal (Tous appareils)

- **Fichier**: `app-release.apk`
- **Taille**: **87 MB**
- **Compatibilité**: Tous les appareils Android (ARM64, ARMv7, x86_64)
- **Chemin**: `build/app/outputs/flutter-apk/app-release.apk`
- ✅ **Recommandé pour tests et distribution simple**

### 📱 APK Split par Architecture (Taille optimisée)

#### ARM64-v8a (Appareils modernes 64-bit)

- **Fichier**: `app-arm64-v8a-release.apk`
- **Taille**: **42 MB** (52% plus petit !)
- **Compatibilité**: Smartphones et tablettes 64-bit modernes (2017+)
- **Exemples**: Samsung Galaxy S8+, Google Pixel 2+, OnePlus 5+
- ✅ **Recommandé pour la plupart des utilisateurs**

#### ARMv7 (Appareils anciens 32-bit)

- **Fichier**: `app-armeabi-v7a-release.apk`
- **Taille**: **37 MB** (58% plus petit !)
- **Compatibilité**: Anciens appareils 32-bit
- **Exemples**: Appareils Android pré-2017

#### x86_64 (Émulateurs et tablettes Intel)

- **Fichier**: `app-x86_64-release.apk`
- **Taille**: **45 MB** (48% plus petit !)
- **Compatibilité**: Émulateurs Android, tablettes/chromebooks Intel
- **Exemples**: Chromebook, certaines tablettes

---

## 📋 Informations de Build

### Configuration

- **Version Flutter**: 3.38.3
- **Version Dart**: 3.10.1
- **SDK Android**: API 21+ (Android 5.0+)
- **Mode**: Release (optimisé)
- **Minification**: Désactivée (pour compatibilité TensorFlow Lite)
- **Obfuscation**: Non
- **Signature**: Debug key (à remplacer pour production)

### Dépendances Principales

- Firebase Auth 5.7.0
- Cloud Firestore 5.6.12
- TensorFlow Lite Flutter 0.11.0
- Speech to Text 7.0.0
- Flutter TTS 4.1.0
- Permission Handler 11.4.0
- Image Picker 1.1.2

### Assets Inclus

- ✅ Modèle TFLite (11 MB) - Classification de 10 fruits
- ✅ Labels de fruits (10 classes)
- ✅ Icônes et images UI
- ✅ Polices Material Icons (tree-shaken: 4 KB)

---

## 🚀 Installation

### Option 1: APK Universal (Simple)

```bash
# Sur l'émulateur
adb -s emulator-5554 install build/app/outputs/flutter-apk/app-release.apk

# Sur un appareil physique
adb install build/app/outputs/flutter-apk/app-release.apk
```

### Option 2: APK Optimisé par Architecture

```bash
# Pour ARM64 (la plupart des smartphones modernes)
adb install build/app/outputs/flutter-apk/app-arm64-v8a-release.apk

# Pour ARMv7 (anciens appareils)
adb install build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk

# Pour x86_64 (émulateurs)
adb install build/app/outputs/flutter-apk/app-x86_64-release.apk
```

### Option 3: Transfert manuel

1. Copier l'APK sur votre téléphone (via USB, email, cloud, etc.)
2. Ouvrir l'APK sur le téléphone
3. Autoriser l'installation depuis "Sources inconnues" si demandé
4. Installer l'application

---

## 🔐 Configuration Requise

### Permissions Android

- ✅ INTERNET - Firebase et API
- ✅ CAMERA - Capture de photos de fruits
- ✅ RECORD_AUDIO - Assistant vocal
- ✅ READ_MEDIA_IMAGES - Galerie photos
- ✅ READ_EXTERNAL_STORAGE - Accès fichiers
- ✅ WRITE_EXTERNAL_STORAGE - Sauvegarde

### Services

- ✅ Firebase Authentication (Email/Password)
- ✅ Cloud Firestore (base de données utilisateurs)
- ⚠️ API Gemini/OpenAI (optionnel - pour assistant IA avancé)

---

## 🧪 Tests Fonctionnels

### Fonctionnalités Testées

- ✅ Authentification (Login/Register)
- ✅ Navigation entre écrans
- ✅ Chargement du modèle TFLite (11 MB)
- ✅ Permissions microphone et caméra
- ✅ Interface utilisateur Material 3

### Fonctionnalités à Tester

- 🔄 Classification de fruits (prédictions aléatoires avec modèle de test)
- 🔄 Assistant vocal (Speech-to-Text + TTS)
- 🔄 Connexion Firebase en conditions réelles
- 🔄 Réponses IA (nécessite configuration clé API)

---

## ⚠️ Notes Importantes

### 1. Signature de l'APK

L'APK est actuellement signé avec les **clés de debug**. Pour une **distribution publique** (Google Play Store), il faut:

1. Créer un keystore de production
2. Configurer `android/key.properties`
3. Modifier `android/app/build.gradle.kts` pour utiliser le keystore
4. Rebuild avec `flutter build apk --release`

### 2. Modèle de Classification

Le modèle TFLite actuel est **entraîné sur données factices**:

- ✅ Structure valide (pas d'erreur de chargement)
- ⚠️ Prédictions **aléatoires** (précision ~10%)
- 📚 Pour de vraies prédictions, entraîner avec un dataset réel:
  ```bash
  python3 ml_model/train_fruit_classifier.py --dataset ./dataset/fruits
  ```

### 3. API d'Intelligence Artificielle

L'assistant vocal est fonctionnel mais limité sans clé API:

- ✅ Speech-to-Text fonctionne
- ✅ Text-to-Speech fonctionne
- ⚠️ Réponses IA nécessitent une clé Gemini ou OpenAI

**Configuration**:

```dart
// Dans lib/screens/voice_assistant_screen.dart, ligne 36
_aiService.setGeminiKey('VOTRE_CLE_API_GEMINI');
// ou
_aiService.setOpenAIKey('VOTRE_CLE_API_OPENAI');
```

### 4. Email de Vérification Firebase

Le système d'envoi d'email est implémenté mais nécessite:

- Configuration des templates dans Firebase Console
- Configuration SMTP ou utilisation des emails Firebase par défaut
- Personnalisation du domaine (optionnel)

---

## 📊 Comparaison des Tailles

| Type APK      | Taille | Réduction | Appareils Cibles            |
| ------------- | ------ | --------- | --------------------------- |
| **Universal** | 87 MB  | 0%        | Tous                        |
| **ARM64-v8a** | 42 MB  | **-52%**  | 95% des smartphones (2017+) |
| **ARMv7**     | 37 MB  | **-58%**  | Anciens appareils           |
| **x86_64**    | 45 MB  | **-48%**  | Émulateurs, Chromebooks     |

**Recommandation**: Utiliser les APK split sur Google Play Store pour optimiser automatiquement les téléchargements.

---

## 🔄 Commandes de Rebuild

### Rebuild complet

```bash
cd "/Volumes/DATA/EMSI/Semestre_9/Développement multiplateforme - Flutter/SmartFruit/smartfruit"
flutter clean
flutter pub get
flutter build apk --release
```

### APK Split optimisés

```bash
flutter build apk --split-per-abi --release
```

### APK avec obfuscation (production)

```bash
flutter build apk --release --obfuscate --split-debug-info=./debug-info
```

---

## 📱 Distribution

### Google Play Store

1. Créer un compte développeur Google Play (25$ une fois)
2. Créer une nouvelle application
3. Configurer les métadonnées (icône, screenshots, description)
4. Uploader l'**app-release.apk** ou utiliser App Bundle (recommandé)
5. Configurer les tests internes/fermés/ouverts
6. Soumettre pour révision

### App Bundle (Recommandé pour Play Store)

```bash
flutter build appbundle --release
# Génère: build/app/outputs/bundle/release/app-release.aab (plus petit!)
```

### Distribution Directe

- Partager l'APK via lien direct, email, cloud
- Les utilisateurs doivent activer "Sources inconnues"
- Considérer une plateforme comme Firebase App Distribution

---

## 🎉 Résumé

✅ **4 fichiers APK générés avec succès**

- Universal: 87 MB (compatible tous appareils)
- ARM64: 42 MB (recommandé)
- ARMv7: 37 MB (anciens appareils)
- x86_64: 45 MB (émulateurs)

✅ **Application prête pour installation et tests**

- Toutes les fonctionnalités core implémentées
- Permissions configurées
- Firebase connecté
- Modèle TFLite inclus

⚠️ **Avant production**:

1. Configurer signature de production
2. Entraîner modèle avec vrai dataset
3. Ajouter clé API pour assistant IA
4. Tester sur appareils réels variés
5. Configurer Firebase email templates

---

## 📞 Support

Pour toute question ou problème:

1. Vérifier les logs: `adb logcat | grep smartfruit`
2. Consulter TESTS_RESULTATS.md
3. Consulter GUIDE_COMPLET.md
4. Vérifier Firebase Console pour erreurs d'auth

**Version de l'app**: 1.0.0+1
**Date de build**: 27 Novembre 2025, 21:01
**Environnement**: macOS 15.2, Flutter 3.38.3
