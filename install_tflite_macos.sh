#!/bin/bash

# Script pour installer TensorFlow Lite pour macOS
# Ce script télécharge et configure la librairie native TensorFlow Lite pour macOS

echo "🔄 Installation de TensorFlow Lite pour macOS..."

# Créer le dossier pour les librairies natives
mkdir -p macos/Runner

# URLs pour les différentes versions
URLS=(
    "https://github.com/tensorflow/tensorflow/releases/download/v2.14.0/libtensorflowlite_c-mac.dylib"
    "https://github.com/tensorflow/tensorflow/releases/download/v2.13.0/libtensorflowlite_c-mac.dylib"
    "https://storage.googleapis.com/tensorflow/libtensorflowlite/prod/tensorflow/release/lite/tools/nightly/latest/darwin_x86_64/libtensorflowlite_c.dylib"
)

# Essayer de télécharger depuis différentes sources
for url in "${URLS[@]}"; do
    echo "📥 Tentative de téléchargement depuis: $url"
    if curl -L -o macos/Runner/libtensorflowlite_c-mac.dylib "$url"; then
        if [[ -f "macos/Runner/libtensorflowlite_c-mac.dylib" && -s "macos/Runner/libtensorflowlite_c-mac.dylib" ]]; then
            echo "✅ Téléchargement réussi!"
            break
        fi
    fi
    echo "❌ Échec du téléchargement, essai suivant..."
done

# Vérifier si le fichier existe
if [[ ! -f "macos/Runner/libtensorflowlite_c-mac.dylib" || ! -s "macos/Runner/libtensorflowlite_c-mac.dylib" ]]; then
    echo "⚠️ Téléchargement automatique échoué, tentative avec Homebrew..."
    
    # Essayer d'installer avec Homebrew si disponible
    if command -v brew &> /dev/null; then
        echo "🍺 Installation via Homebrew..."
        brew install tensorflow
        
        # Chercher la librairie dans les installations Homebrew
        LIB_PATH=$(find /opt/homebrew -name "*tensorflow*" -name "*.dylib" 2>/dev/null | head -1)
        if [[ -n "$LIB_PATH" ]]; then
            echo "📋 Copie depuis: $LIB_PATH"
            cp "$LIB_PATH" macos/Runner/libtensorflowlite_c-mac.dylib
        fi
    else
        echo "❌ Homebrew non disponible"
    fi
fi

# Alternative: utiliser un placeholder ou une version différente
if [[ ! -f "macos/Runner/libtensorflowlite_c-mac.dylib" || ! -s "macos/Runner/libtensorflowlite_c-mac.dylib" ]]; then
    echo "⚠️ Création d'un fichier placeholder..."
    echo "Cette approche nécessitera une solution alternative pour TensorFlow Lite"
    
    # Créer un message informatif
    cat > tflite_install_guide.md << 'EOF'
# Guide d'installation TensorFlow Lite pour macOS

## Problème
La librairie native `libtensorflowlite_c-mac.dylib` est manquante pour macOS.

## Solutions possibles:

### Option 1: Téléchargement manuel
1. Allez sur https://github.com/tensorflow/tensorflow/releases
2. Téléchargez `libtensorflowlite_c-mac.dylib` pour votre version
3. Placez-le dans `macos/Runner/`

### Option 2: Utiliser tflite_flutter_helper
```yaml
dependencies:
  tflite_flutter: ^0.10.4
  tflite_flutter_helper: ^0.3.1
```

### Option 3: Alternative avec ML Kit (Google)
```yaml
dependencies:
  google_mlkit_image_labeling: ^0.10.0
```

### Option 4: Solution custom avec dart:ffi
Implémenter une solution native personnalisée.
EOF
    
    echo "📄 Guide créé dans tflite_install_guide.md"
fi

# Vérifier le résultat final
if [[ -f "macos/Runner/libtensorflowlite_c-mac.dylib" && -s "macos/Runner/libtensorflowlite_c-mac.dylib" ]]; then
    echo "✅ Installation réussie!"
    ls -la "macos/Runner/libtensorflowlite_c-mac.dylib"
    echo "🔄 Vous pouvez maintenant relancer 'flutter pub get' et rebuilder l'app"
else
    echo "❌ Installation échouée. Consultez tflite_install_guide.md pour les alternatives."
fi
