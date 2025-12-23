import 'package:flutter/material.dart';
import 'package:smartfruit/services/voice_service.dart';
import 'package:smartfruit/services/smart_assistant_service.dart';

class VoiceAssistantScreen extends StatefulWidget {
  final String? lastScannedFruit;

  const VoiceAssistantScreen({super.key, this.lastScannedFruit});

  @override
  State<VoiceAssistantScreen> createState() => _VoiceAssistantScreenState();
}

class _VoiceAssistantScreenState extends State<VoiceAssistantScreen>
    with TickerProviderStateMixin {
  final VoiceService _voiceService = VoiceService();
  final SmartAssistantService _assistantService = SmartAssistantService();
  final List<ChatMessage> _messages = [];
  final ScrollController _scrollController = ScrollController();

  bool _isListening = false;
  bool _isSpeaking = false;
  bool _isProcessing = false;
  String _statusText = 'Appuyez sur le microphone pour parler';

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _initializeServices();
    _setupAnimations();

    // Configurer le dernier fruit scanné si fourni
    if (widget.lastScannedFruit != null) {
      _assistantService.setLastScannedFruit(widget.lastScannedFruit!);
      _addContextMessage();
    }
  }

  void _setupAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);
  }

  void _addContextMessage() {
    _messages.add(
      ChatMessage(
        text:
            "J'ai détecté : ${widget.lastScannedFruit}. Voulez-vous en savoir plus ?",
        isUser: false,
        timestamp: DateTime.now(),
        type: MessageType.text,
      ),
    );
  }

  Future<void> _initializeServices() async {
    try {
      await _voiceService.initialize();

      // Message d'accueil si pas de fruit scanné
      if (widget.lastScannedFruit == null && _messages.isEmpty) {
        setState(() {
          _messages.add(
            ChatMessage(
              text:
                  "Bonjour ! Je suis votre assistant fruits et nutrition. Posez-moi des questions comme :\n\n• \"Quels sont les bienfaits de la pomme ?\"\n• \"Quels fruits pour l'immunité ?\"\n• \"Décris-moi une mangue\"",
              isUser: false,
              timestamp: DateTime.now(),
              type: MessageType.text,
            ),
          );
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur initialisation: $e')));
      }
    }
  }

  Future<void> _startListening() async {
    if (!_voiceService.speechAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Service vocal non disponible')),
      );
      return;
    }

    setState(() {
      _isListening = true;
      _statusText = 'Écoute en cours...';
    });

    try {
      final recognizedText = await _voiceService.startListening();

      if (recognizedText.isNotEmpty) {
        setState(() {
          _messages.add(
            ChatMessage(
              text: recognizedText,
              isUser: true,
              timestamp: DateTime.now(),
              type: MessageType.text,
            ),
          );
          _isListening = false;
          _isProcessing = true;
          _statusText = '🤔 Réflexion...';
        });

        _scrollToBottom();
        await _processUserMessage(recognizedText);
      } else {
        setState(() {
          _isListening = false;
          _statusText = 'Aucun texte reconnu';
        });
      }
    } catch (e) {
      setState(() {
        _isListening = false;
        _statusText = 'Erreur: $e';
      });
    }
  }

  Future<void> _processUserMessage(String message) async {
    try {
      // Utiliser le SmartAssistantService avec les 6 règles
      final response = _assistantService.processQuery(message);

      setState(() {
        // Ajouter le message texte
        _messages.add(
          ChatMessage(
            text: response.text,
            isUser: false,
            timestamp: DateTime.now(),
            type: MessageType.text,
          ),
        );

        // Si une image est demandée, ajouter un indicateur
        if (response.image != null) {
          _messages.add(
            ChatMessage(
              text: response.image!,
              isUser: false,
              timestamp: DateTime.now(),
              type: MessageType.image,
            ),
          );
        }

        _isProcessing = false;
        _statusText = '🔊 Lecture...';
      });

      _scrollToBottom();

      // Prononcer la réponse TTS (version courte)
      await _speakResponse(response.tts);
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _statusText = 'Erreur: $e';
      });
    }
  }

  Future<void> _speakResponse(String text) async {
    setState(() => _isSpeaking = true);

    try {
      await _voiceService.speak(text);
      setState(() {
        _isSpeaking = false;
        _statusText = 'Appuyez sur le microphone pour parler';
      });
    } catch (e) {
      setState(() {
        _isSpeaking = false;
        _statusText = 'Erreur synthèse vocale: $e';
      });
    }
  }

  Future<void> _stopSpeaking() async {
    await _voiceService.stop();
    setState(() {
      _isSpeaking = false;
      _statusText = 'Appuyez sur le microphone pour parler';
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _voiceService.dispose();
    _scrollController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.assistant, size: 24),
            SizedBox(width: 8),
            Text('Assistant Fruits'),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          if (_messages.length > 1)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                setState(() {
                  _messages.clear();
                  if (widget.lastScannedFruit != null) {
                    _addContextMessage();
                  }
                });
              },
              tooltip: 'Effacer la conversation',
            ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.green.shade50, Colors.white],
          ),
        ),
        child: Column(
          children: [
            // Zone de statut
            _buildStatusBar(),

            // Suggestions rapides
            if (_messages.length <= 1) _buildQuickSuggestions(),

            // Liste des messages
            Expanded(
              child: _messages.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final message = _messages[index];
                        return _buildMessageBubble(message);
                      },
                    ),
            ),

            // Boutons de contrôle
            _buildControlPanel(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBar() {
    Color bgColor;
    IconData icon;
    Color iconColor;

    if (_isListening) {
      bgColor = Colors.green.shade100;
      icon = Icons.mic;
      iconColor = Colors.green.shade700;
    } else if (_isProcessing) {
      bgColor = Colors.orange.shade100;
      icon = Icons.psychology;
      iconColor = Colors.orange.shade700;
    } else if (_isSpeaking) {
      bgColor = Colors.blue.shade100;
      icon = Icons.volume_up;
      iconColor = Colors.blue.shade700;
    } else {
      bgColor = Colors.grey.shade100;
      icon = Icons.mic_none;
      iconColor = Colors.grey.shade600;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: bgColor,
      child: Row(
        children: [
          if (_isListening || _isProcessing)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _statusText,
              style: TextStyle(color: iconColor, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickSuggestions() {
    final suggestions = [
      '🍎 Bienfaits pomme',
      '🍊 Fruits immunité',
      '🥝 Décrire kiwi',
      '🍌 Énergie',
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: suggestions.map((suggestion) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ActionChip(
                label: Text(suggestion),
                onPressed: () => _handleSuggestion(suggestion),
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: Colors.green.shade200),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _handleSuggestion(String suggestion) {
    String query;
    if (suggestion.contains('pomme')) {
      query = 'Quels sont les bienfaits de la pomme ?';
    } else if (suggestion.contains('immunité')) {
      query = 'Quels fruits pour renforcer l\'immunité ?';
    } else if (suggestion.contains('kiwi')) {
      query = 'Décris-moi le kiwi';
    } else if (suggestion.contains('Énergie')) {
      query = 'Quels fruits pour avoir de l\'énergie ?';
    } else {
      query = suggestion;
    }

    setState(() {
      _messages.add(
        ChatMessage(
          text: query,
          isUser: true,
          timestamp: DateTime.now(),
          type: MessageType.text,
        ),
      );
      _isProcessing = true;
      _statusText = '🤔 Réflexion...';
    });

    _scrollToBottom();
    _processUserMessage(query);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.green.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.eco, size: 60, color: Colors.green.shade600),
          ),
          const SizedBox(height: 24),
          Text(
            'Assistant Fruits & Nutrition',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Posez vos questions sur les fruits !',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildControlPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Bouton stop (si en train de parler)
            if (_isSpeaking)
              Container(
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: _stopSpeaking,
                  icon: const Icon(Icons.stop_circle),
                  iconSize: 40,
                  color: Colors.red,
                  tooltip: 'Arrêter',
                ),
              ),

            if (_isSpeaking) const SizedBox(width: 24),

            // Bouton microphone principal avec animation
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _isListening ? _pulseAnimation.value : 1.0,
                  child: GestureDetector(
                    onTap: _isListening || _isProcessing || _isSpeaking
                        ? null
                        : _startListening,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: _isListening
                              ? [Colors.green, Colors.green.shade700]
                              : _isProcessing
                              ? [Colors.orange, Colors.orange.shade700]
                              : [Colors.green.shade400, Colors.green.shade700],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                (_isListening
                                        ? Colors.green
                                        : Colors.green.shade600)
                                    .withOpacity(0.4),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: _isProcessing
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            )
                          : Icon(
                              _isListening ? Icons.mic : Icons.mic_none,
                              size: 40,
                              color: Colors.white,
                            ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    if (message.type == MessageType.image) {
      return _buildImagePlaceholder(message.text);
    }

    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.80,
        ),
        decoration: BoxDecoration(
          color: message.isUser ? Colors.green.shade600 : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(message.isUser ? 16 : 4),
            bottomRight: Radius.circular(message.isUser ? 4 : 16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!message.isUser)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.eco, size: 14, color: Colors.green.shade600),
                    const SizedBox(width: 4),
                    Text(
                      'SmartFruit',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            Text(
              message.text,
              style: TextStyle(
                color: message.isUser ? Colors.white : Colors.black87,
                fontSize: 15,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder(String imageKeywords) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.60,
        ),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.green.shade200),
        ),
        child: Column(
          children: [
            Icon(Icons.image_outlined, size: 48, color: Colors.green.shade400),
            const SizedBox(height: 8),
            Text(
              '🖼️ $imageKeywords',
              style: TextStyle(
                color: Colors.green.shade700,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

enum MessageType { text, image }

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final MessageType type;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.type = MessageType.text,
  });
}
