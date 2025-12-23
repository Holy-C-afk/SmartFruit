# 🍎 Entraînement du Modèle de Classification de Fruits

## 📋 Prérequis

```bash
# Vérifier Python et TensorFlow
python3 --version  # Python 3.8+
pip3 show tensorflow  # TensorFlow 2.15.0
```

Si TensorFlow n'est pas installé:

```bash
pip3 install tensorflow==2.15.0 numpy matplotlib pillow
```

## 📥 Étape 1: Obtenir le Dataset

### Option A: Dataset Fruits-360 (RECOMMANDÉ)

**Le meilleur dataset pour ce projet - 90,000+ images de haute qualité**

1. **Installer Kaggle CLI:**

```bash
pip3 install kaggle
```

2. **Configurer les credentials Kaggle:**

   - Allez sur https://www.kaggle.com/settings/account
   - Cliquez "Create New API Token"
   - Téléchargez le fichier `kaggle.json`
   - Placez-le dans `~/.kaggle/kaggle.json`
   - Changez les permissions: `chmod 600 ~/.kaggle/kaggle.json`

3. **Télécharger le dataset:**

```bash
cd ml_model
kaggle datasets download -d moltean/fruits
unzip fruits.zip -d dataset/
mv dataset/fruits-360_dataset/fruits-360 dataset/
```

4. **Structure attendue:**

```
ml_model/
  dataset/
    fruits-360/
      Training/
        Apple Red Delicious/
          0_100.jpg
          1_100.jpg
          ...
        Banana/
        Orange/
        ...
      Test/
        Apple Red Delicious/
        Banana/
        ...
```

### Option B: Dataset Manuel

Créez votre propre dataset avec cette structure:

```
ml_model/
  dataset/
    fruits-360/
      Training/
        Apple Red Delicious/  (min 100 images)
        Banana/               (min 100 images)
        Cherry/               (min 100 images)
        Grape White/          (min 100 images)
        Kiwi/                 (min 100 images)
        Mango/                (min 100 images)
        Orange/               (min 100 images)
        Pineapple/            (min 100 images)
        Strawberry/           (min 100 images)
        Watermelon/           (min 100 images)
      Test/
        (mêmes dossiers avec ~20% des images)
```

**Sources d'images:**

- Google Images (attention aux droits)
- Unsplash.com (images libres)
- Pexels.com (images libres)
- Votre propre appareil photo

## 🚀 Étape 2: Lancer l'Entraînement

```bash
cd ml_model
python3 train_real_model.py
```

**Durée estimée:**

- CPU: 2-4 heures
- GPU: 30-60 minutes

**Résultat attendu:**

```
✅ Modèle TFLite sauvegardé: ../assets/model.tflite
✅ Taille: 45-60 MB
✅ Précision validation: 85-95%
```

## 📊 Étape 3: Vérifier les Résultats

Le script crée plusieurs fichiers:

```
assets/
  model.tflite          ← Nouveau modèle entraîné
  labels.txt            ← Labels mis à jour

ml_model/
  best_model.h5         ← Meilleur modèle Keras
  training_history.json ← Métriques d'entraînement
```

## 🔧 Étape 4: Intégrer dans l'App

```bash
# Nettoyer et rebuild
flutter clean
flutter pub get

# Tester sur émulateur
flutter run -d emulator-5554

# Ou créer APK
flutter build apk --release
```

## 📱 Étape 5: Tester

1. Lancez l'app
2. Prenez une photo d'un fruit
3. Vérifiez les prédictions (devraient être précises maintenant!)

**Exemple de résultat attendu:**

```
🍊 Orange détectée
ORANGE: 94.5%
TANGERINE: 3.2%
GRAPEFRUIT: 1.8%
```

## ⚙️ Configuration Avancée

### Modifier les Paramètres

Éditez `train_real_model.py`:

```python
# Taille des images (plus grand = meilleur mais plus lent)
IMG_SIZE = 224  # Essayez 128, 160, 224, 299

# Taille des batchs (ajustez selon votre RAM)
BATCH_SIZE = 32  # Réduisez à 16 si out of memory

# Nombre d'epochs (plus = meilleur mais plus long)
EPOCHS = 50  # Augmentez à 100 pour plus de précision

# Learning rate (vitesse d'apprentissage)
LEARNING_RATE = 0.001  # Réduisez à 0.0001 pour fine-tuning
```

### Ajouter Plus de Fruits

Modifiez la liste `TARGET_CLASSES` dans `train_real_model.py`:

```python
TARGET_CLASSES = [
    'Apple Red Delicious',
    'Banana',
    'Cherry',
    'Grape White',
    'Kiwi',
    'Lemon',        # ← Ajoutez ici
    'Lime',         # ← Ajoutez ici
    'Mango',
    'Orange',
    'Peach',        # ← Ajoutez ici
    'Pineapple',
    'Strawberry',
    'Watermelon'
]
```

**Note:** Les noms doivent correspondre exactement aux dossiers dans le dataset.

## 🐛 Dépannage

### Dataset Non Trouvé

```
❌ Dataset non trouvé: dataset/fruits-360/Training
```

**Solution:** Vérifiez la structure des dossiers. Le chemin doit être:

```
ml_model/dataset/fruits-360/Training/
```

### Out of Memory

```
ResourceExhaustedError: OOM when allocating tensor
```

**Solution:** Réduisez `BATCH_SIZE` dans le script:

```python
BATCH_SIZE = 16  # ou même 8
```

### Précision Faible (<70%)

**Solutions:**

1. Augmentez `EPOCHS` à 100
2. Vérifiez la qualité des images (pas floues, bien éclairées)
3. Augmentez le nombre d'images par classe (min 200)
4. Utilisez le dataset Fruits-360 complet

### Import TensorFlow Échoue

```
ImportError: No module named 'tensorflow'
```

**Solution:**

```bash
pip3 install --upgrade tensorflow==2.15.0
```

## 📈 Améliorer les Performances

### 1. Transfer Learning (Avancé)

Utilisez un modèle pré-entraîné comme base:

```python
base_model = tf.keras.applications.MobileNetV2(
    input_shape=(224, 224, 3),
    include_top=False,
    weights='imagenet'
)
base_model.trainable = False

model = keras.Sequential([
    base_model,
    layers.GlobalAveragePooling2D(),
    layers.Dense(256, activation='relu'),
    layers.Dropout(0.5),
    layers.Dense(num_classes, activation='softmax')
])
```

### 2. Data Augmentation Plus Aggressive

```python
train_datagen = ImageDataGenerator(
    rescale=1./255,
    rotation_range=30,      # Augmentez
    width_shift_range=0.3,  # Augmentez
    height_shift_range=0.3, # Augmentez
    horizontal_flip=True,
    vertical_flip=True,     # Ajoutez
    zoom_range=0.3,         # Augmentez
    brightness_range=[0.8, 1.2]  # Ajoutez
)
```

### 3. Ensembling (Très Avancé)

Entraînez plusieurs modèles et moyennez leurs prédictions.

## 📚 Ressources

- **Dataset Fruits-360:** https://www.kaggle.com/datasets/moltean/fruits
- **TensorFlow Guides:** https://www.tensorflow.org/tutorials
- **Keras Documentation:** https://keras.io/guides/
- **TFLite Guide:** https://www.tensorflow.org/lite/guide

## 🎯 Checklist

- [ ] Python 3.8+ installé
- [ ] TensorFlow 2.15.0 installé
- [ ] Dataset téléchargé et extrait
- [ ] Structure de dossiers correcte
- [ ] Script d'entraînement lancé
- [ ] Modèle TFLite généré
- [ ] App Flutter reconstruite
- [ ] Tests effectués

## ✨ Résultat Final

Avec un vrai dataset, votre app devrait maintenant:

✅ Identifier correctement les fruits (85-95% de précision)
✅ Fournir des prédictions cohérentes
✅ Distinguer entre fruits similaires
✅ Fonctionner hors ligne

**Avant (modèle test):**

```
🍊 Orange → BANANA 10.5%, PEAR 10.4%, GRAPE 10.0% ❌
```

**Après (modèle entraîné):**

```
🍊 Orange → ORANGE 94.5%, TANGERINE 3.2% ✅
```

Bon entraînement! 🚀
