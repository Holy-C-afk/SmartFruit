import 'dart:io';
import 'package:smartfruit/services/tflite_service.dart';

/// Test simple pour valider le modèle TFLite
void main() async {
  print('🧪 Test de validation du modèle TFLite');
  print('=' * 50);

  final service = TFLiteService();
  
  try {
    // Test d'initialisation
    print('1️⃣ Test d\'initialisation...');
    await service.initialize();
    print('✅ Initialisation réussie');
    
    // Test de validation
    print('\n2️⃣ Test de validation du modèle...');
    final validation = await service.validateModel();
    
    if (validation.containsKey('error')) {
      print('❌ Erreur de validation: ${validation['error']}');
      return;
    }
    
    print('✅ Validation réussie');
    print('📊 Informations du modèle:');
    print('   - Tensors d\'entrée: ${validation['input_tensors']}');
    print('   - Tensors de sortie: ${validation['output_tensors']}');
    print('   - Nombre de labels: ${validation['labels_count']}');
    
    // Test avec une image fictive (si disponible)
    print('\n3️⃣ Recherche d\'images de test...');
    final testImagesDir = Directory('assets/images');
    if (await testImagesDir.exists()) {
      final images = await testImagesDir.list().where((entity) => 
        entity is File && 
        (entity.path.endsWith('.jpg') || entity.path.endsWith('.png'))
      ).take(1).toList();
      
      if (images.isNotEmpty) {
        final testImage = images.first as File;
        print('🖼️ Test avec: ${testImage.path}');
        
        try {
          final results = await service.classifyImage(testImage);
          print('✅ Classification réussie!');
          print('🏆 Résultats:');
          for (int i = 0; i < results.length && i < 3; i++) {
            final result = results[i];
            print('   ${i + 1}. ${result.label}: ${(result.confidence * 100).toStringAsFixed(2)}%');
          }
        } catch (e) {
          print('❌ Erreur de classification: $e');
        }
      } else {
        print('⚠️ Aucune image de test trouvée dans assets/images');
      }
    } else {
      print('⚠️ Dossier assets/images non trouvé');
    }
    
    print('\n✅ Tous les tests terminés');
    
  } catch (e) {
    print('❌ Erreur durant les tests: $e');
  } finally {
    service.dispose();
  }
}
