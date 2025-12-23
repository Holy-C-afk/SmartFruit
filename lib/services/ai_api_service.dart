import 'dart:convert';
import 'package:http/http.dart' as http;

/// Réponse de l'API IA
class AIResponse {
  final String text;
  final String? imageUrl;
  final bool success;
  final String? error;

  AIResponse({
    required this.text,
    this.imageUrl,
    this.success = true,
    this.error,
  });
}

/// Service pour interagir avec les APIs d'IA (GPT/Gemini)
class AIApiService {
  static const String _baseUrlOpenAI =
      'https://api.openai.com/v1/chat/completions';
  static const String _baseUrlGemini =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent';

  // À configurer avec votre clé API
  String? _openAIKey;
  String? _geminiKey;
  AIProvider _provider = AIProvider.openAI;

  /// Définir la clé API OpenAI
  void setOpenAIKey(String key) {
    _openAIKey = key;
    _provider = AIProvider.openAI;
  }

  /// Définir la clé API Gemini
  void setGeminiKey(String key) {
    _geminiKey = key;
    _provider = AIProvider.gemini;
  }

  /// Changer de provider
  void setProvider(AIProvider provider) {
    _provider = provider;
  }

  /// Envoyer un message à l'API IA
  Future<AIResponse> sendMessage(String message, {String? context}) async {
    switch (_provider) {
      case AIProvider.openAI:
        return await _sendToOpenAI(message, context: context);
      case AIProvider.gemini:
        return await _sendToGemini(message, context: context);
    }
  }

  /// Envoyer à OpenAI GPT
  Future<AIResponse> _sendToOpenAI(String message, {String? context}) async {
    if (_openAIKey == null || _openAIKey!.isEmpty) {
      return AIResponse(
        text: '',
        success: false,
        error: 'Clé API OpenAI non configurée',
      );
    }

    try {
      final messages = <Map<String, String>>[];

      // Ajouter le contexte système si fourni
      if (context != null) {
        messages.add({'role': 'system', 'content': context});
      }

      // Ajouter le message de l'utilisateur
      messages.add({'role': 'user', 'content': message});

      final response = await http.post(
        Uri.parse(_baseUrlOpenAI),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_openAIKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': messages,
          'max_tokens': 500,
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final text = data['choices'][0]['message']['content'];

        return AIResponse(text: text, success: true);
      } else {
        final error = jsonDecode(response.body);
        return AIResponse(
          text: '',
          success: false,
          error: 'Erreur API: ${error['error']['message']}',
        );
      }
    } catch (e) {
      return AIResponse(
        text: '',
        success: false,
        error: 'Erreur de connexion: $e',
      );
    }
  }

  /// Envoyer à Google Gemini
  Future<AIResponse> _sendToGemini(String message, {String? context}) async {
    if (_geminiKey == null || _geminiKey!.isEmpty) {
      return AIResponse(
        text: '',
        success: false,
        error: 'Clé API Gemini non configurée',
      );
    }

    try {
      final fullMessage = context != null ? '$context\n\n$message' : message;

      final response = await http.post(
        Uri.parse('$_baseUrlGemini?key=$_geminiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': fullMessage},
              ],
            },
          ],
          'generationConfig': {'temperature': 0.7, 'maxOutputTokens': 500},
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final text = data['candidates'][0]['content']['parts'][0]['text'];

        return AIResponse(text: text, success: true);
      } else {
        final error = jsonDecode(response.body);
        return AIResponse(
          text: '',
          success: false,
          error: 'Erreur API: ${error['error']['message']}',
        );
      }
    } catch (e) {
      return AIResponse(
        text: '',
        success: false,
        error: 'Erreur de connexion: $e',
      );
    }
  }

  /// Obtenir une réponse sur un fruit spécifique
  Future<AIResponse> askAboutFruit(String fruitName) async {
    final context = '''Tu es un assistant expert en fruits. 
Donne des informations nutritionnelles, des bienfaits pour la santé, 
et des conseils de consommation de manière concise et structurée.''';

    final message = 'Parle-moi du fruit: $fruitName';

    return await sendMessage(message, context: context);
  }

  /// Obtenir des recettes avec un fruit
  Future<AIResponse> getRecipeIdeas(String fruitName) async {
    final context = '''Tu es un chef cuisinier expert. 
Propose 3 idées de recettes simples et délicieuses.
Sois concis et pratique.''';

    final message = 'Donne-moi des idées de recettes avec: $fruitName';

    return await sendMessage(message, context: context);
  }
}

/// Providers d'API IA disponibles
enum AIProvider { openAI, gemini }
