# 🚀 GUIDE DE DÉMARRAGE RAPIDE - SmartFruit

## ⚡ Installation en 5 minutes

### 1️⃣ Configuration Flutter (2 min)

```bash
cd smartfruit
flutter pub get
```

### 2️⃣ Configuration Firebase (1 min)

```bash
# Installer FlutterFire CLI
dart pub global activate flutterfire_cli

# Configurer Firebase automatiquement
flutterfire configure
```

**Suivez les étapes:**

- Sélectionnez votre projet Firebase (ou créez-en un nouveau)
- Choisissez Android et/ou iOS
- Les fichiers seront générés automatiquement

### 3️⃣ Configuration des API IA (30 sec)

**Option A: Google Gemini (Gratuit)**

1. Obtenez une clé sur: https://makersuite.google.com/app/apikey
2. Ajoutez dans `lib/screens/voice_assistant_screen.dart` ligne 36:

```dart
_aiService.setGeminiKey('VOTRE_CLE_ICI');
```

**Option B: OpenAI GPT**

1. Obtenez une clé sur: https://platform.openai.com/api-keys
2. Ajoutez:

```dart
_aiService.setOpenAIKey('VOTRE_CLE_ICI');
```

### 4️⃣ Lancer l'app (30 sec)

```bash
flutter run
```

**C'est tout! L'application devrait démarrer.**

---

## 📱 Premier test

1. **Inscrivez-vous** avec un email/mot de passe
2. **Testez la classification** en prenant une photo d'un fruit
3. **Testez l'assistant vocal** en appuyant sur le microphone

---

## ⚠️ Note importante

Le modèle TFLite inclus est un **placeholder**. Pour une vraie classification:

```bash
cd ml_model
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# Ajoutez votre dataset dans dataset/fruits/
python train_fruit_classifier.py
```

Le modèle sera automatiquement copié dans `assets/model.tflite`.

---

## 🔧 Problèmes courants

**Firebase non configuré?**

```bash
flutterfire configure
```

**Erreur de dépendances?**

```bash
flutter clean
flutter pub get
```

**Permissions manquantes?**
Vérifiez le fichier `GUIDE_COMPLET.md` section "Configuration Android/iOS"

---

## 📚 Documentation complète

Pour plus de détails: **[GUIDE_COMPLET.md](./GUIDE_COMPLET.md)**

---

**Besoin d'aide?** Consultez la section Dépannage du guide complet!
