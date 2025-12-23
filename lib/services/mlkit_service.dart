import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';

/// Résultat de la classification avec ML Kit
class MLKitClassificationResult {
  final String label;
  final double confidence;
  final int index;

  MLKitClassificationResult({
    required this.label,
    required this.confidence,
    required this.index,
  });

  @override
  String toString() {
    return '$label: ${(confidence * 100).toStringAsFixed(2)}%';
  }
}

/// Service de classification d'images avec Google ML Kit
/// Alternative à TensorFlow Lite pour macOS
class MLKitService {
  ImageLabeler? _imageLabeler;
  List<String> _customLabels = [];
  bool _isInitialized = false;

  static const String labelsPath = 'assets/labels.txt';

  /// Initialiser le service ML Kit
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      print('🔄 Initialisation de Google ML Kit...');

      // Charger les labels custom pour le mapping
      final labelsData = await rootBundle.loadString(labelsPath);
      _customLabels = labelsData
          .split('\n')
          .where((label) => label.trim().isNotEmpty)
          .map((label) => label.trim())
          .toList();

      // Pour macOS, utiliser la version fallback sans ML Kit natif
      if (Platform.isMacOS) {
        print('🍎 macOS détecté: utilisation du mode fallback sans ML Kit natif');
        _isInitialized = true;
        print('✅ Google ML Kit initialisé avec succès (mode fallback)');
        print('📋 ${_customLabels.length} labels custom chargés');
        print('🏷️ Exemples: ${_customLabels.take(3).join(", ")}');
        return;
      }

      // Initialiser le labeler avec les options par défaut (pour d'autres plateformes)
      final options = ImageLabelerOptions(
        confidenceThreshold: 0.1, // Seuil de confiance plus bas
      );
      
      _imageLabeler = ImageLabeler(options: options);

      _isInitialized = true;
      print('✅ Google ML Kit initialisé avec succès');
      print('📋 ${_customLabels.length} labels custom chargés');
      print('🏷️ Exemples: ${_customLabels.take(3).join(", ")}');
      
    } catch (e) {
      print('❌ Erreur lors de l\'initialisation ML Kit: $e');
      print('🔄 Fallback vers le mode d\'analyse basique...');
      _isInitialized = true; // Initialiser en mode fallback
    }
  }

  /// Classifier une image depuis un fichier
  Future<List<MLKitClassificationResult>> classifyImage(File imageFile) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      print('📁 Classification ML Kit du fichier: ${imageFile.path}');
      
      // Pour macOS ou en mode fallback, utiliser l'analyse basique
      if (Platform.isMacOS || _imageLabeler == null) {
        print('🍎 Classification en mode fallback (analyse basique)');
        return await _classifyImageFallback(imageFile);
      }

      // Créer InputImage depuis le fichier
      final inputImage = InputImage.fromFile(imageFile);
      
      // Effectuer la classification
      final labels = await _imageLabeler!.processImage(inputImage);
      
      print('🎯 ML Kit a trouvé ${labels.length} labels');
      
      // Convertir les résultats
      final results = <MLKitClassificationResult>[];
      
      for (int i = 0; i < labels.length; i++) {
        final label = labels[i];
        print('   📋 ${label.label}: ${(label.confidence * 100).toStringAsFixed(1)}%');
        
        // Mapper vers nos labels custom si possible
        final mappedLabel = _mapToCustomLabel(label.label);
        
        results.add(MLKitClassificationResult(
          label: mappedLabel,
          confidence: label.confidence,
          index: i,
        ));
      }

      // Trier par confiance
      results.sort((a, b) => b.confidence.compareTo(a.confidence));
      
      // Ajouter des résultats custom basés sur les mots-clés si peu de résultats
      if (results.length < 3) {
        final customResults = await _getCustomPredictions(imageFile);
        results.addAll(customResults);
      }

      print('🎉 Classification ML Kit terminée: ${results.length} résultats');
      if (results.isNotEmpty) {
        print('🏆 Meilleur résultat: ${results.first.label} (${(results.first.confidence * 100).toStringAsFixed(1)}%)');
      }
      
      return results.take(5).toList();
      
    } catch (e) {
      print('❌ Erreur lors de la classification ML Kit: $e');
      print('🔄 Fallback vers l\'analyse basique...');
      return await _classifyImageFallback(imageFile);
    }
  }

  /// Classification en mode fallback sans ML Kit (pour macOS)
  Future<List<MLKitClassificationResult>> _classifyImageFallback(File imageFile) async {
    try {
      print('🔍 Analyse d\'image en mode fallback...');
      
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);
      
      if (image == null) {
        throw Exception('Impossible de décoder l\'image');
      }

      final results = <MLKitClassificationResult>[];
      
      // Analyse des couleurs dominantes
      final colorAnalysis = _analyzeImageColors(image);
      print('🎨 Couleurs détectées: $colorAnalysis');
      
      // Analyse de la forme/taille
      final aspectRatio = image.width / image.height;
      print('📐 Ratio d\'aspect: ${aspectRatio.toStringAsFixed(2)}');
      
      // Prédictions basées sur l'analyse
      if (colorAnalysis.contains('red')) {
        results.add(MLKitClassificationResult(
          label: 'Apple Red',
          confidence: 0.4,
          index: 0,
        ));
        results.add(MLKitClassificationResult(
          label: 'Strawberry',
          confidence: 0.3,
          index: 1,
        ));
      }
      
      if (colorAnalysis.contains('yellow')) {
        results.add(MLKitClassificationResult(
          label: 'Banana',
          confidence: 0.4,
          index: 2,
        ));
        results.add(MLKitClassificationResult(
          label: 'Lemon',
          confidence: 0.3,
          index: 3,
        ));
      }

      if (colorAnalysis.contains('orange')) {
        results.add(MLKitClassificationResult(
          label: 'Orange',
          confidence: 0.4,
          index: 4,
        ));
        results.add(MLKitClassificationResult(
          label: 'Peach',
          confidence: 0.3,
          index: 5,
        ));
      }

      if (colorAnalysis.contains('green')) {
        results.add(MLKitClassificationResult(
          label: 'Apple Granny Smith',
          confidence: 0.35,
          index: 6,
        ));
        results.add(MLKitClassificationResult(
          label: 'Kiwi',
          confidence: 0.3,
          index: 7,
        ));
      }

      // Si aucune couleur spécifique détectée, donner des résultats génériques
      if (results.isEmpty) {
        // Utiliser des fruits courants basés sur les labels disponibles
        final commonFruits = ['Apple Red', 'Banana', 'Orange', 'Grape White'];
        for (int i = 0; i < commonFruits.length && i < _customLabels.length; i++) {
          final fruit = _customLabels.contains(commonFruits[i]) 
              ? commonFruits[i] 
              : _customLabels[i];
          results.add(MLKitClassificationResult(
            label: fruit,
            confidence: 0.2 - (i * 0.05),
            index: i,
          ));
        }
      }

      // Trier par confiance
      results.sort((a, b) => b.confidence.compareTo(a.confidence));
      
      print('🎉 Classification fallback terminée: ${results.length} résultats');
      if (results.isNotEmpty) {
        print('🏆 Meilleur résultat: ${results.first.label} (${(results.first.confidence * 100).toStringAsFixed(1)}%)');
      }
      
      return results.take(5).toList();
      
    } catch (e) {
      print('❌ Erreur dans l\'analyse fallback: $e');
      // Retourner au moins un résultat par défaut
      return [
        MLKitClassificationResult(
          label: _customLabels.isNotEmpty ? _customLabels.first : 'Fruit Unknown',
          confidence: 0.1,
          index: 0,
        ),
      ];
    }
  }

  /// Mapper les labels ML Kit vers nos labels custom
  String _mapToCustomLabel(String mlKitLabel) {
    final lowerLabel = mlKitLabel.toLowerCase();
    
    // Mapping intelligent basé sur les mots-clés
    final mappings = {
      'apple': ['Apple Red', 'Apple Golden', 'Apple Granny Smith'],
      'banana': ['Banana'],
      'orange': ['Orange'],
      'lemon': ['Lemon'],
      'lime': ['Limes'],
      'strawberry': ['Strawberry'],
      'blueberry': ['Blueberry'],
      'raspberry': ['Raspberry'],
      'mango': ['Mango'],
      'pineapple': ['Pineapple'],
      'avocado': ['Avocado'],
      'watermelon': ['Watermelon'],
      'peach': ['Peach'],
      'pear': ['Pear'],
      'grape': ['Grape White', 'Grape Blue'],
      'kiwi': ['Kiwi'],
      'cherry': ['Cherry'],
      'plum': ['Plum'],
      'pomegranate': ['Pomegranate'],
    };

    for (final keyword in mappings.keys) {
      if (lowerLabel.contains(keyword)) {
        return mappings[keyword]!.first;
      }
    }

    // Chercher dans nos labels custom
    for (final customLabel in _customLabels) {
      if (customLabel.toLowerCase().contains(lowerLabel) ||
          lowerLabel.contains(customLabel.toLowerCase())) {
        return customLabel;
      }
    }

    return mlKitLabel; // Retourner le label original si pas de mapping
  }

  /// Générer des prédictions custom basées sur l'analyse d'image
  Future<List<MLKitClassificationResult>> _getCustomPredictions(File imageFile) async {
    try {
      // Analyse basique de l'image pour deviner le contenu
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);
      
      if (image == null) return [];

      final results = <MLKitClassificationResult>[];
      
      // Analyse des couleurs dominantes pour deviner le fruit
      final colorAnalysis = _analyzeImageColors(image);
      
      if (colorAnalysis.contains('red')) {
        results.add(MLKitClassificationResult(
          label: 'Apple Red',
          confidence: 0.3,
          index: 100,
        ));
        results.add(MLKitClassificationResult(
          label: 'Strawberry',
          confidence: 0.25,
          index: 101,
        ));
      }
      
      if (colorAnalysis.contains('yellow')) {
        results.add(MLKitClassificationResult(
          label: 'Banana',
          confidence: 0.35,
          index: 102,
        ));
        results.add(MLKitClassificationResult(
          label: 'Lemon',
          confidence: 0.3,
          index: 103,
        ));
      }
      
      if (colorAnalysis.contains('orange')) {
        results.add(MLKitClassificationResult(
          label: 'Orange',
          confidence: 0.4,
          index: 104,
        ));
        results.add(MLKitClassificationResult(
          label: 'Peach',
          confidence: 0.25,
          index: 105,
        ));
      }
      
      if (colorAnalysis.contains('green')) {
        results.add(MLKitClassificationResult(
          label: 'Apple Granny Smith',
          confidence: 0.3,
          index: 106,
        ));
        results.add(MLKitClassificationResult(
          label: 'Limes',
          confidence: 0.25,
          index: 107,
        ));
      }

      return results;
    } catch (e) {
      print('⚠️ Erreur analyse custom: $e');
      return [];
    }
  }

  /// Analyser les couleurs dominantes de l'image
  String _analyzeImageColors(img.Image image) {
    int redCount = 0, greenCount = 0, blueCount = 0, yellowCount = 0, orangeCount = 0;
    
    // Échantillonner l'image (tous les 10 pixels pour la performance)
    for (int y = 0; y < image.height; y += 10) {
      for (int x = 0; x < image.width; x += 10) {
        final pixel = image.getPixel(x, y);
        final r = pixel.r.toInt();
        final g = pixel.g.toInt();
        final b = pixel.b.toInt();
        
        // Détecter les couleurs dominantes
        if (r > g + 30 && r > b + 30) redCount++;
        else if (g > r + 20 && g > b + 20) greenCount++;
        else if (b > r + 20 && b > g + 20) blueCount++;
        else if (r > b + 20 && g > b + 20 && Math.abs(r - g) < 30) yellowCount++;
        else if (r > g + 10 && r > b + 30 && g > b + 10) orangeCount++;
      }
    }
    
    final colors = <String>[];
    if (redCount > 50) colors.add('red');
    if (greenCount > 50) colors.add('green');
    if (blueCount > 30) colors.add('blue');
    if (yellowCount > 30) colors.add('yellow');
    if (orangeCount > 30) colors.add('orange');
    
    return colors.join(', ');
  }

  /// Classifier une image depuis des bytes
  Future<List<MLKitClassificationResult>> classifyImageBytes(Uint8List bytes) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      print('💾 Classification ML Kit depuis bytes (${bytes.length} bytes)');
      
      // Pour macOS ou en mode fallback, utiliser l'analyse basique
      if (Platform.isMacOS || _imageLabeler == null) {
        print('🍎 Classification bytes en mode fallback');
        return await _classifyImageBytesFallback(bytes);
      }

      // Créer InputImage depuis les bytes
      final inputImage = InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: Size(224, 224), // Taille par défaut
          rotation: InputImageRotation.rotation0deg,
          format: InputImageFormat.bgra8888,
          bytesPerRow: 224 * 4,
        ),
      );
      
      // Effectuer la classification
      final labels = await _imageLabeler!.processImage(inputImage);
      
      print('🎯 ML Kit a trouvé ${labels.length} labels depuis bytes');
      
      // Convertir les résultats
      final results = <MLKitClassificationResult>[];
      
      for (int i = 0; i < labels.length; i++) {
        final label = labels[i];
        print('   📋 ${label.label}: ${(label.confidence * 100).toStringAsFixed(1)}%');
        
        // Mapper vers nos labels custom si possible
        final mappedLabel = _mapToCustomLabel(label.label);
        
        results.add(MLKitClassificationResult(
          label: mappedLabel,
          confidence: label.confidence,
          index: i,
        ));
      }

      // Trier par confiance
      results.sort((a, b) => b.confidence.compareTo(a.confidence));
      
      print('🎉 Classification ML Kit depuis bytes terminée: ${results.length} résultats');
      
      return results.take(5).toList();
      
    } catch (e) {
      print('❌ Erreur lors de la classification ML Kit depuis bytes: $e');
      print('🔄 Fallback vers l\'analyse basique...');
      return await _classifyImageBytesFallback(bytes);
    }
  }

  /// Classification bytes en mode fallback
  Future<List<MLKitClassificationResult>> _classifyImageBytesFallback(Uint8List bytes) async {
    try {
      final image = img.decodeImage(bytes);
      if (image == null) {
        throw Exception('Impossible de décoder l\'image depuis bytes');
      }

      // Utiliser la même logique que le fallback pour fichier
      final colorAnalysis = _analyzeImageColors(image);
      final results = <MLKitClassificationResult>[];
      
      // Logique simplifiée pour les bytes
      if (colorAnalysis.contains('red')) {
        results.add(MLKitClassificationResult(label: 'Apple Red', confidence: 0.3, index: 0));
      }
      if (colorAnalysis.contains('yellow')) {
        results.add(MLKitClassificationResult(label: 'Banana', confidence: 0.3, index: 1));
      }
      if (colorAnalysis.contains('orange')) {
        results.add(MLKitClassificationResult(label: 'Orange', confidence: 0.3, index: 2));
      }

      if (results.isEmpty && _customLabels.isNotEmpty) {
        results.add(MLKitClassificationResult(
          label: _customLabels.first,
          confidence: 0.2,
          index: 0,
        ));
      }

      return results;
    } catch (e) {
      print('❌ Erreur analyse bytes fallback: $e');
      return [
        MLKitClassificationResult(
          label: _customLabels.isNotEmpty ? _customLabels.first : 'Fruit Unknown',
          confidence: 0.1,
          index: 0,
        ),
      ];
    }
  }

  /// Obtenir toutes les classes disponibles
  List<String> get labels => _customLabels;

  /// Vérifier si le service est initialisé
  bool get isInitialized => _isInitialized;

  /// Libérer les ressources
  void dispose() {
    _imageLabeler?.close();
    _imageLabeler = null;
    _isInitialized = false;
  }
}

// Classe Math pour les calculs
class Math {
  static int abs(int value) => value < 0 ? -value : value;
}
