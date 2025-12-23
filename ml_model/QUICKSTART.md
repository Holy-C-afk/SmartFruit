# 🚀 Guide de Démarrage Rapide - Entraînement du Modèle

## ⚡ Installation Express (3 commandes)

```bash
cd ml_model

# 1. Vérifier l'environnement
python3 check_setup.py

# 2. Installer le dataset (après configuration Kaggle)
./install_dataset.sh

# 3. Lancer l'entraînement
python3 train_real_model.py
```

## 📋 Prérequis

✅ **Déjà installé dans votre environnement:**

- Python 3.10.4
- TensorFlow 2.15.0
- NumPy 1.26.4
- Pillow (PIL)

❌ **À installer:**

- Kaggle CLI: `pip3 install kaggle`
- Credentials Kaggle (voir ci-dessous)

## 🔑 Configuration Kaggle (Une seule fois)

### 1. Créer un compte Kaggle

Allez sur https://www.kaggle.com et créez un compte gratuit

### 2. Obtenir l'API Token

1. Connectez-vous sur Kaggle
2. Allez dans **Settings** → **Account**: https://www.kaggle.com/settings/account
3. Descendez à la section **API**
4. Cliquez sur **"Create New API Token"**
5. Le fichier `kaggle.json` se télécharge automatiquement

### 3. Installer le fichier

```bash
# Créer le dossier .kaggle
mkdir -p ~/.kaggle

# Déplacer le fichier téléchargé
mv ~/Downloads/kaggle.json ~/.kaggle/

# Sécuriser les permissions
chmod 600 ~/.kaggle/kaggle.json
```

### 4. Vérifier

```bash
cat ~/.kaggle/kaggle.json
```

Vous devriez voir:

```json
{ "username": "votre_nom", "key": "votre_clé_api" }
```

## 📥 Téléchargement du Dataset

### Option 1: Script Automatique (RECOMMANDÉ)

```bash
cd ml_model
./install_dataset.sh
```

Ce script fait tout automatiquement:

- ✅ Installe Kaggle CLI
- ✅ Télécharge le dataset (2GB)
- ✅ Extrait les fichiers
- ✅ Organise la structure
- ✅ Vérifie l'installation

### Option 2: Manuel

```bash
cd ml_model

# Installer Kaggle
pip3 install kaggle

# Télécharger (2GB, ~5-10 min)
mkdir -p dataset
cd dataset
kaggle datasets download -d moltean/fruits

# Extraire
unzip fruits.zip

# Réorganiser
mv fruits-360_dataset/fruits-360 .
rm -rf fruits-360_dataset

# Vérifier
ls fruits-360/Training/
```

## 🧪 Vérification Avant Entraînement

```bash
cd ml_model
python3 check_setup.py
```

**Résultat attendu:**

```
🎉 TOUT EST PRÊT!

🚀 Lancez l'entraînement:
   python3 train_real_model.py
```

## 🚀 Lancer l'Entraînement

```bash
cd ml_model
python3 train_real_model.py
```

### Que va-t-il se passer?

1. **Chargement des données** (1-2 min)

   ```
   ✓ Train: 45,000+ images
   ✓ Validation: 11,000+ images
   ✓ Test: 15,000+ images
   ```

2. **Construction du modèle** (quelques secondes)

   ```
   🏗️  Architecture: CNN 5 couches
   📊 Paramètres: ~15M
   ```

3. **Entraînement** (2-4 heures sur CPU)

   ```
   Epoch 1/50 [==============================] - 180s
   loss: 0.9234 - accuracy: 0.7891 - val_accuracy: 0.8234

   Epoch 10/50 [==============================] - 178s
   loss: 0.2145 - accuracy: 0.9234 - val_accuracy: 0.9012

   ...

   Epoch 50/50 [==============================] - 175s
   loss: 0.0234 - accuracy: 0.9891 - val_accuracy: 0.9523
   ```

4. **Conversion TFLite** (10-20 sec)
   ```
   ✅ Modèle TFLite: 52.4 MB
   ✅ Précision finale: 95.23%
   ```

### Fichiers Générés

```
assets/
  model.tflite          ← Nouveau modèle (50-60 MB)
  labels.txt            ← Labels mis à jour

ml_model/
  best_model.h5         ← Meilleur checkpoint
  training_history.json ← Courbes d'apprentissage
```

## ⏱️ Durée Estimée

| Matériel          | Temps      |
| ----------------- | ---------- |
| CPU (Intel i5/i7) | 2-4 heures |
| CPU (M1/M2 Mac)   | 1-2 heures |
| GPU (NVIDIA)      | 30-60 min  |

**Conseil:** Lancez l'entraînement le soir ou pendant une pause déjeuner!

## 📱 Intégration dans l'App

Une fois l'entraînement terminé:

```bash
# 1. Nettoyer
flutter clean

# 2. Récupérer les dépendances
flutter pub get

# 3. Tester sur émulateur
flutter run -d emulator-5554

# 4. Ou créer un APK
flutter build apk --release
```

## 🧪 Test du Nouveau Modèle

1. Lancez l'app
2. Cliquez sur "Classifier un Fruit"
3. Prenez une photo d'une orange 🍊
4. **Résultat attendu:**
   ```
   ORANGE: 94.5% ✅
   TANGERINE: 3.2%
   GRAPEFRUIT: 1.8%
   ```

Au lieu de:

```
BANANA: 10.5% ❌ (ancien modèle test)
PEAR: 10.4%
GRAPE: 10.0%
```

## 🐛 Problèmes Courants

### Dataset Non Trouvé

**Erreur:**

```
❌ Dataset non trouvé: dataset/fruits-360/Training
```

**Solution:**

1. Vérifiez que vous êtes dans `ml_model/`
2. Vérifiez `ls dataset/fruits-360/Training/`
3. Si vide, relancez `./install_dataset.sh`

### Kaggle Credentials Invalides

**Erreur:**

```
403 - Forbidden
```

**Solution:**

1. Supprimez l'ancien token: `rm ~/.kaggle/kaggle.json`
2. Créez un nouveau token sur Kaggle
3. Réinstallez le fichier

### Out of Memory

**Erreur:**

```
ResourceExhaustedError: OOM when allocating tensor
```

**Solution:**
Éditez `train_real_model.py`:

```python
BATCH_SIZE = 16  # Réduire de 32 à 16 ou 8
```

### Entraînement Trop Long

**Solution:**
Réduisez le nombre d'epochs:

```python
EPOCHS = 25  # Au lieu de 50
```

Précision sera légèrement inférieure (~90% vs 95%)

## 📊 Métriques de Succès

**Modèle test actuel:**

- Précision: ~10% (random)
- Taille: 43 MB
- Entraîné sur: données aléatoires

**Modèle réel attendu:**

- Précision: **85-95%**
- Taille: 50-60 MB
- Entraîné sur: 90,000+ images réelles

## 💡 Astuces

1. **Surveillance:** Ouvrez un autre terminal et lancez `htop` pour voir l'utilisation CPU
2. **Logs:** Les logs sont affichés en temps réel, surveillez `val_accuracy`
3. **Arrêt:** Ctrl+C arrête l'entraînement (le meilleur modèle est sauvegardé)
4. **Reprise:** Pas de reprise automatique, il faut relancer depuis le début

## 🎯 Checklist Complète

- [ ] Python 3.8+ ✅ (vous avez 3.10.4)
- [ ] TensorFlow 2.15 ✅ (déjà installé)
- [ ] Compte Kaggle créé
- [ ] API Token téléchargé
- [ ] Fichier `~/.kaggle/kaggle.json` installé
- [ ] Permissions 600 configurées
- [ ] Dataset téléchargé (2GB)
- [ ] Structure vérifiée avec `check_setup.py`
- [ ] Entraînement lancé
- [ ] Modèle généré dans `assets/`
- [ ] App reconstruite avec `flutter clean && flutter pub get`
- [ ] Tests effectués

## ✨ Résultat Final

Votre app SmartFruit passera de:

```
🍊 → BANANA 10% ❌ (predictions aléatoires)
```

À:

```
🍊 → ORANGE 94% ✅ (reconnaissance précise)
🍌 → BANANA 96% ✅
🍎 → APPLE 93% ✅
```

**Prêt à commencer?**

```bash
cd ml_model
python3 check_setup.py
```

Bonne chance! 🚀
