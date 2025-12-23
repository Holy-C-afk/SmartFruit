#!/usr/bin/env python3
"""
Script de vérification avant l'entraînement
Vérifie que tout est prêt pour entraîner le modèle
"""

import os
import sys

def check_python():
    """Vérifier la version de Python"""
    version = sys.version_info
    print(f"🐍 Python: {version.major}.{version.minor}.{version.micro}")
    
    if version.major < 3 or (version.major == 3 and version.minor < 8):
        print("  ❌ Python 3.8+ requis")
        return False
    
    print("  ✅ Version OK")
    return True

def check_tensorflow():
    """Vérifier TensorFlow"""
    try:
        import tensorflow as tf
        print(f"🔥 TensorFlow: {tf.__version__}")
        
        if not tf.__version__.startswith('2.15'):
            print(f"  ⚠️  Version recommandée: 2.15.0 (actuelle: {tf.__version__})")
            print(f"     Installez: pip3 install tensorflow==2.15.0")
            return True  # Avertissement seulement
        
        print("  ✅ Version OK")
        return True
    except ImportError:
        print("  ❌ TensorFlow non installé")
        print("     Installez: pip3 install tensorflow==2.15.0")
        return False

def check_packages():
    """Vérifier les packages requis"""
    packages = {
        'numpy': 'numpy',
        'pillow': 'PIL',
    }
    
    all_ok = True
    for name, import_name in packages.items():
        try:
            __import__(import_name)
            print(f"✓ {name}")
        except ImportError:
            print(f"❌ {name} non installé")
            print(f"   Installez: pip3 install {name}")
            all_ok = False
    
    return all_ok

def check_dataset():
    """Vérifier le dataset"""
    base_dir = "dataset/fruits-360"
    train_dir = os.path.join(base_dir, "Training")
    test_dir = os.path.join(base_dir, "Test")
    
    print(f"\n📁 Dataset:")
    
    if not os.path.exists(base_dir):
        print(f"  ❌ Dossier non trouvé: {base_dir}")
        print(f"\n  📥 Téléchargez le dataset Fruits-360:")
        print(f"     1. pip3 install kaggle")
        print(f"     2. Configurez ~/.kaggle/kaggle.json")
        print(f"     3. kaggle datasets download -d moltean/fruits")
        print(f"     4. unzip fruits.zip -d dataset/")
        return False
    
    if not os.path.exists(train_dir):
        print(f"  ❌ Dossier Training non trouvé: {train_dir}")
        return False
    
    # Compter les classes
    try:
        classes = [d for d in os.listdir(train_dir) 
                  if os.path.isdir(os.path.join(train_dir, d))]
        
        if len(classes) == 0:
            print(f"  ❌ Aucune classe trouvée dans {train_dir}")
            return False
        
        # Compter les images dans les 5 premières classes
        sample_classes = classes[:5]
        total_images = 0
        
        for cls in sample_classes:
            cls_path = os.path.join(train_dir, cls)
            images = [f for f in os.listdir(cls_path) 
                     if f.lower().endswith(('.jpg', '.jpeg', '.png'))]
            total_images += len(images)
            print(f"  ✓ {cls}: {len(images)} images")
        
        print(f"\n  ✅ {len(classes)} classes trouvées")
        print(f"  ✅ Dataset OK pour l'entraînement")
        
        if os.path.exists(test_dir):
            test_classes = os.listdir(test_dir)
            print(f"  ✅ Dataset de test: {len(test_classes)} classes")
        
        return True
        
    except Exception as e:
        print(f"  ❌ Erreur lors de la lecture: {e}")
        return False

def check_disk_space():
    """Vérifier l'espace disque"""
    import shutil
    
    stat = shutil.disk_usage(".")
    free_gb = stat.free / (1024**3)
    
    print(f"\n💾 Espace disque:")
    print(f"  Libre: {free_gb:.1f} GB")
    
    if free_gb < 5:
        print(f"  ⚠️  Espace faible (recommandé: 5GB+)")
        return True  # Avertissement seulement
    
    print(f"  ✅ Espace suffisant")
    return True

def main():
    """Vérification complète"""
    print("🔍 VÉRIFICATION DE L'ENVIRONNEMENT D'ENTRAÎNEMENT")
    print("=" * 60)
    
    checks = []
    
    # Vérifications obligatoires
    print("\n📋 Prérequis:")
    checks.append(("Python", check_python()))
    checks.append(("TensorFlow", check_tensorflow()))
    
    print("\n📦 Packages:")
    checks.append(("Packages", check_packages()))
    
    checks.append(("Dataset", check_dataset()))
    checks.append(("Espace disque", check_disk_space()))
    
    # Résumé
    print("\n" + "=" * 60)
    print("📊 RÉSUMÉ:")
    print("=" * 60)
    
    all_passed = True
    for name, passed in checks:
        status = "✅" if passed else "❌"
        print(f"  {status} {name}")
        if not passed:
            all_passed = False
    
    print("\n" + "=" * 60)
    
    if all_passed:
        print("🎉 TOUT EST PRÊT!")
        print("\n🚀 Lancez l'entraînement:")
        print("   python3 train_real_model.py")
        return 0
    else:
        print("⚠️  VÉRIFICATIONS ÉCHOUÉES")
        print("\nCorrigez les erreurs ci-dessus avant de continuer.")
        print("\nBesoin d'aide? Consultez: README_TRAINING.md")
        return 1

if __name__ == "__main__":
    exit(main())
