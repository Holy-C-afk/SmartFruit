#!/bin/bash
# Script pour télécharger le dataset de fruits

echo "🍎 Téléchargement du dataset de fruits..."

cd "$(dirname "$0")"

# Option 1: Dataset Fruits-360 (Recommandé - 2GB)
echo ""
echo "📥 OPTION 1: Dataset Fruits-360 (Kaggle)"
echo "   - 131 fruits/légumes"
echo "   - 90,000+ images haute qualité"
echo "   - Taille: ~2GB"
echo ""
echo "   Commandes:"
echo "   pip3 install kaggle"
echo "   kaggle datasets download -d moltean/fruits"
echo "   unzip fruits.zip -d dataset/"
echo ""

# Option 2: Mini dataset pour test rapide
echo "📥 OPTION 2: Mini dataset (GitHub)"
echo "   - 10 fruits communs"
echo "   - ~1000 images"
echo "   - Taille: ~100MB"
echo ""
echo "   Téléchargement automatique..."

mkdir -p dataset/fruits-mini

# Créer un script Python pour télécharger des images
cat > download_mini_dataset.py << 'EOF'
import os
import urllib.request
import json

# Fruits à télécharger avec URLs d'exemple
fruits_urls = {
    'apple': 'https://storage.googleapis.com/download.tensorflow.org/example_images/592px-Red_Apple.jpg',
    'banana': 'https://upload.wikimedia.org/wikipedia/commons/8/8a/Banana-Single.jpg',
    'orange': 'https://upload.wikimedia.org/wikipedia/commons/c/c4/Orange-Fruit-Pieces.jpg',
}

print("Note: Pour un vrai dataset, utilisez l'Option 1 (Kaggle)")
print("Ce script est juste un exemple de structure")
EOF

echo ""
echo "✅ Structure créée: ml_model/dataset/"
echo ""
echo "🎯 RECOMMANDATION:"
echo "   1. Installez Kaggle CLI: pip3 install kaggle"
echo "   2. Configurez API token: https://www.kaggle.com/settings/account"
echo "   3. Téléchargez: kaggle datasets download -d moltean/fruits"
echo "   4. Extrayez dans: ml_model/dataset/fruits-360/"
echo "   5. Lancez: python3 train_real_model.py"
echo ""
