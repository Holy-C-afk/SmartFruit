#!/usr/bin/env python3
"""
Script pour télécharger le dataset Fruits-360 complet (131 classes)
"""

import os
import subprocess
import sys
import zipfile
import shutil

DATASET_DIR = os.path.dirname(os.path.abspath(__file__))
OUTPUT_DIR = os.path.join(DATASET_DIR, "dataset", "fruits-360-full")

def check_kaggle():
    """Vérifie si l'API Kaggle est installée et configurée"""
    try:
        import kaggle
        return True
    except ImportError:
        print("❌ Le package kaggle n'est pas installé.")
        print("   Installation: pip install kaggle")
        return False
    except Exception as e:
        print(f"❌ Erreur Kaggle: {e}")
        print("\n📝 Pour configurer Kaggle:")
        print("   1. Créez un compte sur https://www.kaggle.com")
        print("   2. Allez dans Account > API > Create New API Token")
        print("   3. Placez le fichier kaggle.json dans ~/.kaggle/")
        print("   4. chmod 600 ~/.kaggle/kaggle.json")
        return False

def download_via_kaggle():
    """Télécharge via l'API Kaggle"""
    print("\n📥 Téléchargement du dataset Fruits-360 complet via Kaggle...")
    
    try:
        from kaggle.api.kaggle_api_extended import KaggleApi
        api = KaggleApi()
        api.authenticate()
        
        # Créer le dossier de destination
        os.makedirs(OUTPUT_DIR, exist_ok=True)
        
        # Télécharger le dataset
        print("   Téléchargement en cours (environ 800 MB)...")
        api.dataset_download_files(
            'moltean/fruits',
            path=OUTPUT_DIR,
            unzip=True
        )
        
        print("✅ Téléchargement terminé!")
        return True
        
    except Exception as e:
        print(f"❌ Erreur: {e}")
        return False

def download_via_wget():
    """Télécharge via wget (alternative si pas de Kaggle)"""
    print("\n📥 Téléchargement alternatif...")
    print("   Le dataset Fruits-360 est disponible sur:")
    print("   https://www.kaggle.com/datasets/moltean/fruits")
    print("\n   Options:")
    print("   1. Téléchargez manuellement depuis Kaggle")
    print("   2. Ou utilisez le dataset partiel déjà présent")
    
    # Vérifier si fruits.zip existe déjà
    zip_path = os.path.join(DATASET_DIR, "dataset", "fruits.zip")
    if os.path.exists(zip_path):
        print(f"\n📦 Fichier fruits.zip trouvé ({os.path.getsize(zip_path) / 1e9:.1f} GB)")
        response = input("   Voulez-vous l'extraire? (o/n): ").lower()
        if response == 'o':
            return extract_existing_zip(zip_path)
    
    return False

def extract_existing_zip(zip_path):
    """Extrait le fichier zip existant"""
    print(f"\n📦 Extraction de {zip_path}...")
    
    try:
        os.makedirs(OUTPUT_DIR, exist_ok=True)
        
        with zipfile.ZipFile(zip_path, 'r') as zip_ref:
            total = len(zip_ref.namelist())
            for i, file in enumerate(zip_ref.namelist()):
                zip_ref.extract(file, OUTPUT_DIR)
                if i % 1000 == 0:
                    print(f"   Extraction: {i}/{total} fichiers...")
        
        print("✅ Extraction terminée!")
        return True
        
    except Exception as e:
        print(f"❌ Erreur extraction: {e}")
        return False

def count_classes():
    """Compte le nombre de classes après téléchargement"""
    train_dir = None
    
    # Chercher le dossier Training
    for root, dirs, files in os.walk(OUTPUT_DIR):
        if 'Training' in dirs:
            train_dir = os.path.join(root, 'Training')
            break
    
    if train_dir and os.path.exists(train_dir):
        classes = [d for d in os.listdir(train_dir) if os.path.isdir(os.path.join(train_dir, d))]
        print(f"\n📊 Dataset téléchargé:")
        print(f"   - Nombre de classes: {len(classes)}")
        print(f"   - Emplacement: {train_dir}")
        
        # Compter les images
        total_images = 0
        for cls in classes:
            cls_path = os.path.join(train_dir, cls)
            images = [f for f in os.listdir(cls_path) if f.endswith(('.jpg', '.png', '.jpeg'))]
            total_images += len(images)
        
        print(f"   - Total images d'entraînement: {total_images:,}")
        return len(classes)
    
    return 0

def main():
    print("=" * 60)
    print("   🍎 Téléchargement du Dataset Fruits-360 Complet")
    print("=" * 60)
    
    # Option 1: Via Kaggle API
    if check_kaggle():
        if download_via_kaggle():
            count_classes()
            print("\n✅ Dataset prêt pour l'entraînement!")
            print("   Utilisez: python train_real_model.py")
            return
    
    # Option 2: Extraction du zip existant ou téléchargement manuel
    if download_via_wget():
        count_classes()
        print("\n✅ Dataset prêt pour l'entraînement!")
        print("   Utilisez: python train_real_model.py")
        return
    
    print("\n" + "=" * 60)
    print("📝 Instructions manuelles:")
    print("=" * 60)
    print("1. Allez sur: https://www.kaggle.com/datasets/moltean/fruits")
    print("2. Cliquez sur 'Download' (nécessite un compte Kaggle)")
    print("3. Extrayez le fichier dans: ml_model/dataset/fruits-360-full/")
    print("4. La structure doit être:")
    print("   ml_model/dataset/fruits-360-full/fruits-360/Training/")
    print("   ml_model/dataset/fruits-360-full/fruits-360/Test/")

if __name__ == "__main__":
    main()
