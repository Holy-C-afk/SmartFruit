import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:smartfruit/services/mlkit_service.dart';

/// Résultat de la classification
class ClassificationResult {
  final String label;
  final double confidence;
  final int index;

  ClassificationResult({
    required this.label,
    required this.confidence,
    required this.index,
  });

  @override
  String toString() {
    return '$label: ${(confidence * 100).toStringAsFixed(2)}%';
  }
}

/// Service de classification d'images hybride (TFLite/ML Kit)
class TFLiteService {
  late MLKitService _mlKitService;
  List<String> _labels = [];
  bool _isInitialized = false;

  // Configuration du modèle
  static const String labelsPath = 'assets/labels.txt';

  /// Initialiser le service de classification
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      print('🔄 Initialisation du service de classification...');
      
      // Utiliser ML Kit pour macOS et comme solution par défaut
      print('🍎 Utilisation de ML Kit');
      _mlKitService = MLKitService();
      await _mlKitService.initialize();
      
      // Charger les labels personnalisés si disponibles
      try {
        final labelsData = await rootBundle.loadString(labelsPath);
        _labels = labelsData
            .split('\n')
            .where((label) => label.trim().isNotEmpty)
            .map((label) => label.trim())
            .toList();
        print('📋 Labels personnalisés chargés: ${_labels.length}');
        if (_labels.isNotEmpty) {
          print('🏷️ Premières classes: ${_labels.take(5).join(", ")}');
        }
      } catch (e) {
        print('⚠️ Impossible de charger les labels personnalisés: $e');
        _labels = [];
      }
      
      _isInitialized = true;
      print('✅ Service de classification initialisé avec succès');
      
    } catch (e) {
      print('❌ Erreur lors de l\'initialisation: $e');
      _isInitialized = false;
      throw Exception('Impossible d\'initialiser le service de classification: $e');
    }
  }

  /// Classifier une image depuis un fichier
  Future<List<ClassificationResult>> classifyImage(File imageFile) async {
    if (!_isInitialized) {
      print('🔄 Initialisation du service...');
      await initialize();
    }

    try {
      print('📁 Classification du fichier: ${imageFile.path}');
      
      // Vérifier que le fichier existe
      if (!await imageFile.exists()) {
        throw Exception('Le fichier image n\'existe pas');
      }

      // Utiliser ML Kit pour la classification
      print('🤖 Classification avec ML Kit');
      final mlKitResults = await _mlKitService.classifyImage(imageFile);
      
      // Convertir les résultats ML Kit en ClassificationResult
      final results = mlKitResults.map((mlResult) => ClassificationResult(
        label: mlResult.label,
        confidence: mlResult.confidence,
        index: mlResult.index,
      )).toList();
      
      print('🎉 Classification terminée: ${results.length} résultats');
      if (results.isNotEmpty) {
        print('🏆 Meilleur résultat: ${results.first.label} (${(results.first.confidence * 100).toStringAsFixed(1)}%)');
      }
      
      return results;
      
    } catch (e) {
      print('❌ Erreur classification: $e');
      throw Exception('Classification échouée: $e');
    }
  }

  /// Classifier une image depuis des bytes
  Future<List<ClassificationResult>> classifyImageBytes(Uint8List bytes) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      print('💾 Classification depuis bytes (${bytes.length} bytes)');
      final mlKitResults = await _mlKitService.classifyImageBytes(bytes);
      
      // Convertir les résultats ML Kit en ClassificationResult
      return mlKitResults.map((mlResult) => ClassificationResult(
        label: mlResult.label,
        confidence: mlResult.confidence,
        index: mlResult.index,
      )).toList();
    } catch (e) {
      print('❌ Erreur classification bytes: $e');
      throw Exception('Erreur de classification: $e');
    }
  }

  /// Libérer les ressources
  void dispose() {
    try {
      _mlKitService.dispose();
    } catch (e) {
      print('⚠️ Erreur lors de la libération des ressources ML Kit: $e');
    }
    _isInitialized = false;
  }

  /// Obtenir les labels disponibles
  List<String> get labels => _labels;

  /// Vérifier si le service est initialisé
  bool get isInitialized => _isInitialized;

  /// Valider le service et afficher les informations de debug
  Future<Map<String, dynamic>> validateModel() async {
    try {
      if (!_isInitialized) {
        await initialize();
      }

      final info = <String, dynamic>{
        'service_type': 'ML Kit',
        'labels_count': _labels.length,
        'service_initialized': _isInitialized,
        'platform': Platform.operatingSystem,
      };

      print('📋 Validation du service:');
      print('   🤖 Type: ML Kit');
      print('   🏷️ Nombre de labels: ${_labels.length}');
      print('   🖥️ Plateforme: ${Platform.operatingSystem}');
      print('   ✅ Initialisé: $_isInitialized');

      return info;
    } catch (e) {
      print('❌ Erreur de validation: $e');
      return {'error': e.toString()};
    }
  }
}
