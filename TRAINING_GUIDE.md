# 🍎 SmartFruit - Guide d'Entraînement du Modèle

## 🎯 Objectif

Remplacer le modèle test actuel (prédictions aléatoires ~10%) par un modèle réel entraîné sur 90,000+ images de fruits (précision 85-95%).

## 📊 Situation Actuelle

**Modèle actuel (test):**
- Entraîné sur: 100 images aléatoires (données fictives)
- Précision: ~10% (random guessing)
- Problème: 🍊 Orange → BANANA 10.5%, PEAR 10.4%

**Modèle cible (réel):**
- Entraîné sur: 90,000+ vraies images de fruits
- Précision: 85-95% (reconnaissance fiable)
- Résultat: 🍊 Orange → ORANGE 94.5% ✅

## 🚀 Processus d'Entraînement (3 Étapes)

### Étape 1: Configuration Kaggle (5 minutes, une seule fois)

1. **Créer un compte Kaggle** (gratuit)
   - Allez sur: https://www.kaggle.com
   - Inscrivez-vous avec votre email

2. **Obtenir l'API Token**
   - Connectez-vous sur Kaggle
   - Allez dans Settings → Account: https://www.kaggle.com/settings/account
   - Section "API" → Cliquez "Create New API Token"
   - Le fichier `kaggle.json` se télécharge automatiquement

3. **Installer le token**
   ```bash
   # Créer le dossier .kaggle
   mkdir -p ~/.kaggle
   
   # Déplacer le fichier téléchargé
   mv ~/Downloads/kaggle.json ~/.kaggle/
   
   # Sécuriser les permissions
   chmod 600 ~/.kaggle/kaggle.json
   ```

4. **Vérifier l'installation**
   ```bash
   cat ~/.kaggle/kaggle.json
   # Doit afficher: {"username":"...","key":"..."}
   ```

### Étape 2: Télécharger le Dataset (10 minutes)

```bash
cd ml_model

# Option A: Script automatique (RECOMMANDÉ)
./install_dataset.sh

# Option B: Commandes manuelles
pip3 install kaggle
mkdir -p dataset && cd dataset
kaggle datasets download -d moltean/fruits
unzip fruits.zip
mv fruits-360_dataset/fruits-360 .
```

**Dataset Fruits-360:**
- Taille: 2 GB
- Images: 90,000+
- Classes: 131 fruits et légumes
- Qualité: Haute résolution, fond blanc

### Étape 3: Lancer l'Entraînement (2-4 heures)

```bash
cd ml_model

# Vérifier que tout est prêt
python3 check_setup.py

# Lancer l'entraînement
python3 train_real_model.py
```

**Pendant l'entraînement:**
```
Epoch 1/50 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 180s
loss: 0.9234 - accuracy: 0.7891 - val_accuracy: 0.8234

Epoch 10/50 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 178s
loss: 0.2145 - accuracy: 0.9234 - val_accuracy: 0.9012

Epoch 50/50 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 175s
loss: 0.0234 - accuracy: 0.9891 - val_accuracy: 0.9523

✅ Entraînement terminé!
✅ Modèle TFLite: 52.4 MB
✅ Précision validation: 95.23%
```

**Fichiers générés:**
```
assets/
  model.tflite          ← Nouveau modèle (50-60 MB)
  labels.txt            ← Labels mis à jour

ml_model/
  best_model.h5         ← Meilleur checkpoint
  training_history.json ← Métriques d'apprentissage
```

## 📱 Intégration dans l'App

```bash
# 1. Nettoyer le projet
flutter clean

# 2. Récupérer les dépendances
flutter pub get

# 3. Tester sur émulateur
flutter run -d emulator-5554

# 4. Créer un nouvel APK
flutter build apk --release
```

Le nouvel APK sera dans:
```
build/app/outputs/flutter-apk/app-release.apk
```

## 🧪 Tests et Vérification

1. **Lancez l'app**
2. **Testez avec différents fruits:**

| Fruit | Résultat Attendu |
|-------|------------------|
| 🍊 Orange | ORANGE: 90-95% |
| 🍌 Banana | BANANA: 92-98% |
| 🍎 Apple | APPLE: 88-94% |
| 🍓 Strawberry | STRAWBERRY: 90-96% |
| 🍇 Grape | GRAPE: 85-92% |

## ⏱️ Durée Totale

| Étape | Durée |
|-------|-------|
| Configuration Kaggle | 5 minutes |
| Téléchargement dataset | 10 minutes |
| Entraînement | 2-4 heures |
| Rebuild app | 5 minutes |
| **TOTAL** | **~3 heures** |

## 📖 Documentation Détaillée

Tous les fichiers sont dans le dossier `ml_model/`:

| Fichier | Description |
|---------|-------------|
| **README.md** | Index général |
| **QUICKSTART.md** | Guide de démarrage rapide |
| **README_TRAINING.md** | Documentation complète |
| `check_setup.py` | Vérification environnement |
| `install_dataset.sh` | Installation automatique |
| `train_real_model.py` | Script d'entraînement |

## 🐛 Dépannage Rapide

### Dataset Non Trouvé
```bash
cd ml_model
ls dataset/fruits-360/Training/
# Si vide → ./install_dataset.sh
```

### Kaggle Credentials Invalides
```bash
rm ~/.kaggle/kaggle.json
# Re-télécharger depuis https://www.kaggle.com/settings/account
mv ~/Downloads/kaggle.json ~/.kaggle/
chmod 600 ~/.kaggle/kaggle.json
```

### Out of Memory
Éditez `ml_model/train_real_model.py`:
```python
BATCH_SIZE = 16  # Réduire de 32 à 16
```

### Entraînement Trop Long
Éditez `ml_model/train_real_model.py`:
```python
EPOCHS = 25  # Réduire de 50 à 25
```

## 🎯 Checklist Complète

- [ ] ✅ Python 3.10.4 installé
- [ ] ✅ TensorFlow 2.15.0 installé
- [ ] ✅ Scripts d'entraînement créés
- [ ] ⬜ Compte Kaggle créé
- [ ] ⬜ API Token installé (~/.kaggle/kaggle.json)
- [ ] ⬜ Dataset téléchargé (2GB)
- [ ] ⬜ Vérification OK (`check_setup.py`)
- [ ] ⬜ Entraînement lancé
- [ ] ⬜ Modèle généré (assets/model.tflite)
- [ ] ⬜ App reconstruite
- [ ] ⬜ Tests effectués

## 🚀 Commande Rapide

Pour les utilisateurs avancés:

```bash
# Tout en une fois (après config Kaggle)
cd ml_model && \
./install_dataset.sh && \
python3 train_real_model.py && \
cd .. && \
flutter clean && \
flutter pub get && \
flutter build apk --release
```

## 💡 Conseils

1. **Lancez l'entraînement le soir** - Il prendra plusieurs heures
2. **Surveillez la mémoire** - Réduisez BATCH_SIZE si nécessaire
3. **Gardez les logs** - Les métriques sont dans training_history.json
4. **Testez sur plusieurs fruits** - Vérifiez la précision sur 10+ images

## ✨ Résultat Final

**Avant:**
```
🍊 Orange photographiée
Résultat: BANANA 10.5%, PEAR 10.4%, GRAPE 10.0%
❌ Prédictions aléatoires
```

**Après:**
```
🍊 Orange photographiée
Résultat: ORANGE 94.5%, TANGERINE 3.2%, GRAPEFRUIT 1.8%
✅ Reconnaissance précise
```

---

**Prêt à commencer?**

```bash
cd ml_model
python3 check_setup.py
```

**Questions?** Consultez `ml_model/QUICKSTART.md`
