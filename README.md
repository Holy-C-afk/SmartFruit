# SmartFruit 🍎

Application mobile de classification de fruits par IA avec assistant vocal intelligent.

## 🎯 Fonctionnalités

- ✅ Authentification Firebase complète
- 🤖 Classification de fruits par IA (TensorFlow Lite)
- 🎤 Assistant vocal (Speech-to-Text + Text-to-Speech)
- 💬 Intégration GPT/Gemini pour informations nutritionnelles
- 📱 Interface Material 3 moderne

## 🚀 Démarrage rapide

### Prérequis

- Flutter SDK (≥3.10.1)
- Python 3.8+
- Firebase CLI
- Android Studio / Xcode

### Installation

1. **Cloner le projet**

```bash
git clone <votre-repo>
cd smartfruit
```

2. **Installer les dépendances Flutter**

```bash
flutter pub get
```

3. **Configurer Firebase**

```bash
flutterfire configure
```

4. **Entraîner le modèle IA**

```bash
cd ml_model
python -m venv venv
source venv/bin/activate  # Sur Windows: venv\Scripts\activate
pip install -r requirements.txt
python train_fruit_classifier.py
```

5. **Configurer les clés API**

Dans `lib/screens/voice_assistant_screen.dart` ou créer un fichier `.env`:

```dart
_aiService.setGeminiKey('YOUR_GEMINI_API_KEY');
// OU
_aiService.setOpenAIKey('YOUR_OPENAI_API_KEY');
```

6. **Lancer l'application**

```bash
flutter run
```

## 📁 Structure du projet

```
smartfruit/
├── lib/
│   ├── main.dart
│   ├── screens/          # Écrans UI
│   ├── services/         # Services (Auth, IA, Voice)
│   ├── widgets/          # Composants réutilisables
│   └── models/           # Modèles de données
├── assets/
│   ├── model.tflite      # Modèle IA
│   └── labels.txt        # Classes de fruits
├── ml_model/
│   └── train_fruit_classifier.py
└── GUIDE_COMPLET.md      # Documentation détaillée
```

## 📖 Documentation complète

Pour une documentation détaillée incluant:

- Configuration Firebase
- Entraînement du modèle IA
- Configuration des permissions
- Déploiement Android/iOS
- Wireframes UI/UX
- Dépannage

Consultez **[GUIDE_COMPLET.md](./GUIDE_COMPLET.md)**

## 🛠️ Technologies utilisées

- **Flutter** - Framework mobile
- **Firebase** - Authentification et backend
- **TensorFlow Lite** - Classification IA
- **Speech-to-Text** - Reconnaissance vocale
- **Flutter TTS** - Synthèse vocale
- **GPT/Gemini** - Assistant IA

## 📱 Captures d'écran

_(Ajoutez vos screenshots ici)_

## 🤝 Contribution

Les contributions sont les bienvenues! N'hésitez pas à:

1. Fork le projet
2. Créer une branche feature
3. Commit vos changements
4. Push vers la branche
5. Ouvrir une Pull Request

## 📄 Licence

Ce projet est sous licence MIT.

## 👥 Auteurs

- SmartFruit Team

## 📧 Contact

Pour toute question ou suggestion, contactez-nous!

---

**Version:** 1.0.0  
**Dernière mise à jour:** 27 Novembre 2025
