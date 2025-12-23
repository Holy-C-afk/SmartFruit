#!/usr/bin/env python3
"""
Script d'entraînement du modèle de classification de fruits avec vrai dataset
Compatible TensorFlow 2.15.0 et tflite_flutter 0.11.0
"""

import tensorflow as tf
from tensorflow import keras
from tensorflow.keras import layers
from tensorflow.keras.preprocessing.image import ImageDataGenerator
import numpy as np
import os
import json

# Configuration
IMG_SIZE = 224
BATCH_SIZE = 32
EPOCHS = 40
LEARNING_RATE = 0.001

# Chemins - Dataset Fruits-360 100x100 (complet)
DATASET_DIR = "dataset/fruits/fruits-360_100x100/fruits-360"
TRAIN_DIR = os.path.join(DATASET_DIR, "Training")
TEST_DIR = os.path.join(DATASET_DIR, "Test")
OUTPUT_MODEL_PATH = "../assets/model.tflite"
OUTPUT_LABELS_PATH = "../assets/labels.txt"

# 50 classes de fruits/légumes populaires
TARGET_CLASSES = [
    # Pommes (5 variétés)
    'Apple Golden 1', 'Apple Red 1', 'Apple Granny Smith 1', 'Apple Pink Lady 1', 'Apple Red Delicious 1',
    # Agrumes (6)
    'Orange 1', 'Lemon 1', 'Lime 1', 'Grapefruit Pink 1', 'Mandarine 1', 'Clementine 1',
    # Fruits tropicaux (8)
    'Banana 1', 'Mango 1', 'Pineapple 1', 'Papaya 1', 'Coconut 1', 'Passion Fruit 1', 'Kiwi 1', 'Avocado 1',
    # Baies (6)
    'Strawberry 1', 'Blueberry 1', 'Raspberry 1', 'Blackberrie 1', 'Cherry 1', 'Redcurrant 1',
    # Melons (3)
    'Watermelon 1', 'Cantaloupe 1', 'Melon Piel de Sapo 1',
    # Fruits à noyau (5)
    'Peach 1', 'Nectarine 1', 'Plum 1', 'Apricot 1', 'Lychee 1',
    # Raisins et figues (3)
    'Grape White 1', 'Grape Blue 1', 'Fig 1',
    # Poires (2)
    'Pear 1', 'Pear Williams 1',
    # Légumes courants (8)
    'Tomato 1', 'Pepper Red 1', 'Pepper Green 1', 'Carrot 1', 'Cucumber 1', 'Potato Red 1', 'Onion White 1', 'Eggplant 1',
    # Fruits exotiques (4)
    'Pomegranate 1', 'Guava 1', 'Pitahaya Red 1', 'Tamarillo 1',
]

print(f"🍎 Configuration:")
print(f"  - TensorFlow: {tf.__version__}")
print(f"  - Image size: {IMG_SIZE}x{IMG_SIZE}")
print(f"  - Batch size: {BATCH_SIZE}")
print(f"  - Epochs: {EPOCHS}")
print(f"  - Classes cibles: {len(TARGET_CLASSES)}")

# Vérification du dataset
if not os.path.exists(TRAIN_DIR):
    print(f"\n❌ Dataset non trouvé: {TRAIN_DIR}")
    print(f"\n📥 Téléchargez le dataset Fruits-360:")
    print(f"   1. Visitez: https://www.kaggle.com/datasets/moltean/fruits")
    print(f"   2. Téléchargez et extrayez dans: {DATASET_DIR}")
    print(f"   3. Relancez ce script")
    exit(1)

# Filtrer les classes disponibles
available_classes = []
for cls in TARGET_CLASSES:
    train_path = os.path.join(TRAIN_DIR, cls)
    if os.path.exists(train_path):
        num_images = len(os.listdir(train_path))
        available_classes.append(cls)
        print(f"  ✓ {cls}: {num_images} images")
    else:
        print(f"  ⚠️  {cls}: non trouvé")

print(f"\n📊 {len(available_classes)}/{len(TARGET_CLASSES)} classes disponibles")

if len(available_classes) < 10:
    print(f"\n❌ Pas assez de classes trouvées!")
    exit(1)

# Data Augmentation pour l'entraînement
train_datagen = ImageDataGenerator(
    rescale=1./255,
    rotation_range=20,
    width_shift_range=0.2,
    height_shift_range=0.2,
    horizontal_flip=True,
    zoom_range=0.2,
    shear_range=0.2,
    fill_mode='nearest',
    validation_split=0.2  # 80% train, 20% validation
)

# Pas d'augmentation pour la validation/test
test_datagen = ImageDataGenerator(
    rescale=1./255
)

# Générateurs de données
print("\n🔄 Chargement des données...")

train_generator = train_datagen.flow_from_directory(
    TRAIN_DIR,
    target_size=(IMG_SIZE, IMG_SIZE),
    batch_size=BATCH_SIZE,
    class_mode='categorical',
    classes=available_classes,
    subset='training',
    shuffle=True
)

validation_generator = train_datagen.flow_from_directory(
    TRAIN_DIR,
    target_size=(IMG_SIZE, IMG_SIZE),
    batch_size=BATCH_SIZE,
    class_mode='categorical',
    classes=available_classes,
    subset='validation',
    shuffle=False
)

# Test generator (si disponible)
test_generator = None
if os.path.exists(TEST_DIR):
    test_generator = test_datagen.flow_from_directory(
        TEST_DIR,
        target_size=(IMG_SIZE, IMG_SIZE),
        batch_size=BATCH_SIZE,
        class_mode='categorical',
        classes=available_classes,
        shuffle=False
    )
    print(f"✓ Test: {test_generator.samples} images")

print(f"✓ Train: {train_generator.samples} images")
print(f"✓ Validation: {validation_generator.samples} images")

# Construction du modèle CNN
print("\n🏗️  Construction du modèle...")

def create_model(num_classes):
    """Modèle CNN optimisé pour classification de fruits"""
    
    model = keras.Sequential([
        # Block 1
        layers.Conv2D(32, (3, 3), activation='relu', input_shape=(IMG_SIZE, IMG_SIZE, 3)),
        layers.BatchNormalization(),
        layers.MaxPooling2D((2, 2)),
        
        # Block 2
        layers.Conv2D(64, (3, 3), activation='relu'),
        layers.BatchNormalization(),
        layers.MaxPooling2D((2, 2)),
        
        # Block 3
        layers.Conv2D(128, (3, 3), activation='relu'),
        layers.BatchNormalization(),
        layers.MaxPooling2D((2, 2)),
        
        # Block 4
        layers.Conv2D(256, (3, 3), activation='relu'),
        layers.BatchNormalization(),
        layers.MaxPooling2D((2, 2)),
        
        # Block 5
        layers.Conv2D(512, (3, 3), activation='relu'),
        layers.BatchNormalization(),
        layers.GlobalAveragePooling2D(),
        
        # Dense layers
        layers.Dropout(0.5),
        layers.Dense(512, activation='relu'),
        layers.BatchNormalization(),
        layers.Dropout(0.3),
        layers.Dense(256, activation='relu'),
        layers.Dropout(0.2),
        
        # Output
        layers.Dense(num_classes, activation='softmax')
    ])
    
    return model

model = create_model(len(available_classes))

# Compilation
model.compile(
    optimizer=keras.optimizers.Adam(learning_rate=LEARNING_RATE),
    loss='categorical_crossentropy',
    metrics=['accuracy', 'top_k_categorical_accuracy']
)

print("\n📋 Architecture du modèle:")
model.summary()

# Callbacks
callbacks = [
    # Early stopping
    keras.callbacks.EarlyStopping(
        monitor='val_loss',
        patience=10,
        restore_best_weights=True,
        verbose=1
    ),
    
    # Réduction du learning rate
    keras.callbacks.ReduceLROnPlateau(
        monitor='val_loss',
        factor=0.5,
        patience=5,
        min_lr=1e-7,
        verbose=1
    ),
    
    # Sauvegarde du meilleur modèle
    keras.callbacks.ModelCheckpoint(
        'best_model.h5',
        monitor='val_accuracy',
        save_best_only=True,
        verbose=1
    )
]

# Entraînement
print(f"\n🚀 Début de l'entraînement ({EPOCHS} epochs)...")
print("=" * 60)

history = model.fit(
    train_generator,
    epochs=EPOCHS,
    validation_data=validation_generator,
    callbacks=callbacks,
    verbose=1
)

print("\n" + "=" * 60)
print("✅ Entraînement terminé!")

# Évaluation
print("\n📊 Évaluation du modèle...")

val_loss, val_acc, val_top5 = model.evaluate(validation_generator, verbose=0)
print(f"  Validation - Loss: {val_loss:.4f}, Accuracy: {val_acc*100:.2f}%, Top-5: {val_top5*100:.2f}%")

if test_generator:
    test_loss, test_acc, test_top5 = model.evaluate(test_generator, verbose=0)
    print(f"  Test - Loss: {test_loss:.4f}, Accuracy: {test_acc*100:.2f}%, Top-5: {test_top5*100:.2f}%")

# Conversion en TFLite
print("\n🔄 Conversion en TFLite...")

converter = tf.lite.TFLiteConverter.from_keras_model(model)

# PAS d'optimisation pour éviter les opcodes incompatibles
# converter.optimizations = [tf.lite.Optimize.DEFAULT]

# Conversion
tflite_model = converter.convert()

# Sauvegarde
os.makedirs(os.path.dirname(OUTPUT_MODEL_PATH), exist_ok=True)
with open(OUTPUT_MODEL_PATH, 'wb') as f:
    f.write(tflite_model)

size_mb = len(tflite_model) / (1024 * 1024)
print(f"✅ Modèle TFLite sauvegardé: {OUTPUT_MODEL_PATH}")
print(f"✅ Taille: {size_mb:.2f} MB")

# Sauvegarde des labels (noms des classes en minuscules)
simple_labels = [cls.lower() for cls in available_classes]
with open(OUTPUT_LABELS_PATH, 'w') as f:
    f.write('\n'.join(simple_labels))

print(f"✅ Labels sauvegardés: {OUTPUT_LABELS_PATH}")
print(f"   {len(simple_labels)} classes")

# Test du modèle TFLite
print("\n🧪 Test du modèle TFLite...")
interpreter = tf.lite.Interpreter(model_path=OUTPUT_MODEL_PATH)
interpreter.allocate_tensors()

input_details = interpreter.get_input_details()
output_details = interpreter.get_output_details()

print(f"  Input shape: {input_details[0]['shape']}")
print(f"  Output shape: {output_details[0]['shape']}")

# Test avec une image aléatoire
test_input = np.random.rand(1, IMG_SIZE, IMG_SIZE, 3).astype(np.float32)
interpreter.set_tensor(input_details[0]['index'], test_input)
interpreter.invoke()
output = interpreter.get_tensor(output_details[0]['index'])

predicted_class = np.argmax(output[0])
confidence = output[0][predicted_class] * 100

print(f"✅ Test réussi! Prédiction: {simple_labels[predicted_class]} ({confidence:.2f}%)")

# Sauvegarde de l'historique
history_data = {
    'accuracy': [float(x) for x in history.history['accuracy']],
    'val_accuracy': [float(x) for x in history.history['val_accuracy']],
    'loss': [float(x) for x in history.history['loss']],
    'val_loss': [float(x) for x in history.history['val_loss']],
    'final_val_accuracy': float(val_acc),
    'classes': simple_labels
}

with open('training_history.json', 'w') as f:
    json.dump(history_data, f, indent=2)

print(f"✅ Historique sauvegardé: training_history.json")

print("\n" + "=" * 60)
print("🎉 CONFIGURATION TERMINÉE!")
print("=" * 60)
print(f"\n📱 Prochaines étapes:")
print(f"  1. Modèle TFLite: {OUTPUT_MODEL_PATH} ({size_mb:.1f} MB)")
print(f"  2. Précision validation: {val_acc*100:.2f}%")
if test_generator:
    print(f"  3. Précision test: {test_acc*100:.2f}%")
print(f"  4. Lancez: flutter clean && flutter pub get")
print(f"  5. Rebuild APK: flutter build apk --release")
print(f"\n✨ Votre app aura maintenant des prédictions précises!")
