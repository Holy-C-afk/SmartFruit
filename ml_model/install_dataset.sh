#!/bin/bash
# Script d'installation rapide du dataset Fruits-360

set -e  # Arrêter en cas d'erreur

echo "🍎 INSTALLATION DU DATASET FRUITS-360"
echo "======================================"

cd "$(dirname "$0")"

# 1. Vérifier pip
echo ""
echo "📦 Étape 1/4: Vérification de pip..."
if ! command -v pip3 &> /dev/null; then
    echo "❌ pip3 non trouvé. Installez Python 3 avec pip."
    exit 1
fi
echo "✅ pip3 trouvé"

# 2. Installer kaggle
echo ""
echo "📥 Étape 2/4: Installation de Kaggle CLI..."
pip3 install -q kaggle
echo "✅ Kaggle CLI installé"

# 3. Vérifier les credentials
echo ""
echo "🔑 Étape 3/4: Vérification des credentials Kaggle..."
KAGGLE_CONFIG="$HOME/.kaggle/kaggle.json"

if [ ! -f "$KAGGLE_CONFIG" ]; then
    echo "⚠️  Fichier kaggle.json non trouvé"
    echo ""
    echo "📋 ACTIONS REQUISES:"
    echo "   1. Allez sur: https://www.kaggle.com/settings/account"
    echo "   2. Cliquez sur 'Create New API Token'"
    echo "   3. Téléchargez le fichier kaggle.json"
    echo "   4. Placez-le dans: $HOME/.kaggle/kaggle.json"
    echo "   5. Exécutez: chmod 600 $HOME/.kaggle/kaggle.json"
    echo "   6. Relancez ce script"
    echo ""
    exit 1
fi

echo "✅ Credentials trouvés"

# 4. Télécharger le dataset
echo ""
echo "📥 Étape 4/4: Téléchargement du dataset (~2GB)..."
echo "   Cela peut prendre 5-10 minutes selon votre connexion..."

mkdir -p dataset
cd dataset

# Télécharger
if [ ! -f "fruits.zip" ]; then
    kaggle datasets download -d moltean/fruits
    echo "✅ Téléchargement terminé"
else
    echo "✅ Archive déjà téléchargée"
fi

# Extraire
echo ""
echo "📂 Extraction du dataset..."
if [ ! -d "fruits-360_dataset" ]; then
    unzip -q fruits.zip
    echo "✅ Extraction terminée"
else
    echo "✅ Dataset déjà extrait"
fi

# Réorganiser
if [ -d "fruits-360_dataset/fruits-360" ]; then
    if [ ! -d "fruits-360" ]; then
        mv fruits-360_dataset/fruits-360 .
        rm -rf fruits-360_dataset
        echo "✅ Structure réorganisée"
    else
        echo "✅ Structure déjà OK"
    fi
fi

# Vérifier
echo ""
echo "🔍 Vérification..."
if [ -d "fruits-360/Training" ]; then
    NUM_CLASSES=$(ls -l fruits-360/Training | grep ^d | wc -l | tr -d ' ')
    echo "✅ Dataset installé: $NUM_CLASSES classes"
else
    echo "❌ Erreur: fruits-360/Training non trouvé"
    exit 1
fi

echo ""
echo "======================================"
echo "🎉 INSTALLATION TERMINÉE!"
echo "======================================"
echo ""
echo "📊 Dataset Fruits-360 prêt:"
echo "   - Emplacement: ml_model/dataset/fruits-360/"
echo "   - Classes: $NUM_CLASSES fruits/légumes"
echo "   - Images: 90,000+"
echo ""
echo "🚀 Prochaines étapes:"
echo "   1. Retournez au dossier ml_model: cd .."
echo "   2. Vérifiez l'installation: python3 check_setup.py"
echo "   3. Lancez l'entraînement: python3 train_real_model.py"
echo ""
echo "⏱️  Durée d'entraînement estimée:"
echo "   - CPU: 2-4 heures"
echo "   - GPU: 30-60 minutes"
echo ""
