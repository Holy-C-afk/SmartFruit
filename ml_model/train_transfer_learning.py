
import tensorflow as tf
from tensorflow import keras
from tensorflow.keras import layers
from tensorflow.keras.preprocessing.image import ImageDataGenerator
import os
import numpy as np
import ssl

# Fix SSL error
try:
    _create_unverified_https_context = ssl._create_unverified_context
except AttributeError:
    pass
else:
    ssl._create_default_https_context = _create_unverified_https_context

# Configuration
IMG_SIZE = 224
BATCH_SIZE = 32
EPOCHS = 5  # Fast training
LEARNING_RATE = 0.0001

# Paths
DATASET_DIR = "dataset/fruits/fruits-360_100x100/fruits-360"
TRAIN_DIR = os.path.join(DATASET_DIR, "Training")
TEST_DIR = os.path.join(DATASET_DIR, "Test")
OUTPUT_MODEL_PATH = "../assets/model.tflite"
OUTPUT_LABELS_PATH = "../assets/labels.txt"

# Target Classes (Common fruits)
TARGET_CLASSES = [
    'Apple Golden 1', 'Apple Red 1', 'Apple Granny Smith 1', 'Apple Pink Lady 1', 'Apple Red Delicious 1',
    'Banana', 'Banana 1', # Check which one exists. 'Banana 1' exists. 'Banana' might not.
    'Orange 1', 'Lemon 1', 'Limes 1', 
    'Strawberry 1', 'Blueberry 1', 'Raspberry 1',
    'Mango 1', 'Pineapple 1', 'Avocado 1', 'Watermelon 1',
    'Peach 1', 'Pear 1', 'Grape White 1', 'Grape Blue 1',
    'Kiwi 1', 'Cherry 1', 'Plum 1', 'Pomegranate 1'
]

# Verify classes exist
available_classes = []
for cls in TARGET_CLASSES:
    if os.path.exists(os.path.join(TRAIN_DIR, cls)):
        available_classes.append(cls)
    else:
        print(f"Warning: Class {cls} not found in {TRAIN_DIR}")

print(f"Training on {len(available_classes)} classes: {available_classes}")

# Data Generators
# MobileNetV2 expects [-1, 1]
# We will use rescale=1./127.5 - 1 in the generator? No, ImageDataGenerator rescale is multiplicative.
# We can use preprocessing_function.

def preprocess(img):
    return (img / 127.5) - 1.0

train_datagen = ImageDataGenerator(
    preprocessing_function=preprocess,
    rotation_range=20,
    width_shift_range=0.2,
    height_shift_range=0.2,
    horizontal_flip=True,
    validation_split=0.2
)

train_generator = train_datagen.flow_from_directory(
    TRAIN_DIR,
    target_size=(IMG_SIZE, IMG_SIZE),
    batch_size=BATCH_SIZE,
    class_mode='categorical',
    classes=available_classes,
    subset='training'
)

validation_generator = train_datagen.flow_from_directory(
    TRAIN_DIR,
    target_size=(IMG_SIZE, IMG_SIZE),
    batch_size=BATCH_SIZE,
    class_mode='categorical',
    classes=available_classes,
    subset='validation'
)

# Model - MobileNetV2 Transfer Learning
base_model = tf.keras.applications.MobileNetV2(
    input_shape=(IMG_SIZE, IMG_SIZE, 3),
    include_top=False,
    weights='imagenet'
)
base_model.trainable = False # Freeze base model

model = keras.Sequential([
    base_model,
    layers.GlobalAveragePooling2D(),
    layers.Dropout(0.2),
    layers.Dense(len(available_classes), activation='softmax')
])

model.compile(
    optimizer=keras.optimizers.Adam(learning_rate=LEARNING_RATE),
    loss='categorical_crossentropy',
    metrics=['accuracy']
)

# Train
model.fit(
    train_generator,
    epochs=EPOCHS,
    validation_data=validation_generator
)

# Save Labels
with open(OUTPUT_LABELS_PATH, 'w') as f:
    for cls in available_classes:
        f.write(cls + '\n')
print(f"Labels saved to {OUTPUT_LABELS_PATH}")

# Convert to TFLite
converter = tf.lite.TFLiteConverter.from_keras_model(model)
tflite_model = converter.convert()

with open(OUTPUT_MODEL_PATH, 'wb') as f:
    f.write(tflite_model)
print(f"TFLite model saved to {OUTPUT_MODEL_PATH}")
