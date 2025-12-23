"""
Script simplifié pour créer un modèle TFLite de test
Ce modèle minimal permet de tester l'application sans dataset complet
"""

import tensorflow as tf
from tensorflow import keras
from tensorflow.keras import layers
import numpy as np
import os

# Configuration
IMG_SIZE = 224
NUM_CLASSES = 10

# Labels de fruits
FRUIT_LABELS = [
    'apple', 'banana', 'orange', 'grape', 'strawberry',
    'watermelon', 'pineapple', 'mango', 'kiwi', 'pear'
]

def create_simple_model():
    """Crée un modèle CNN simple pour test"""
    print("🏗️ Création d'un modèle CNN simple pour test...")
    
    model = keras.Sequential([
        # Couche d'entrée
        layers.Input(shape=(IMG_SIZE, IMG_SIZE, 3)),
        
        # Blocs convolutifs
        layers.Conv2D(32, (3, 3), activation='relu'),
        layers.MaxPooling2D((2, 2)),
        layers.Conv2D(64, (3, 3), activation='relu'),
        layers.MaxPooling2D((2, 2)),
        layers.Conv2D(128, (3, 3), activation='relu'),
        layers.MaxPooling2D((2, 2)),
        
        # Couches denses
        layers.Flatten(),
        layers.Dense(128, activation='relu'),
        layers.Dropout(0.5),
        layers.Dense(NUM_CLASSES, activation='softmax')
    ])
    
    model.compile(
        optimizer='adam',
        loss='categorical_crossentropy',
        metrics=['accuracy']
    )
    
    print("✅ Modèle créé!")
    model.summary()
    
    return model

def train_with_dummy_data(model):
    """Entraîne le modèle avec des données factices pour initialiser les poids"""
    print("\n🎲 Génération de données de test...")
    
    # Créer des données factices
    x_train = np.random.rand(100, IMG_SIZE, IMG_SIZE, 3).astype(np.float32)
    y_train = keras.utils.to_categorical(
        np.random.randint(0, NUM_CLASSES, 100), 
        NUM_CLASSES
    )
    
    print("🚀 Entraînement rapide (juste pour initialiser les poids)...")
    model.fit(
        x_train, y_train,
        epochs=3,
        batch_size=16,
        verbose=1
    )
    
    print("✅ Entraînement terminé!")

def convert_to_tflite(model, output_path):
    """Convertit le modèle en TFLite"""
    print(f"\n🔄 Conversion en TFLite...")
    
    # Créer le dossier si nécessaire
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    
    # Conversion SANS optimisations pour compatibilité maximale
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    # Ne pas utiliser d'optimisations pour éviter les opcodes avancés
    tflite_model = converter.convert()
    
    # Sauvegarder
    with open(output_path, 'wb') as f:
        f.write(tflite_model)
    
    size_mb = os.path.getsize(output_path) / (1024 * 1024)
    print(f"✅ Modèle TFLite sauvegardé: {output_path}")
    print(f"✅ Taille: {size_mb:.2f} MB")

def save_labels(labels, output_path):
    """Sauvegarde les labels"""
    print(f"\n💾 Sauvegarde des labels...")
    
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    
    with open(output_path, 'w') as f:
        for label in labels:
            f.write(f"{label}\n")
    
    print(f"✅ Labels sauvegardés: {output_path}")

def test_tflite_model(model_path):
    """Teste le modèle TFLite"""
    print(f"\n🧪 Test du modèle TFLite...")
    
    # Charger le modèle
    interpreter = tf.lite.Interpreter(model_path=model_path)
    interpreter.allocate_tensors()
    
    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()
    
    print(f"✅ Input shape: {input_details[0]['shape']}")
    print(f"✅ Output shape: {output_details[0]['shape']}")
    
    # Test avec une image aléatoire
    test_image = np.random.rand(1, IMG_SIZE, IMG_SIZE, 3).astype(np.float32)
    interpreter.set_tensor(input_details[0]['index'], test_image)
    interpreter.invoke()
    output = interpreter.get_tensor(output_details[0]['index'])
    
    print(f"✅ Test réussi! Output shape: {output.shape}")
    print(f"✅ Prédiction test: {FRUIT_LABELS[output[0].argmax()]} ({output[0].max()*100:.2f}%)")

def main():
    """Fonction principale"""
    print("=" * 80)
    print(" " * 20 + "🍎 SmartFruit - Modèle de Test 🍌")
    print("=" * 80)
    print("\n⚠️  Ce script crée un modèle de TEST sans entraînement réel.")
    print("    Pour une vraie classification, utilisez train_fruit_classifier.py")
    print("    avec un dataset complet.\n")
    
    # Chemins
    model_path = "../assets/model.tflite"
    labels_path = "../assets/labels.txt"
    
    try:
        # Créer le modèle
        model = create_simple_model()
        
        # Entraîner avec données factices
        train_with_dummy_data(model)
        
        # Convertir en TFLite
        convert_to_tflite(model, model_path)
        
        # Sauvegarder les labels
        save_labels(FRUIT_LABELS, labels_path)
        
        # Tester
        test_tflite_model(model_path)
        
        print("\n" + "=" * 80)
        print(" " * 25 + "✅ SUCCÈS! 🎉")
        print("=" * 80)
        print(f"\n📦 Modèle TFLite: {model_path}")
        print(f"📝 Labels: {labels_path}")
        print("\n🚀 Le modèle de test est prêt à être utilisé dans Flutter!")
        print("⚠️  Note: Ce modèle donnera des prédictions aléatoires.")
        print("   Pour de vraies prédictions, entraînez avec un vrai dataset.\n")
        
    except Exception as e:
        print(f"\n❌ Erreur: {e}")
        raise

if __name__ == "__main__":
    main()
