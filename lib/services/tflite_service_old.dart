import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:smartfruit/services/mlkit_service.dart';

// Import TFLite conditionnel pour les plateformes supportées
dynamic Interpreter;
bool get _isTfliteSupported {
  try {
    // Pour macOS, utiliser ML Kit à la place
    if (Platform.isMacOS) return false;
    // Pour d'autres plateformes, essayer d'importer TFLite
    return true;
  } catch (e) {
    return false;
  }
}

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

/// Service de classification d'images avec TFLite ou ML Kit
class TFLiteService {
  dynamic _interpreter;
  List<String> _labels = [];
  bool _isInitialized = false;
  late MLKitService _mlKitService;

  // Configuration du modèle
  static const int inputSize = 224; // Doit correspondre à la taille du modèle
  static const int numChannels = 3;
  static const String modelPath = 'assets/model.tflite';
  static const String labelsPath = 'assets/labels.txt';

  /// Initialiser le service (TFLite ou ML Kit selon la plateforme)
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      print('🔄 Initialisation du service de classification...');
      
      // Sur macOS, utiliser ML Kit
      if (Platform.isMacOS || !_isTfliteSupported) {
        print('🍎 Utilisation de ML Kit pour macOS');
        _mlKitService = MLKitService();
        await _mlKitService.initialize();
        
        // Charger quand même les labels personnalisés si disponibles
        try {
          final labelsData = await rootBundle.loadString(labelsPath);
          _labels = labelsData
              .split('\n')
              .where((label) => label.trim().isNotEmpty)
              .map((label) => label.trim())
              .toList();
          print('📋 Labels personnalisés chargés: ${_labels.length}');
        } catch (e) {
          print('⚠️ Impossible de charger les labels personnalisés: $e');
        }
        
        _isInitialized = true;
        print('✅ ML Kit initialisé avec succès');
        return;
      }

      // Pour les autres plateformes, essayer TFLite
      print('📱 Utilisation de TFLite');
      throw Exception('TFLite non disponible - utiliser ML Kit à la place');
      
    } catch (e) {
      print('❌ Erreur lors de l\'initialisation: $e');
      // Fallback vers ML Kit en cas d'échec
      print('🔄 Fallback vers ML Kit...');
      _mlKitService = MLKitService();
      await _mlKitService.initialize();
      _isInitialized = true;
      print('✅ Fallback ML Kit réussi');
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

      // Utiliser ML Kit sur macOS ou comme fallback
      if (Platform.isMacOS || !_isTfliteSupported) {
        print('🍎 Classification avec ML Kit');
        return await _mlKitService.classifyImage(imageFile);
      }

      // Code TFLite pour les autres plateformes (non implémenté pour le moment)
      throw Exception('TFLite non disponible - utilisation de ML Kit');
      
    } catch (e) {
      print('❌ Erreur classification: $e');
      // Essayer ML Kit en cas d'échec
      print('🔄 Tentative fallback ML Kit...');
      try {
        return await _mlKitService.classifyImage(imageFile);
      } catch (mlkitError) {
        print('❌ ML Kit fallback échoué: $mlkitError');
        throw Exception('Classification échouée: $e (ML Kit fallback: $mlkitError)');
      }
    }
  }
      
    } catch (e) {
      print('❌ Erreur lors de la classification: $e');
      throw Exception('Erreur de classification: $e');
    }
  }

  /// Classifier une image depuis des bytes
  Future<List<ClassificationResult>> classifyImageBytes(Uint8List bytes) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      final image = img.decodeImage(bytes);
      if (image == null) {
        throw Exception('Impossible de décoder l\'image');
      }

      final input = _preprocessImage(image);
      final output = _runInference(input);
      return _getTopResults(output);
    } catch (e) {
      throw Exception('Erreur de classification: $e');
    }
  }

  /// Prétraiter l'image pour le modèle
  List<List<List<List<double>>>> _preprocessImage(img.Image image) {
    try {
      print('🖼️ Image originale: ${image.width}x${image.height}');
      
      // Redimensionner l'image
      final resizedImage = img.copyResize(
        image,
        width: inputSize,
        height: inputSize,
        interpolation: img.Interpolation.linear,
      );

      print('📐 Image redimensionnée: ${resizedImage.width}x${resizedImage.height}');

      // Convertir en tableau 4D [1, height, width, channels]
      final input = List.generate(
        1,
        (batch) => List.generate(
          inputSize,
          (y) => List.generate(inputSize, (x) {
            final pixel = resizedImage.getPixel(x, y);
            
            // Extraire les composantes RGB
            final r = pixel.r.toDouble();
            final g = pixel.g.toDouble();
            final b = pixel.b.toDouble();
            
            // Normalisation [0, 1] puis [-1, 1] pour MobileNetV2
            return [
              (r / 255.0) * 2.0 - 1.0,
              (g / 255.0) * 2.0 - 1.0,
              (b / 255.0) * 2.0 - 1.0,
            ];
          }),
        ),
      );

      print('✅ Image prétraitée: [1, $inputSize, $inputSize, $numChannels]');
      return input;
      
    } catch (e) {
      print('❌ Erreur lors du prétraitement: $e');
      throw Exception('Erreur de prétraitement d\'image: $e');
    }
  }

  /// Exécuter l'inférence
  List<double> _runInference(List<List<List<List<double>>>> input) {
    if (_interpreter == null) {
      throw Exception('Interpréteur non initialisé');
    }

    try {
      print('🧠 Début de l\'inférence...');
      
      // Valider les dimensions d'entrée
      final inputTensor = _interpreter!.getInputTensors().first;
      final expectedShape = inputTensor.shape;
      
      if (expectedShape.length != 4 || 
          expectedShape[0] != 1 || 
          expectedShape[1] != inputSize || 
          expectedShape[2] != inputSize || 
          expectedShape[3] != numChannels) {
        throw Exception('Forme d\'entrée incorrecte. Attendu: $expectedShape');
      }

      // Préparer le buffer de sortie de manière plus compatible
      final outputTensor = _interpreter!.getOutputTensors().first;
      final outputSize = outputTensor.shape.last;
      
      // Créer un buffer de sortie 2D plus simple
      var output = <List<double>>[List.filled(outputSize, 0.0)];

      print('📊 Input shape: ${inputTensor.shape}');
      print('📊 Output shape: ${outputTensor.shape}');
      print('📊 Expected output size: $outputSize');

      // Exécuter l'inférence avec gestion d'erreur améliorée
      try {
        _interpreter!.run(input, output);
      } catch (e) {
        // Si l'inférence directe échoue, essayer avec des tensors convertis
        print('⚠️ Échec inférence directe, tentative avec conversion...');
        
        // Convertir l'input en Float32List si nécessaire
        final flatInput = Float32List.fromList(
          input.expand((batch) => 
            batch.expand((row) => 
              row.expand((pixel) => pixel))).toList()
        );
        
        // Redimensionner pour correspondre au modèle
        final reshapedInput = flatInput.reshape([1, inputSize, inputSize, numChannels]);
        
        // Essayer avec le tensor reshapé
        _interpreter!.run(reshapedInput, output);
      }

      // Extraire et valider les résultats
      final results = List<double>.from(output[0]);
      
      if (results.isEmpty) {
        throw Exception('Aucun résultat d\'inférence');
      }

      print('✅ Inférence terminée avec ${results.length} prédictions');
      
      // Afficher les top 3 prédictions brutes pour debug
      final sortedResults = List<double>.from(results);
      sortedResults.sort((a, b) => b.compareTo(a));
      print('🎯 Top 3 scores bruts: ${sortedResults.take(3).map((x) => x.toStringAsFixed(4)).join(", ")}');
      
      return results;
      
    } catch (e) {
      print('❌ Erreur lors de l\'inférence: $e');
      throw Exception('Erreur d\'inférence: $e');
    }
  }

  /// Obtenir les N meilleurs résultats
  List<ClassificationResult> _getTopResults(
    List<double> output, {
    int topK = 3,
  }) {
    // Créer une liste de résultats avec indices
    final results = <ClassificationResult>[];

    for (int i = 0; i < output.length; i++) {
      if (i < _labels.length) {
        results.add(
          ClassificationResult(
            label: _labels[i],
            confidence: output[i],
            index: i,
          ),
        );
      }
    }

    // Trier par confiance décroissante
    results.sort((a, b) => b.confidence.compareTo(a.confidence));

    // Retourner les N meilleurs
    return results.take(topK).toList();
  }

  /// Valider le modèle et afficher les informations de debug
  Future<Map<String, dynamic>> validateModel() async {
    try {
      if (!_isInitialized) {
        await initialize();
      }

      final info = <String, dynamic>{};
      
      if (_interpreter != null) {
        final inputTensors = _interpreter!.getInputTensors();
        final outputTensors = _interpreter!.getOutputTensors();
        
        info['input_tensors'] = inputTensors.map((t) => {
          'name': t.name,
          'shape': t.shape,
          'type': t.type.toString(),
        }).toList();
        
        info['output_tensors'] = outputTensors.map((t) => {
          'name': t.name,
          'shape': t.shape,
          'type': t.type.toString(),
        }).toList();
        
        info['labels_count'] = _labels.length;
        info['model_loaded'] = true;
        info['interpreter_available'] = true;
        
        print('📋 Validation du modèle:');
        print('   📊 Tensors d\'entrée: ${inputTensors.length}');
        print('   📊 Tensors de sortie: ${outputTensors.length}');
        print('   🏷️ Nombre de labels: ${_labels.length}');
        
        for (var i = 0; i < inputTensors.length; i++) {
          final t = inputTensors[i];
          print('   📥 Input $i: ${t.name} ${t.shape} (${t.type})');
        }
        
        for (var i = 0; i < outputTensors.length; i++) {
          final t = outputTensors[i];
          print('   📤 Output $i: ${t.name} ${t.shape} (${t.type})');
        }
      }
      
      return info;
    } catch (e) {
      print('❌ Erreur de validation: $e');
      return {'error': e.toString()};
    }
  }

  /// Obtenir toutes les classes disponibles
  List<String> get labels => _labels;

  /// Vérifier si le service est initialisé
  bool get isInitialized => _isInitialized;

  /// Libérer les ressources
  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isInitialized = false;
  }
}
