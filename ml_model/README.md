# 🍎 SmartFruit - Entraînement du Modèle ML

## 📚 Documentation Disponible

| Fichier                | Description                | Quand l'utiliser            |
| ---------------------- | -------------------------- | --------------------------- |
| **QUICKSTART.md**      | Guide de démarrage rapide  | ⭐ Commencez par ici!       |
| **README_TRAINING.md** | Documentation complète     | Pour les détails avancés    |
| `check_setup.py`       | Vérification environnement | Avant de commencer          |
| `install_dataset.sh`   | Installation automatique   | Pour télécharger le dataset |
| `train_real_model.py`  | Script d'entraînement      | Pour entraîner le modèle    |

## 🚀 Démarrage Express (3 commandes)

```bash
# 1. Vérifier l'environnement
python3 check_setup.py

# 2. Télécharger le dataset (après config Kaggle)
./install_dataset.sh

# 3. Lancer l'entraînement
python3 train_real_model.py
```

## 📖 Guides par Scénario

### Je débute avec l'entraînement ML

→ Lisez **QUICKSTART.md** (10 min de lecture)

### J'ai des problèmes techniques

→ Consultez **README_TRAINING.md** section "Dépannage"

### Je veux optimiser les performances

→ Lisez **README_TRAINING.md** section "Améliorer les Performances"

### Je veux comprendre le code

→ Ouvrez `train_real_model.py` (bien commenté)

## 🎯 État Actuel

```
✅ Python 3.10.4
✅ TensorFlow 2.15.0
✅ Scripts prêts
❌ Dataset manquant (2GB à télécharger)
```

## 📥 Prochaine Étape

1. **Configurer Kaggle API** (5 min)

   - https://www.kaggle.com/settings/account
   - Télécharger `kaggle.json`
   - Placer dans `~/.kaggle/`

2. **Télécharger le dataset** (10 min)

   ```bash
   ./install_dataset.sh
   ```

3. **Lancer l'entraînement** (2-4h)
   ```bash
   python3 train_real_model.py
   ```

## ❓ Questions Fréquentes

**Q: Combien de temps prend l'entraînement?**
A: 2-4 heures sur CPU, 30-60 min sur GPU

**Q: Puis-je arrêter et reprendre?**
A: Non, mais le meilleur modèle est sauvegardé à chaque amélioration

**Q: Quelle précision attendre?**
A: 85-95% avec le dataset Fruits-360 complet

**Q: Puis-je utiliser mon propre dataset?**
A: Oui! Suivez la structure indiquée dans README_TRAINING.md

**Q: Et si j'ai des erreurs?**
A: Consultez la section "Dépannage" dans README_TRAINING.md

## 🆘 Besoin d'Aide?

1. Lancez `python3 check_setup.py` pour diagnostiquer
2. Lisez QUICKSTART.md (guide simple)
3. Consultez README_TRAINING.md (guide complet)
4. Vérifiez les messages d'erreur détaillés

## 🎉 Résultat Final

Après l'entraînement, votre app aura:

- ✅ 85-95% de précision (vs 10% actuellement)
- ✅ Reconnaissance fiable des fruits
- ✅ Prédictions cohérentes
- ✅ Fonctionnement hors ligne

**Prêt? Commencez par:**

```bash
python3 check_setup.py
```
