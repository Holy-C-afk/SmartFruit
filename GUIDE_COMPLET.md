# 🍎 SmartFruit - Guide Complet d'Installation et de Développement

## 📋 Table des Matières

1. [Vue d'ensemble](#vue-densemble)
2. [Configuration Python et IA](#configuration-python-et-ia)
3. [Configuration Flutter](#configuration-flutter)
4. [Configuration Firebase](#configuration-firebase)
5. [Configuration des API IA](#configuration-des-api-ia)
6. [Compilation et Déploiement](#compilation-et-déploiement)
7. [Architecture du projet](#architecture-du-projet)
8. [Wireframes UI/UX](#wireframes-uiux)
9. [Dépannage](#dépannage)

---

## 🎯 Vue d'ensemble

SmartFruit est une application mobile complète qui combine :

- ✅ **Authentification Firebase** (inscription, connexion, reset password)
- 🤖 **Classification IA** de fruits via TensorFlow Lite
- 🎤 **Assistant vocal** avec Speech-to-Text et Text-to-Speech
- 💬 **Intégration API** GPT/Gemini pour informations sur les fruits
- 📱 **UI Material 3** moderne et épurée

---

## 🐍 Configuration Python et IA

### Étape 1: Installation de l'environnement Python

```bash
# Créer un environnement virtuel
cd ml_model
python3 -m venv venv

# Activer l'environnement
# Sur macOS/Linux:
source venv/bin/activate
# Sur Windows:
venv\Scripts\activate

# Installer les dépendances
pip install -r requirements.txt
```

### Étape 2: Préparer le dataset

```
dataset/
└── fruits/
    ├── train/
    │   ├── apple/
    │   │   ├── image1.jpg
    │   │   └── image2.jpg
    │   ├── banana/
    │   └── orange/
    └── test/
        ├── apple/
        ├── banana/
        └── orange/
```

**Sources de datasets recommandées:**

- [Kaggle Fruits 360](https://www.kaggle.com/datasets/moltean/fruits)
- [Fruit Recognition Dataset](https://www.kaggle.com/datasets/chrisfilo/fruit-recognition)

**Minimum recommandé par classe:**

- Entraînement: 300-500 images
- Test: 50-100 images

### Étape 3: Entraîner le modèle

```bash
cd ml_model
python train_fruit_classifier.py
```

**Sortie attendue:**

- `models/fruit_classifier.h5` - Modèle Keras complet
- `../assets/model.tflite` - Modèle TFLite optimisé
- `../assets/labels.txt` - Liste des classes
- `training_history.png` - Graphiques d'entraînement

**Configuration du modèle (dans train_fruit_classifier.py):**

```python
IMG_SIZE = 224  # Taille des images (100, 150, ou 224)
BATCH_SIZE = 32
EPOCHS = 50
LEARNING_RATE = 0.001
```

---

## 📱 Configuration Flutter

### Étape 1: Installation des dépendances

```bash
# Installer Flutter (si pas déjà fait)
# https://docs.flutter.dev/get-started/install

# Vérifier l'installation
flutter doctor

# Dans le dossier du projet
flutter pub get
```

### Étape 2: Configuration Android

**android/app/build.gradle:**

```gradle
android {
    ...
    defaultConfig {
        ...
        minSdkVersion 21  // Minimum requis pour TFLite
        targetSdkVersion 34
        multiDexEnabled true
    }
    ...
}
```

**android/app/src/main/AndroidManifest.xml:**

```xml
<manifest ...>
    <!-- Permissions -->
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.CAMERA"/>
    <uses-permission android:name="android.permission.RECORD_AUDIO"/>
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>

    <application ...>
        ...
    </application>
</manifest>
```

### Étape 3: Configuration iOS

**ios/Podfile:**

```ruby
platform :ios, '12.0'

# Ajouter à la fin
post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    target.build_configurations.each do |config|
      config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] ||= [
        '$(inherited)',
        'PERMISSION_CAMERA=1',
        'PERMISSION_MICROPHONE=1',
        'PERMISSION_PHOTOS=1',
      ]
    end
  end
end
```

**ios/Runner/Info.plist:**

```xml
<dict>
    ...
    <key>NSCameraUsageDescription</key>
    <string>Nous avons besoin de la caméra pour prendre des photos de fruits</string>

    <key>NSMicrophoneUsageDescription</key>
    <string>Nous avons besoin du microphone pour l'assistant vocal</string>

    <key>NSPhotoLibraryUsageDescription</key>
    <string>Nous avons besoin d'accéder à vos photos pour classifier les fruits</string>

    <key>NSSpeechRecognitionUsageDescription</key>
    <string>Nous avons besoin de la reconnaissance vocale pour l'assistant</string>
</dict>
```

---

## 🔥 Configuration Firebase

### Étape 1: Créer un projet Firebase

1. Aller sur [Firebase Console](https://console.firebase.google.com/)
2. Créer un nouveau projet "SmartFruit"
3. Activer **Authentication** > Email/Password
4. (Optionnel) Activer **Firestore** pour l'historique

### Étape 2: Configuration Android

```bash
# Installer Firebase CLI
npm install -g firebase-tools

# Se connecter
firebase login

# Configurer FlutterFire
dart pub global activate flutterfire_cli
flutterfire configure
```

**Suivre les instructions et sélectionner:**

- ✅ Android
- ✅ iOS
- ❌ Web (optionnel)

Cela générera automatiquement:

- `lib/firebase_options.dart`
- Configuration Android et iOS

### Étape 3: Vérification

Le fichier `lib/firebase_options.dart` devrait être créé automatiquement.

---

## 🤖 Configuration des API IA

### Option 1: Google Gemini (Recommandé - Gratuit)

1. Aller sur [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Créer une clé API
3. Dans l'app, configurez:

```dart
// Dans voice_assistant_screen.dart ou classifier_screen.dart
_aiService.setGeminiKey('VOTRE_CLE_GEMINI');
```

### Option 2: OpenAI GPT

1. Aller sur [OpenAI Platform](https://platform.openai.com/api-keys)
2. Créer une clé API
3. Dans l'app, configurez:

```dart
_aiService.setOpenAIKey('VOTRE_CLE_OPENAI');
```

### Configuration sécurisée (Production)

**Créer un fichier `.env`:**

```
GEMINI_API_KEY=votre_clé_ici
OPENAI_API_KEY=votre_clé_ici
```

**Installer flutter_dotenv:**

```yaml
dependencies:
  flutter_dotenv: ^5.1.0
```

**Charger les clés:**

```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

await dotenv.load();
_aiService.setGeminiKey(dotenv.env['GEMINI_API_KEY']!);
```

---

## 🚀 Compilation et Déploiement

### Développement

```bash
# Android
flutter run

# iOS
flutter run

# Spécifier un appareil
flutter devices
flutter run -d <device_id>
```

### Build de production

#### Android (APK)

```bash
# Debug APK
flutter build apk

# Release APK
flutter build apk --release

# APK par ABI (plus petit)
flutter build apk --split-per-abi --release
```

**Fichiers générés:**

- `build/app/outputs/flutter-apk/app-release.apk`

#### Android (AAB - Google Play)

```bash
# Générer une clé de signature
keytool -genkey -v -keystore ~/smartfruit-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias smartfruit

# Configurer android/key.properties
storePassword=<password>
keyPassword=<password>
keyAlias=smartfruit
storeFile=<path-to-jks>

# Build AAB
flutter build appbundle --release
```

**Fichier généré:**

- `build/app/outputs/bundle/release/app-release.aab`

#### iOS

```bash
# Build iOS
flutter build ios --release

# Ouvrir dans Xcode
open ios/Runner.xcworkspace
```

**Dans Xcode:**

1. Sélectionner "Any iOS Device"
2. Product > Archive
3. Distribute App > App Store Connect

---

## 📁 Architecture du projet

```
smartfruit/
├── lib/
│   ├── main.dart                    # Point d'entrée, routing
│   ├── screens/
│   │   ├── login_screen.dart        # Connexion
│   │   ├── register_screen.dart     # Inscription
│   │   ├── home_screen.dart         # Accueil
│   │   ├── fruit_classifier_screen.dart  # Classification IA
│   │   ├── voice_assistant_screen.dart   # Assistant vocal
│   │   └── profile_screen.dart      # Profil utilisateur
│   ├── services/
│   │   ├── firebase_auth_service.dart    # Authentification
│   │   ├── tflite_service.dart           # IA TFLite
│   │   ├── voice_service.dart            # STT + TTS
│   │   └── ai_api_service.dart           # GPT/Gemini
│   ├── widgets/                     # Composants réutilisables
│   └── models/                      # Modèles de données
├── assets/
│   ├── model.tflite                 # Modèle IA
│   ├── labels.txt                   # Classes de fruits
│   └── images/                      # Images de l'app
├── ml_model/
│   ├── train_fruit_classifier.py    # Script d'entraînement
│   ├── requirements.txt             # Dépendances Python
│   └── dataset/                     # Dataset de fruits
├── android/                         # Configuration Android
├── ios/                             # Configuration iOS
└── pubspec.yaml                     # Dépendances Flutter
```

---

## 🎨 Wireframes UI/UX

### Écran de connexion

```
┌─────────────────────────┐
│      [Logo Pomme]       │
│      SmartFruit         │
│                         │
│  ┌─────────────────┐    │
│  │ 📧 Email        │    │
│  └─────────────────┘    │
│  ┌─────────────────┐    │
│  │ 🔒 Password     │    │
│  └─────────────────┘    │
│                         │
│  [Se connecter]         │
│  Pas de compte? S'inscrire│
└─────────────────────────┘
```

### Écran d'accueil

```
┌─────────────────────────┐
│ Bonjour, [Nom]!         │
│                         │
│ ┌─────┐  ┌─────┐       │
│ │ 📷  │  │ 🎤  │       │
│ │Classifier│Voice│      │
│ └─────┘  └─────┘       │
│ ┌─────┐  ┌─────┐       │
│ │ 👤  │  │ 🚪  │       │
│ │Profil│ │Exit │       │
│ └─────┘  └─────┘       │
│                         │
│ [💡 Info box]           │
└─────────────────────────┘
```

### Écran de classification

```
┌─────────────────────────┐
│ ← Classifier un fruit   │
│                         │
│ ┌─────────────────┐     │
│ │                 │     │
│ │  [Image fruit]  │     │
│ │                 │     │
│ └─────────────────┘     │
│                         │
│ [📷 Caméra] [🖼️ Galerie]│
│                         │
│ Résultats:              │
│ • POMME      ████ 85%   │
│ • ORANGE     ██   12%   │
│ • BANANE     █     3%   │
│                         │
│ [📋 Informations...]    │
└─────────────────────────┘
```

### Écran assistant vocal

```
┌─────────────────────────┐
│ ← Assistant Vocal       │
│                         │
│ [🎤 Écoute en cours...] │
│                         │
│ ┌─────────────────┐     │
│ │ Vous: Comment    │     │
│ │ conserver les    │     │
│ │ pommes?          │     │
│ └─────────────────┘     │
│                         │
│ ┌─────────────────┐     │
│ │ Assistant: Les   │     │
│ │ pommes se        │     │
│ │ conservent...    │     │
│ └─────────────────┘     │
│                         │
│        [🎤]             │
│   [Micro principal]     │
└─────────────────────────┘
```

---

## 🔧 Dépannage

### Erreur TFLite

**Problème:** "Model file not found"

```bash
# Vérifier que le modèle existe
ls assets/model.tflite
ls assets/labels.txt

# Nettoyer et rebuilder
flutter clean
flutter pub get
flutter build apk
```

### Erreur Firebase

**Problème:** "Firebase not initialized"

```bash
# Reconfigurer Firebase
flutterfire configure

# Vérifier firebase_options.dart
```

### Erreur de permissions

**Android:** Permissions refusées

```xml
<!-- Vérifier dans AndroidManifest.xml -->
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
```

**iOS:** Demander les permissions

```dart
await Permission.camera.request();
await Permission.microphone.request();
```

### Problème de reconnaissance vocale

```dart
// Vérifier la disponibilité
if (!_voiceService.speechAvailable) {
  print('Service non disponible');
}

// Tester les locales
final locales = await _voiceService.getLocales();
print(locales);
```

### API IA ne répond pas

```dart
// Vérifier la clé API
print('API Key configured: ${_aiService._geminiKey != null}');

// Tester la connexion
try {
  final response = await _aiService.sendMessage('Test');
  print(response.text);
} catch (e) {
  print('Erreur: $e');
}
```

---

## 📊 Optimisations recommandées

### Performance du modèle

1. **Quantization:**

```python
converter.optimizations = [tf.lite.Optimize.DEFAULT]
converter.target_spec.supported_types = [tf.float16]
```

2. **Réduire la taille:**

```python
IMG_SIZE = 150  # Au lieu de 224
```

### Cache et stockage

```dart
// Utiliser SharedPreferences pour cache
final prefs = await SharedPreferences.getInstance();
await prefs.setString('last_fruit', fruitName);
```

### Firestore (optionnel)

```dart
// Sauvegarder l'historique
await FirebaseFirestore.instance
  .collection('predictions')
  .add({
    'userId': user.uid,
    'fruit': result.label,
    'confidence': result.confidence,
    'timestamp': FieldValue.serverTimestamp(),
  });
```

---

## 📝 Commandes utiles

```bash
# Flutter
flutter doctor -v
flutter clean
flutter pub get
flutter pub upgrade
flutter analyze
flutter test

# Python
pip list
pip freeze > requirements.txt
python --version

# Firebase
firebase login
firebase projects:list
flutterfire configure

# Git
git init
git add .
git commit -m "Initial commit"
git remote add origin <url>
git push -u origin main
```

---

## 🎓 Ressources supplémentaires

- [Flutter Documentation](https://docs.flutter.dev/)
- [Firebase Flutter](https://firebase.flutter.dev/)
- [TensorFlow Lite](https://www.tensorflow.org/lite)
- [Material Design 3](https://m3.material.io/)
- [Kaggle Datasets](https://www.kaggle.com/datasets)

---

## 📧 Support

Pour toute question ou problème:

1. Vérifier la section Dépannage
2. Consulter les logs: `flutter logs`
3. Vérifier les issues GitHub du projet

---

**Version:** 1.0.0  
**Dernière mise à jour:** 27 Novembre 2025  
**Auteur:** SmartFruit Team

---

## ✅ Checklist de déploiement

- [ ] Modèle IA entraîné et converti en TFLite
- [ ] Firebase configuré (Authentication activée)
- [ ] Clés API (Gemini/OpenAI) configurées
- [ ] Permissions Android/iOS ajoutées
- [ ] Tests effectués sur appareil réel
- [ ] APK/IPA buildé et testé
- [ ] Documentation utilisateur créée
- [ ] Screenshots de l'app préparés
- [ ] Prêt pour publication Play Store/App Store

Bonne chance avec SmartFruit! 🍎🚀
