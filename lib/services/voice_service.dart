import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';

/// Service de gestion de la voix (reconnaissance et synthèse)
class VoiceService {
  // Speech to Text
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  bool _speechAvailable = false;

  // Text to Speech
  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;

  // Getters
  bool get isListening => _isListening;
  bool get isSpeaking => _isSpeaking;
  bool get speechAvailable => _speechAvailable;

  /// Initialiser les services vocaux
  Future<void> initialize() async {
    await _initializeSpeechToText();
    await _initializeTextToSpeech();
  }

  /// Initialiser Speech to Text
  Future<void> _initializeSpeechToText() async {
    try {
      // Demander la permission du microphone
      final status = await Permission.microphone.request();

      if (status.isGranted) {
        _speechAvailable = await _speech.initialize(
          onStatus: (status) {
            print('📢 Speech status: $status');
            _isListening = status == 'listening';
          },
          onError: (error) {
            print('❌ Speech error: $error');
            _isListening = false;
          },
        );

        if (_speechAvailable) {
          print('✅ Speech to Text initialisé');
        } else {
          print('❌ Speech to Text non disponible');
        }
      } else {
        print('❌ Permission microphone refusée');
        throw Exception('Permission microphone requise');
      }
    } catch (e) {
      print('❌ Erreur initialisation STT: $e');
      _speechAvailable = false;
    }
  }

  /// Initialiser Text to Speech
  Future<void> _initializeTextToSpeech() async {
    try {
      await _flutterTts.setLanguage('fr-FR');
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);

      _flutterTts.setStartHandler(() {
        _isSpeaking = true;
      });

      _flutterTts.setCompletionHandler(() {
        _isSpeaking = false;
      });

      _flutterTts.setErrorHandler((message) {
        print('❌ TTS error: $message');
        _isSpeaking = false;
      });

      print('✅ Text to Speech initialisé');
    } catch (e) {
      print('❌ Erreur initialisation TTS: $e');
    }
  }

  /// Démarrer l'écoute
  Future<String> startListening({
    String localeId = 'fr-FR',
    Duration timeout = const Duration(seconds: 30),
  }) async {
    if (!_speechAvailable) {
      throw Exception('Speech to Text non disponible');
    }

    if (_isListening) {
      await stopListening();
    }

    String recognizedText = '';

    try {
      await _speech.listen(
        onResult: (result) {
          recognizedText = result.recognizedWords;
          print('🎤 Texte reconnu: $recognizedText');
        },
        localeId: localeId,
        listenFor: timeout,
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        cancelOnError: true,
      );

      // Attendre que l'écoute se termine
      await Future.delayed(timeout);

      if (_isListening) {
        await stopListening();
      }

      return recognizedText;
    } catch (e) {
      print('❌ Erreur lors de l\'écoute: $e');
      _isListening = false;
      throw Exception('Erreur de reconnaissance vocale: $e');
    }
  }

  /// Arrêter l'écoute
  Future<void> stopListening() async {
    if (_isListening) {
      await _speech.stop();
      _isListening = false;
    }
  }

  /// Prononcer un texte
  Future<void> speak(String text, {String language = 'fr-FR'}) async {
    try {
      if (_isSpeaking) {
        await stop();
      }

      await _flutterTts.setLanguage(language);
      await _flutterTts.speak(text);
    } catch (e) {
      print('❌ Erreur lors de la synthèse vocale: $e');
      throw Exception('Erreur de synthèse vocale: $e');
    }
  }

  /// Arrêter la synthèse vocale
  Future<void> stop() async {
    if (_isSpeaking) {
      await _flutterTts.stop();
      _isSpeaking = false;
    }
  }

  /// Mettre en pause
  Future<void> pause() async {
    if (_isSpeaking) {
      await _flutterTts.pause();
    }
  }

  /// Obtenir les langues disponibles pour TTS
  Future<List<String>> getLanguages() async {
    try {
      final languages = await _flutterTts.getLanguages;
      return List<String>.from(languages);
    } catch (e) {
      print('❌ Erreur récupération langues: $e');
      return ['fr-FR', 'en-US'];
    }
  }

  /// Obtenir les locales disponibles pour STT
  Future<List<stt.LocaleName>> getLocales() async {
    try {
      return await _speech.locales();
    } catch (e) {
      print('❌ Erreur récupération locales: $e');
      return [];
    }
  }

  /// Définir la vitesse de parole (0.0 à 1.0)
  Future<void> setSpeechRate(double rate) async {
    await _flutterTts.setSpeechRate(rate);
  }

  /// Définir le volume (0.0 à 1.0)
  Future<void> setVolume(double volume) async {
    await _flutterTts.setVolume(volume);
  }

  /// Définir la hauteur de la voix (0.5 à 2.0)
  Future<void> setPitch(double pitch) async {
    await _flutterTts.setPitch(pitch);
  }

  /// Libérer les ressources
  void dispose() {
    _speech.stop();
    _flutterTts.stop();
  }
}
