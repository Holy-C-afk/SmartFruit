import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smartfruit/services/tflite_service.dart';
import 'package:smartfruit/screens/voice_assistant_screen.dart';

class FruitClassifierScreen extends StatefulWidget {
  const FruitClassifierScreen({super.key});

  @override
  State<FruitClassifierScreen> createState() => _FruitClassifierScreenState();
}

class _FruitClassifierScreenState extends State<FruitClassifierScreen> {
  final ImagePicker _picker = ImagePicker();
  final TFLiteService _tfliteService = TFLiteService();

  File? _imageFile;
  List<ClassificationResult>? _results;
  bool _isClassifying = false;
  bool _isLoadingInfo = false;
  String? _fruitInfo;

  @override
  void initState() {
    super.initState();
    _initializeTFLite();
  }

  Future<void> _initializeTFLite() async {
    try {
      print('🔄 Initialisation TFLite...');
      await _tfliteService.initialize();
      
      // Valider le modèle
      final validation = await _tfliteService.validateModel();
      if (validation.containsKey('error')) {
        throw Exception(validation['error']);
      }
      
      print('✅ TFLite initialisé avec succès');
    } catch (e) {
      print('❌ Erreur d\'initialisation TFLite: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur initialisation modèle: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _imageFile = File(image.path);
          _results = null;
          _fruitInfo = null;
        });
        await _classifyImage();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
      }
    }
  }

  Future<void> _classifyImage() async {
    if (_imageFile == null) return;

    setState(() => _isClassifying = true);

    try {
      print('🔄 Début de la classification...');
      final results = await _tfliteService.classifyImage(_imageFile!);
      
      setState(() {
        _results = results;
        _isClassifying = false;
      });

      // Charger automatiquement les infos du fruit le mieux classé
      if (results.isNotEmpty && results.first.confidence > 0.1) {
        print('🏆 Meilleure prédiction: ${results.first.label} (${(results.first.confidence * 100).toStringAsFixed(1)}%)');
        _loadFruitInfo(results.first.label);
      } else {
        print('⚠️ Aucune prédiction fiable (confidence < 10%)');
      }
      
    } catch (e) {
      print('❌ Erreur de classification: $e');
      setState(() => _isClassifying = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Erreur de classification:', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('$e'),
                SizedBox(height: 8),
                Text('Suggestions:'),
                Text('• Vérifiez que l\'image est claire'),
                Text('• Essayez avec une autre photo'),
                Text('• Redémarrez l\'application'),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 10),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // Base de données des fruits/légumes (227 classes supportées)
  static const Map<String, Map<String, dynamic>> _fruitData = {
    'apple': {
      'name': 'Pomme',
      'emoji': '🍎',
      'calories': '52 kcal/100g',
      'vitamines': 'Vitamine C, K, B6',
      'bienfaits': 'Riche en fibres et antioxydants.',
    },
    'apricot': {
      'name': 'Abricot',
      'emoji': '🍑',
      'calories': '48 kcal/100g',
      'vitamines': 'Vitamine A, C',
      'bienfaits': 'Bon pour la peau et les yeux.',
    },
    'avocado': {
      'name': 'Avocat',
      'emoji': '🥑',
      'calories': '160 kcal/100g',
      'vitamines': 'Vitamine K, E, B6',
      'bienfaits': 'Riche en graisses saines.',
    },
    'banana': {
      'name': 'Banane',
      'emoji': '🍌',
      'calories': '89 kcal/100g',
      'vitamines': 'Vitamine B6, C, Potassium',
      'bienfaits': 'Excellente source d\'énergie.',
    },
    'beans': {
      'name': 'Haricots',
      'emoji': '🫘',
      'calories': '31 kcal/100g',
      'vitamines': 'Vitamine C, K',
      'bienfaits': 'Riche en fibres et protéines.',
    },
    'beetroot': {
      'name': 'Betterave',
      'emoji': '🥬',
      'calories': '43 kcal/100g',
      'vitamines': 'Vitamine C, Folate',
      'bienfaits': 'Améliore la circulation sanguine.',
    },
    'blackberrie': {
      'name': 'Mûre',
      'emoji': '🫐',
      'calories': '43 kcal/100g',
      'vitamines': 'Vitamine C, K',
      'bienfaits': 'Antioxydants puissants.',
    },
    'blueberry': {
      'name': 'Myrtille',
      'emoji': '🫐',
      'calories': '57 kcal/100g',
      'vitamines': 'Vitamine C, K',
      'bienfaits': 'Améliore la mémoire.',
    },
    'cabbage': {
      'name': 'Chou',
      'emoji': '🥬',
      'calories': '25 kcal/100g',
      'vitamines': 'Vitamine C, K',
      'bienfaits': 'Détoxifiant naturel.',
    },
    'cantaloupe': {
      'name': 'Cantaloup',
      'emoji': '🍈',
      'calories': '34 kcal/100g',
      'vitamines': 'Vitamine A, C',
      'bienfaits': 'Très hydratant.',
    },
    'carambula': {
      'name': 'Carambole',
      'emoji': '⭐',
      'calories': '31 kcal/100g',
      'vitamines': 'Vitamine C',
      'bienfaits': 'Faible en calories.',
    },
    'carrot': {
      'name': 'Carotte',
      'emoji': '🥕',
      'calories': '41 kcal/100g',
      'vitamines': 'Vitamine A, K',
      'bienfaits': 'Bonne pour la vue.',
    },
    'cauliflower': {
      'name': 'Chou-fleur',
      'emoji': '🥦',
      'calories': '25 kcal/100g',
      'vitamines': 'Vitamine C, K',
      'bienfaits': 'Riche en fibres.',
    },
    'cherry': {
      'name': 'Cerise',
      'emoji': '🍒',
      'calories': '50 kcal/100g',
      'vitamines': 'Vitamine C, A',
      'bienfaits': 'Anti-inflammatoire naturel.',
    },
    'chestnut': {
      'name': 'Châtaigne',
      'emoji': '🌰',
      'calories': '131 kcal/100g',
      'vitamines': 'Vitamine C, B6',
      'bienfaits': 'Source d\'énergie durable.',
    },
    'clementine': {
      'name': 'Clémentine',
      'emoji': '🍊',
      'calories': '47 kcal/100g',
      'vitamines': 'Vitamine C',
      'bienfaits': 'Renforce l\'immunité.',
    },
    'coconut': {
      'name': 'Noix de coco',
      'emoji': '🥥',
      'calories': '354 kcal/100g',
      'vitamines': 'Fer, Manganèse',
      'bienfaits': 'Hydratant naturel.',
    },
    'courgette': {
      'name': 'Courgette',
      'emoji': '🥒',
      'calories': '17 kcal/100g',
      'vitamines': 'Vitamine C, K',
      'bienfaits': 'Très faible en calories.',
    },
    'cucumber': {
      'name': 'Concombre',
      'emoji': '🥒',
      'calories': '16 kcal/100g',
      'vitamines': 'Vitamine K',
      'bienfaits': 'Excellent hydratant.',
    },
    'dates': {
      'name': 'Dattes',
      'emoji': '🌴',
      'calories': '282 kcal/100g',
      'vitamines': 'Potassium, Magnésium',
      'bienfaits': 'Énergie rapide.',
    },
    'eggplant': {
      'name': 'Aubergine',
      'emoji': '🍆',
      'calories': '25 kcal/100g',
      'vitamines': 'Vitamine B6, K',
      'bienfaits': 'Antioxydants.',
    },
    'fig': {
      'name': 'Figue',
      'emoji': '🍇',
      'calories': '74 kcal/100g',
      'vitamines': 'Calcium, Potassium',
      'bienfaits': 'Favorise la digestion.',
    },
    'ginger': {
      'name': 'Gingembre',
      'emoji': '🫚',
      'calories': '80 kcal/100g',
      'vitamines': 'Vitamine B6',
      'bienfaits': 'Anti-nauséeux.',
    },
    'grape': {
      'name': 'Raisin',
      'emoji': '🍇',
      'calories': '69 kcal/100g',
      'vitamines': 'Vitamine C, K',
      'bienfaits': 'Bon pour le cœur.',
    },
    'grapefruit': {
      'name': 'Pamplemousse',
      'emoji': '🍊',
      'calories': '42 kcal/100g',
      'vitamines': 'Vitamine C, A',
      'bienfaits': 'Aide à la perte de poids.',
    },
    'guava': {
      'name': 'Goyave',
      'emoji': '🍈',
      'calories': '68 kcal/100g',
      'vitamines': 'Vitamine C, A',
      'bienfaits': 'Très riche en vitamine C.',
    },
    'hazelnut': {
      'name': 'Noisette',
      'emoji': '🌰',
      'calories': '628 kcal/100g',
      'vitamines': 'Vitamine E',
      'bienfaits': 'Bon pour le cerveau.',
    },
    'kiwi': {
      'name': 'Kiwi',
      'emoji': '🥝',
      'calories': '61 kcal/100g',
      'vitamines': 'Vitamine C, K, E',
      'bienfaits': 'Renforce le système immunitaire.',
    },
    'lemon': {
      'name': 'Citron',
      'emoji': '🍋',
      'calories': '29 kcal/100g',
      'vitamines': 'Vitamine C',
      'bienfaits': 'Détoxifiant naturel.',
    },
    'lime': {
      'name': 'Citron vert',
      'emoji': '🍋',
      'calories': '30 kcal/100g',
      'vitamines': 'Vitamine C',
      'bienfaits': 'Antioxydant.',
    },
    'lychee': {
      'name': 'Litchi',
      'emoji': '🍇',
      'calories': '66 kcal/100g',
      'vitamines': 'Vitamine C',
      'bienfaits': 'Rafraîchissant.',
    },
    'mandarine': {
      'name': 'Mandarine',
      'emoji': '🍊',
      'calories': '53 kcal/100g',
      'vitamines': 'Vitamine C, A',
      'bienfaits': 'Boost immunitaire.',
    },
    'mango': {
      'name': 'Mangue',
      'emoji': '🥭',
      'calories': '60 kcal/100g',
      'vitamines': 'Vitamine A, C',
      'bienfaits': 'Excellente pour la peau.',
    },
    'melon': {
      'name': 'Melon',
      'emoji': '🍈',
      'calories': '34 kcal/100g',
      'vitamines': 'Vitamine A, C',
      'bienfaits': 'Hydratant.',
    },
    'mulberry': {
      'name': 'Mûre blanche',
      'emoji': '🫐',
      'calories': '43 kcal/100g',
      'vitamines': 'Vitamine C, Fer',
      'bienfaits': 'Antioxydants.',
    },
    'nectarine': {
      'name': 'Nectarine',
      'emoji': '🍑',
      'calories': '44 kcal/100g',
      'vitamines': 'Vitamine C, A',
      'bienfaits': 'Bonne pour la peau.',
    },
    'onion': {
      'name': 'Oignon',
      'emoji': '🧅',
      'calories': '40 kcal/100g',
      'vitamines': 'Vitamine C, B6',
      'bienfaits': 'Antibactérien naturel.',
    },
    'orange': {
      'name': 'Orange',
      'emoji': '🍊',
      'calories': '47 kcal/100g',
      'vitamines': 'Vitamine C',
      'bienfaits': 'Renforce l\'immunité.',
    },
    'papaya': {
      'name': 'Papaye',
      'emoji': '🍈',
      'calories': '43 kcal/100g',
      'vitamines': 'Vitamine C, A',
      'bienfaits': 'Aide à la digestion.',
    },
    'passion': {
      'name': 'Fruit de la passion',
      'emoji': '🍇',
      'calories': '97 kcal/100g',
      'vitamines': 'Vitamine C, A',
      'bienfaits': 'Riche en fibres.',
    },
    'peach': {
      'name': 'Pêche',
      'emoji': '🍑',
      'calories': '39 kcal/100g',
      'vitamines': 'Vitamine C, A',
      'bienfaits': 'Hydratante.',
    },
    'pear': {
      'name': 'Poire',
      'emoji': '🍐',
      'calories': '57 kcal/100g',
      'vitamines': 'Vitamine C, K',
      'bienfaits': 'Riche en fibres.',
    },
    'pepper': {
      'name': 'Poivron',
      'emoji': '🌶️',
      'calories': '31 kcal/100g',
      'vitamines': 'Vitamine C, A',
      'bienfaits': 'Antioxydants.',
    },
    'physalis': {
      'name': 'Physalis',
      'emoji': '🍇',
      'calories': '53 kcal/100g',
      'vitamines': 'Vitamine C, A',
      'bienfaits': 'Anti-inflammatoire.',
    },
    'pineapple': {
      'name': 'Ananas',
      'emoji': '🍍',
      'calories': '50 kcal/100g',
      'vitamines': 'Vitamine C, Manganèse',
      'bienfaits': 'Aide à la digestion.',
    },
    'pitahaya': {
      'name': 'Pitaya',
      'emoji': '🐉',
      'calories': '50 kcal/100g',
      'vitamines': 'Vitamine C',
      'bienfaits': 'Antioxydants.',
    },
    'plum': {
      'name': 'Prune',
      'emoji': '🍑',
      'calories': '46 kcal/100g',
      'vitamines': 'Vitamine C, K',
      'bienfaits': 'Favorise la digestion.',
    },
    'pomegranate': {
      'name': 'Grenade',
      'emoji': '🍎',
      'calories': '83 kcal/100g',
      'vitamines': 'Vitamine C, K',
      'bienfaits': 'Super antioxydant.',
    },
    'pomelo': {
      'name': 'Pomélo',
      'emoji': '🍊',
      'calories': '38 kcal/100g',
      'vitamines': 'Vitamine C',
      'bienfaits': 'Aide au métabolisme.',
    },
    'potato': {
      'name': 'Pomme de terre',
      'emoji': '🥔',
      'calories': '77 kcal/100g',
      'vitamines': 'Vitamine C, B6',
      'bienfaits': 'Source d\'énergie.',
    },
    'quince': {
      'name': 'Coing',
      'emoji': '🍐',
      'calories': '57 kcal/100g',
      'vitamines': 'Vitamine C',
      'bienfaits': 'Aide à la digestion.',
    },
    'rambutan': {
      'name': 'Ramboutan',
      'emoji': '🍇',
      'calories': '82 kcal/100g',
      'vitamines': 'Vitamine C',
      'bienfaits': 'Rafraîchissant.',
    },
    'raspberry': {
      'name': 'Framboise',
      'emoji': '🍓',
      'calories': '52 kcal/100g',
      'vitamines': 'Vitamine C, Manganèse',
      'bienfaits': 'Antioxydants puissants.',
    },
    'redcurrant': {
      'name': 'Groseille',
      'emoji': '🍇',
      'calories': '56 kcal/100g',
      'vitamines': 'Vitamine C',
      'bienfaits': 'Renforce l\'immunité.',
    },
    'salak': {
      'name': 'Salak',
      'emoji': '🍇',
      'calories': '82 kcal/100g',
      'vitamines': 'Vitamine C',
      'bienfaits': 'Énergie rapide.',
    },
    'strawberry': {
      'name': 'Fraise',
      'emoji': '🍓',
      'calories': '32 kcal/100g',
      'vitamines': 'Vitamine C, Manganèse',
      'bienfaits': 'Antioxydants pour la peau.',
    },
    'tamarillo': {
      'name': 'Tamarillo',
      'emoji': '🍅',
      'calories': '31 kcal/100g',
      'vitamines': 'Vitamine C, A',
      'bienfaits': 'Faible en calories.',
    },
    'tangelo': {
      'name': 'Tangelo',
      'emoji': '🍊',
      'calories': '47 kcal/100g',
      'vitamines': 'Vitamine C',
      'bienfaits': 'Hybride délicieux.',
    },
    'tomato': {
      'name': 'Tomate',
      'emoji': '🍅',
      'calories': '18 kcal/100g',
      'vitamines': 'Vitamine C, Lycopène',
      'bienfaits': 'Antioxydant puissant.',
    },
    'walnut': {
      'name': 'Noix',
      'emoji': '🌰',
      'calories': '654 kcal/100g',
      'vitamines': 'Omega-3, Vitamine E',
      'bienfaits': 'Excellent pour le cerveau.',
    },
    'watermelon': {
      'name': 'Pastèque',
      'emoji': '🍉',
      'calories': '30 kcal/100g',
      'vitamines': 'Vitamine A, C',
      'bienfaits': 'Très hydratante (92% eau).',
    },
    'zucchini': {
      'name': 'Courgette',
      'emoji': '🥒',
      'calories': '17 kcal/100g',
      'vitamines': 'Vitamine C, K',
      'bienfaits': 'Très faible en calories.',
    },
  };

  String _getFruitKey(String label) {
    // Convertir "apple golden 1" en "apple", "banana 1" en "banana", etc.
    final lowerLabel = label.toLowerCase();
    for (final key in _fruitData.keys) {
      if (lowerLabel.contains(key)) {
        return key;
      }
    }
    return lowerLabel.split(' ').first;
  }

  void _loadFruitInfo(String fruitName) {
    final fruitKey = _getFruitKey(fruitName);
    final data = _fruitData[fruitKey];

    if (data != null) {
      final emoji = data['emoji'] ?? '🍎';
      setState(() {
        _fruitInfo =
            '''
$emoji ${data['name']}

📊 Calories: ${data['calories']}
💊 Vitamines: ${data['vitamines']}
✨ Bienfaits: ${data['bienfaits']}
''';
        _isLoadingInfo = false;
      });
    } else {
      // Afficher le nom nettoyé même si pas dans la base
      final cleanName = fruitName.replaceAll(RegExp(r'\s*\d+$'), '').trim();
      setState(() {
        _fruitInfo = '📌 Détecté: $cleanName';
        _isLoadingInfo = false;
      });
    }
  }

  @override
  void dispose() {
    _tfliteService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Classifier un fruit')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Zone d'affichage de l'image
              Container(
                height: 300,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: _imageFile != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(_imageFile!, fit: BoxFit.cover),
                      )
                    : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.image_outlined,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Sélectionnez une image',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 24),

              // Boutons de sélection
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Caméra'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Galerie'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Résultats de classification
              if (_isClassifying)
                const Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Classification en cours...'),
                    ],
                  ),
                )
              else if (_results != null && _results!.isNotEmpty)
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Résultats',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        ..._results!.map(
                          (result) => Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      result.label.toUpperCase(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      '${(result.confidence * 100).toStringAsFixed(1)}%',
                                      style: TextStyle(
                                        color: Colors.green[700],
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                LinearProgressIndicator(
                                  value: result.confidence,
                                  backgroundColor: Colors.grey[300],
                                  minHeight: 8,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Informations sur le fruit
              if (_isLoadingInfo)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                )
              else if (_fruitInfo != null)
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline, color: Colors.blue[700]),
                            const SizedBox(width: 8),
                            Text(
                              'Informations',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _fruitInfo!,
                          style: const TextStyle(fontSize: 14, height: 1.5),
                        ),
                        const SizedBox(height: 16),
                        // Bouton pour poser des questions à l'assistant
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _openVoiceAssistant(),
                            icon: const Icon(Icons.mic),
                            label: const Text('Poser une question'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _openVoiceAssistant() {
    final String? fruitName = _results?.isNotEmpty == true
        ? _results!.first.label
        : null;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VoiceAssistantScreen(lastScannedFruit: fruitName),
      ),
    );
  }
}
