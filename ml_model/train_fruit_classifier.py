"""
SmartFruit - Script d'entraînement du modèle CNN pour classification de fruits
Auteur: SmartFruit Team
Date: 2025

Ce script crée, entraîne et convertit un modèle CNN en TFLite pour la classification de fruits.
"""

import tensorflow as tf
from tensorflow import keras
from tensorflow.keras import layers
from tensorflow.keras.preprocessing.image import ImageDataGenerator
from tensorflow.keras.callbacks import EarlyStopping, ReduceLROnPlateau, ModelCheckpoint
import numpy as np
import matplotlib.pyplot as plt
import os
from pathlib import Path

# Configuration
IMG_SIZE = 224  # Taille d'image standard (peut être 100, 150, 224)
BATCH_SIZE = 32
EPOCHS = 50
LEARNING_RATE = 0.001

# Chemins (à adapter selon votre structure)
DATASET_PATH = "dataset/fruits"  # Structure: dataset/fruits/train/ et dataset/fruits/test/
MODEL_SAVE_PATH = "models/fruit_classifier.h5"
TFLITE_MODEL_PATH = "../assets/model.tflite"
LABELS_PATH = "../assets/labels.txt"


class FruitClassifierTrainer:
    """Classe pour gérer l'entraînement du modèle de classification de fruits"""
    
    def __init__(self, dataset_path, img_size=224):
        self.dataset_path = dataset_path
        self.img_size = img_size
        self.model = None
        self.history = None
        self.class_names = None
        
    def create_data_generators(self):
        """Crée les générateurs de données avec augmentation"""
        print("📊 Création des générateurs de données...")
        
        # Augmentation des données pour l'entraînement
        train_datagen = ImageDataGenerator(
            rescale=1./255,
            rotation_range=30,
            width_shift_range=0.2,
            height_shift_range=0.2,
            shear_range=0.2,
            zoom_range=0.2,
            horizontal_flip=True,
            fill_mode='nearest',
            validation_split=0.2  # 20% pour validation
        )
        
        # Pas d'augmentation pour les données de test
        test_datagen = ImageDataGenerator(rescale=1./255)
        
        # Générateur d'entraînement
        self.train_generator = train_datagen.flow_from_directory(
            os.path.join(self.dataset_path, 'train'),
            target_size=(self.img_size, self.img_size),
            batch_size=BATCH_SIZE,
            class_mode='categorical',
            subset='training'
        )
        
        # Générateur de validation
        self.validation_generator = train_datagen.flow_from_directory(
            os.path.join(self.dataset_path, 'train'),
            target_size=(self.img_size, self.img_size),
            batch_size=BATCH_SIZE,
            class_mode='categorical',
            subset='validation'
        )
        
        # Générateur de test
        self.test_generator = test_datagen.flow_from_directory(
            os.path.join(self.dataset_path, 'test'),
            target_size=(self.img_size, self.img_size),
            batch_size=BATCH_SIZE,
            class_mode='categorical',
            shuffle=False
        )
        
        self.class_names = list(self.train_generator.class_indices.keys())
        self.num_classes = len(self.class_names)
        
        print(f"✅ Classes détectées: {self.class_names}")
        print(f"✅ Nombre de classes: {self.num_classes}")
        print(f"✅ Images d'entraînement: {self.train_generator.samples}")
        print(f"✅ Images de validation: {self.validation_generator.samples}")
        print(f"✅ Images de test: {self.test_generator.samples}")
        
    def build_cnn_model(self):
        """Construit un modèle CNN performant"""
        print("\n🏗️ Construction du modèle CNN...")
        
        model = keras.Sequential([
            # Premier bloc convolutif
            layers.Conv2D(32, (3, 3), activation='relu', 
                         input_shape=(self.img_size, self.img_size, 3)),
            layers.BatchNormalization(),
            layers.MaxPooling2D((2, 2)),
            layers.Dropout(0.25),
            
            # Deuxième bloc convolutif
            layers.Conv2D(64, (3, 3), activation='relu'),
            layers.BatchNormalization(),
            layers.MaxPooling2D((2, 2)),
            layers.Dropout(0.25),
            
            # Troisième bloc convolutif
            layers.Conv2D(128, (3, 3), activation='relu'),
            layers.BatchNormalization(),
            layers.MaxPooling2D((2, 2)),
            layers.Dropout(0.25),
            
            # Quatrième bloc convolutif
            layers.Conv2D(256, (3, 3), activation='relu'),
            layers.BatchNormalization(),
            layers.MaxPooling2D((2, 2)),
            layers.Dropout(0.25),
            
            # Couches denses
            layers.Flatten(),
            layers.Dense(512, activation='relu'),
            layers.BatchNormalization(),
            layers.Dropout(0.5),
            layers.Dense(256, activation='relu'),
            layers.BatchNormalization(),
            layers.Dropout(0.5),
            layers.Dense(self.num_classes, activation='softmax')
        ])
        
        self.model = model
        print("✅ Modèle construit avec succès!")
        print(f"\n📋 Architecture du modèle:")
        self.model.summary()
        
    def compile_model(self):
        """Compile le modèle"""
        print("\n⚙️ Compilation du modèle...")
        
        self.model.compile(
            optimizer=keras.optimizers.Adam(learning_rate=LEARNING_RATE),
            loss='categorical_crossentropy',
            metrics=['accuracy', 'top_k_categorical_accuracy']
        )
        print("✅ Modèle compilé!")
        
    def train_model(self):
        """Entraîne le modèle"""
        print("\n🚀 Début de l'entraînement...\n")
        
        # Callbacks
        callbacks = [
            EarlyStopping(
                monitor='val_loss',
                patience=10,
                restore_best_weights=True,
                verbose=1
            ),
            ReduceLROnPlateau(
                monitor='val_loss',
                factor=0.5,
                patience=5,
                min_lr=1e-7,
                verbose=1
            ),
            ModelCheckpoint(
                MODEL_SAVE_PATH,
                monitor='val_accuracy',
                save_best_only=True,
                verbose=1
            )
        ]
        
        # Entraînement
        self.history = self.model.fit(
            self.train_generator,
            validation_data=self.validation_generator,
            epochs=EPOCHS,
            callbacks=callbacks,
            verbose=1
        )
        
        print("\n✅ Entraînement terminé!")
        
    def evaluate_model(self):
        """Évalue le modèle sur les données de test"""
        print("\n📊 Évaluation du modèle sur les données de test...")
        
        test_loss, test_accuracy, test_top_k = self.model.evaluate(self.test_generator)
        
        print(f"\n✅ Résultats sur le jeu de test:")
        print(f"   - Loss: {test_loss:.4f}")
        print(f"   - Accuracy: {test_accuracy*100:.2f}%")
        print(f"   - Top-3 Accuracy: {test_top_k*100:.2f}%")
        
        return test_accuracy
        
    def plot_training_history(self):
        """Affiche les courbes d'apprentissage"""
        print("\n📈 Génération des graphiques...")
        
        fig, axes = plt.subplots(1, 2, figsize=(15, 5))
        
        # Accuracy
        axes[0].plot(self.history.history['accuracy'], label='Train Accuracy')
        axes[0].plot(self.history.history['val_accuracy'], label='Val Accuracy')
        axes[0].set_title('Model Accuracy')
        axes[0].set_xlabel('Epoch')
        axes[0].set_ylabel('Accuracy')
        axes[0].legend()
        axes[0].grid(True)
        
        # Loss
        axes[1].plot(self.history.history['loss'], label='Train Loss')
        axes[1].plot(self.history.history['val_loss'], label='Val Loss')
        axes[1].set_title('Model Loss')
        axes[1].set_xlabel('Epoch')
        axes[1].set_ylabel('Loss')
        axes[1].legend()
        axes[1].grid(True)
        
        plt.tight_layout()
        plt.savefig('training_history.png', dpi=300, bbox_inches='tight')
        print("✅ Graphique sauvegardé: training_history.png")
        plt.show()
        
    def convert_to_tflite(self):
        """Convertit le modèle en TFLite"""
        print("\n🔄 Conversion du modèle en TFLite...")
        
        # Créer le dossier assets s'il n'existe pas
        os.makedirs(os.path.dirname(TFLITE_MODEL_PATH), exist_ok=True)
        
        # Conversion avec optimisation
        converter = tf.lite.TFLiteConverter.from_keras_model(self.model)
        converter.optimizations = [tf.lite.Optimize.DEFAULT]
        converter.target_spec.supported_types = [tf.float16]
        
        tflite_model = converter.convert()
        
        # Sauvegarder le modèle TFLite
        with open(TFLITE_MODEL_PATH, 'wb') as f:
            f.write(tflite_model)
        
        # Taille du modèle
        size_mb = os.path.getsize(TFLITE_MODEL_PATH) / (1024 * 1024)
        print(f"✅ Modèle TFLite sauvegardé: {TFLITE_MODEL_PATH}")
        print(f"✅ Taille du modèle: {size_mb:.2f} MB")
        
    def save_labels(self):
        """Sauvegarde les labels dans un fichier texte"""
        print("\n💾 Sauvegarde des labels...")
        
        os.makedirs(os.path.dirname(LABELS_PATH), exist_ok=True)
        
        with open(LABELS_PATH, 'w') as f:
            for class_name in self.class_names:
                f.write(f"{class_name}\n")
        
        print(f"✅ Labels sauvegardés: {LABELS_PATH}")
        
    def test_tflite_model(self):
        """Teste le modèle TFLite"""
        print("\n🧪 Test du modèle TFLite...")
        
        # Charger le modèle TFLite
        interpreter = tf.lite.Interpreter(model_path=TFLITE_MODEL_PATH)
        interpreter.allocate_tensors()
        
        input_details = interpreter.get_input_details()
        output_details = interpreter.get_output_details()
        
        print(f"✅ Input shape: {input_details[0]['shape']}")
        print(f"✅ Output shape: {output_details[0]['shape']}")
        
        # Test avec une image aléatoire
        test_image = np.random.rand(1, self.img_size, self.img_size, 3).astype(np.float32)
        interpreter.set_tensor(input_details[0]['index'], test_image)
        interpreter.invoke()
        output = interpreter.get_tensor(output_details[0]['index'])
        
        print(f"✅ Test réussi! Output shape: {output.shape}")
        

def create_sample_dataset_structure():
    """Crée la structure de dossiers pour le dataset (optionnel)"""
    print("\n📁 Création de la structure de dossiers pour le dataset...")
    
    # Exemples de fruits communs
    fruit_classes = [
        'apple', 'banana', 'orange', 'grape', 'strawberry',
        'watermelon', 'pineapple', 'mango', 'kiwi', 'pear'
    ]
    
    base_path = Path(DATASET_PATH)
    
    for split in ['train', 'test']:
        for fruit in fruit_classes:
            folder_path = base_path / split / fruit
            folder_path.mkdir(parents=True, exist_ok=True)
    
    print(f"✅ Structure créée dans: {DATASET_PATH}")
    print("⚠️ Veuillez placer vos images dans les dossiers appropriés.")
    

def main():
    """Fonction principale"""
    print("=" * 80)
    print(" " * 20 + "🍎 SmartFruit - Entraînement CNN 🍌")
    print("=" * 80)
    
    # Créer la structure si le dataset n'existe pas
    if not os.path.exists(DATASET_PATH):
        print(f"\n⚠️ Le dossier {DATASET_PATH} n'existe pas.")
        create_structure = input("Voulez-vous créer la structure de dossiers? (y/n): ")
        if create_structure.lower() == 'y':
            create_sample_dataset_structure()
            print("\n⚠️ Veuillez ajouter vos images et relancer le script.")
            return
        else:
            print("❌ Dataset introuvable. Arrêt du programme.")
            return
    
    # Initialiser le trainer
    trainer = FruitClassifierTrainer(DATASET_PATH, IMG_SIZE)
    
    try:
        # Pipeline complet
        trainer.create_data_generators()
        trainer.build_cnn_model()
        trainer.compile_model()
        trainer.train_model()
        accuracy = trainer.evaluate_model()
        trainer.plot_training_history()
        trainer.convert_to_tflite()
        trainer.save_labels()
        trainer.test_tflite_model()
        
        print("\n" + "=" * 80)
        print(" " * 25 + "✅ SUCCÈS COMPLET! 🎉")
        print("=" * 80)
        print(f"\n📊 Accuracy finale: {accuracy*100:.2f}%")
        print(f"📦 Modèle TFLite: {TFLITE_MODEL_PATH}")
        print(f"📝 Labels: {LABELS_PATH}")
        print("\n🚀 Le modèle est prêt à être utilisé dans Flutter!")
        
    except Exception as e:
        print(f"\n❌ Erreur: {e}")
        raise


if __name__ == "__main__":
    main()
