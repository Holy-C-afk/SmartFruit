/// Réponse structurée de l'assistant (Règle 4)
class AssistantResponse {
  final String text;
  final String? image;
  final String tts;
  final bool success;
  final String? error;

  AssistantResponse({
    required this.text,
    this.image,
    required this.tts,
    this.success = true,
    this.error,
  });

  Map<String, dynamic> toJson() => {'text': text, 'image': image, 'tts': tts};

  factory AssistantResponse.error(String message) {
    return AssistantResponse(
      text: message,
      tts: message,
      success: false,
      error: message,
    );
  }
}

/// Service d'assistant vocal intelligent pour SmartFruit
/// Implémente les 6 règles définies pour l'assistant
class SmartAssistantService {
  // Dernier fruit scanné (pour règle 5 - contexte)
  String? _lastScannedFruit;

  // Base de connaissances des fruits
  static final Map<String, FruitInfo> _fruitDatabase = {
    'pomme': FruitInfo(
      name: 'Pomme',
      description:
          'Fruit rond à peau lisse, croquant et juteux. Existe en variétés rouges, vertes ou jaunes.',
      nutrition: '52 kcal/100g, riche en fibres et vitamine C',
      benefits: [
        'Aide à la digestion',
        'Réduit le cholestérol',
        'Riche en antioxydants',
        'Bonne pour le cœur',
      ],
      usage: 'Se mange crue, en compote, en tarte ou en jus.',
      imageKeywords: 'pomme rouge fruit',
    ),
    'banane': FruitInfo(
      name: 'Banane',
      description: 'Fruit allongé à peau jaune, chair crémeuse et sucrée.',
      nutrition: '89 kcal/100g, riche en potassium et vitamine B6',
      benefits: [
        'Source d\'énergie rapide',
        'Favorise la récupération musculaire',
        'Améliore l\'humeur',
        'Bonne pour le cœur',
      ],
      usage: 'Se mange crue, en smoothie, dans les desserts ou séchée.',
      imageKeywords: 'banane jaune fruit',
    ),
    'orange': FruitInfo(
      name: 'Orange',
      description: 'Agrume rond à peau orange, juteux et légèrement acide.',
      nutrition: '47 kcal/100g, excellente source de vitamine C',
      benefits: [
        'Renforce l\'immunité',
        'Antioxydant puissant',
        'Hydratant',
        'Bonne pour la peau',
      ],
      usage: 'Se mange en quartiers, en jus frais ou dans les salades.',
      imageKeywords: 'orange agrume fruit',
    ),
    'fraise': FruitInfo(
      name: 'Fraise',
      description: 'Petit fruit rouge en forme de cœur, sucré et parfumé.',
      nutrition: '32 kcal/100g, très riche en vitamine C et manganèse',
      benefits: [
        'Antioxydants pour la peau',
        'Faible en calories',
        'Anti-inflammatoire',
        'Bonne pour le cœur',
      ],
      usage: 'Se mange fraîche, en confiture, en smoothie ou sur les desserts.',
      imageKeywords: 'fraise rouge fruit',
    ),
    'kiwi': FruitInfo(
      name: 'Kiwi',
      description:
          'Petit fruit ovale à peau brune velue, chair verte avec des graines noires.',
      nutrition: '61 kcal/100g, très riche en vitamine C, K et E',
      benefits: [
        'Renforce le système immunitaire',
        'Améliore la digestion',
        'Bon pour la peau',
        'Aide au sommeil',
      ],
      usage: 'Se mange à la cuillère, en salade de fruits ou en smoothie.',
      imageKeywords: 'kiwi vert fruit',
    ),
    'mangue': FruitInfo(
      name: 'Mangue',
      description:
          'Fruit tropical ovale à peau jaune-orange, chair sucrée et parfumée.',
      nutrition: '60 kcal/100g, riche en vitamine A et C',
      benefits: [
        'Excellente pour la peau',
        'Améliore la digestion',
        'Renforce l\'immunité',
        'Bonne pour les yeux',
      ],
      usage:
          'Se mange fraîche, en smoothie, en salade ou dans les plats exotiques.',
      imageKeywords: 'mangue tropicale fruit',
    ),
    'ananas': FruitInfo(
      name: 'Ananas',
      description:
          'Gros fruit tropical à écailles brunes, chair jaune juteuse et sucrée.',
      nutrition: '50 kcal/100g, contient de la bromélaïne',
      benefits: [
        'Aide à la digestion',
        'Anti-inflammatoire',
        'Renforce l\'immunité',
        'Bon pour les articulations',
      ],
      usage: 'Se mange frais, grillé, en jus ou dans les plats sucrés-salés.',
      imageKeywords: 'ananas tropical fruit',
    ),
    'raisin': FruitInfo(
      name: 'Raisin',
      description: 'Petites baies rondes en grappes, vertes, rouges ou noires.',
      nutrition: '69 kcal/100g, riche en antioxydants',
      benefits: [
        'Excellent pour le cœur',
        'Antioxydant puissant',
        'Bon pour la mémoire',
        'Hydratant',
      ],
      usage: 'Se mange frais, sec, en jus ou pour faire du vin.',
      imageKeywords: 'raisin grappe fruit',
    ),
    'pastèque': FruitInfo(
      name: 'Pastèque',
      description:
          'Gros fruit à écorce verte, chair rouge très juteuse et rafraîchissante.',
      nutrition: '30 kcal/100g, composée à 92% d\'eau',
      benefits: [
        'Très hydratante',
        'Faible en calories',
        'Bonne pour les muscles',
        'Rafraîchissante',
      ],
      usage: 'Se mange fraîche en tranches, en jus ou en salade.',
      imageKeywords: 'pastèque rouge fruit',
    ),
    'cerise': FruitInfo(
      name: 'Cerise',
      description:
          'Petit fruit rond rouge ou noir, avec un noyau, sucré ou acidulé.',
      nutrition: '50 kcal/100g, riche en vitamine C et potassium',
      benefits: [
        'Anti-inflammatoire',
        'Améliore le sommeil',
        'Antioxydant',
        'Bonne pour les articulations',
      ],
      usage: 'Se mange fraîche, en confiture, en tarte ou en clafoutis.',
      imageKeywords: 'cerise rouge fruit',
    ),
    'citron': FruitInfo(
      name: 'Citron',
      description: 'Agrume jaune ovale, très acide et parfumé.',
      nutrition: '29 kcal/100g, excellente source de vitamine C',
      benefits: [
        'Détoxifiant',
        'Renforce l\'immunité',
        'Aide à la digestion',
        'Antiseptique naturel',
      ],
      usage: 'S\'utilise en jus, en zeste, dans les boissons et les plats.',
      imageKeywords: 'citron jaune agrume',
    ),
    'poire': FruitInfo(
      name: 'Poire',
      description: 'Fruit en forme de cloche, chair juteuse et sucrée.',
      nutrition: '57 kcal/100g, riche en fibres',
      benefits: [
        'Excellente pour la digestion',
        'Hydratante',
        'Bonne pour le cœur',
        'Anti-inflammatoire',
      ],
      usage: 'Se mange crue, pochée, en tarte ou avec du fromage.',
      imageKeywords: 'poire verte fruit',
    ),
    'pêche': FruitInfo(
      name: 'Pêche',
      description:
          'Fruit rond à peau veloutée, chair juteuse jaune ou blanche.',
      nutrition: '39 kcal/100g, riche en vitamines A et C',
      benefits: [
        'Bonne pour la peau',
        'Hydratante',
        'Antioxydante',
        'Aide à la digestion',
      ],
      usage: 'Se mange fraîche, en confiture, en tarte ou grillée.',
      imageKeywords: 'pêche fruit',
    ),
    'abricot': FruitInfo(
      name: 'Abricot',
      description: 'Petit fruit orange velouté, chair sucrée et parfumée.',
      nutrition: '48 kcal/100g, riche en vitamine A et potassium',
      benefits: [
        'Excellent pour la peau',
        'Bon pour les yeux',
        'Antioxydant',
        'Énergisant',
      ],
      usage: 'Se mange frais, sec, en confiture ou en pâtisserie.',
      imageKeywords: 'abricot orange fruit',
    ),
    'avocat': FruitInfo(
      name: 'Avocat',
      description: 'Fruit à peau verte rugueuse, chair crémeuse vert pâle.',
      nutrition: '160 kcal/100g, riche en bonnes graisses et vitamine E',
      benefits: [
        'Excellent pour le cœur',
        'Bon pour la peau',
        'Riche en fibres',
        'Rassasiant',
      ],
      usage: 'Se mange en guacamole, en salade, sur du pain ou en smoothie.',
      imageKeywords: 'avocat vert fruit',
    ),
    'framboise': FruitInfo(
      name: 'Framboise',
      description:
          'Petit fruit rouge composé de petites drupes, fragile et parfumé.',
      nutrition: '52 kcal/100g, très riche en fibres et antioxydants',
      benefits: [
        'Antioxydant puissant',
        'Bonne pour la mémoire',
        'Anti-inflammatoire',
        'Faible en sucre',
      ],
      usage: 'Se mange fraîche, en confiture, en coulis ou sur les desserts.',
      imageKeywords: 'framboise rouge fruit',
    ),
    'myrtille': FruitInfo(
      name: 'Myrtille',
      description: 'Petite baie bleu foncé, sucrée avec une légère acidité.',
      nutrition: '57 kcal/100g, très riche en antioxydants',
      benefits: [
        'Améliore la mémoire',
        'Bonne pour les yeux',
        'Antioxydant puissant',
        'Anti-inflammatoire',
      ],
      usage: 'Se mange fraîche, en muffins, en smoothie ou en confiture.',
      imageKeywords: 'myrtille bleu fruit',
    ),
    'grenade': FruitInfo(
      name: 'Grenade',
      description:
          'Fruit rond à peau épaisse rouge, rempli de graines juteuses.',
      nutrition: '83 kcal/100g, très riche en antioxydants',
      benefits: [
        'Super antioxydant',
        'Bon pour le cœur',
        'Anti-inflammatoire',
        'Améliore la mémoire',
      ],
      usage: 'Se mange en grains, en jus ou en décoration de plats.',
      imageKeywords: 'grenade rouge fruit',
    ),
    'papaye': FruitInfo(
      name: 'Papaye',
      description: 'Gros fruit tropical ovale, chair orange sucrée.',
      nutrition: '43 kcal/100g, riche en vitamines C et A',
      benefits: [
        'Aide à la digestion',
        'Anti-inflammatoire',
        'Bonne pour la peau',
        'Renforce l\'immunité',
      ],
      usage: 'Se mange fraîche, en smoothie ou en salade de fruits.',
      imageKeywords: 'papaye tropicale fruit',
    ),
    'litchi': FruitInfo(
      name: 'Litchi',
      description:
          'Petit fruit à coque rose rugueuse, chair blanche translucide.',
      nutrition: '66 kcal/100g, riche en vitamine C',
      benefits: [
        'Antioxydant',
        'Hydratant',
        'Bon pour la peau',
        'Rafraîchissant',
      ],
      usage: 'Se mange frais, en sirop ou dans les desserts asiatiques.',
      imageKeywords: 'litchi fruit',
    ),
    // Légumes courants
    'tomate': FruitInfo(
      name: 'Tomate',
      description:
          'Fruit rouge utilisé comme légume, juteux et légèrement acide.',
      nutrition: '18 kcal/100g, riche en lycopène et vitamine C',
      benefits: [
        'Antioxydant puissant',
        'Bon pour le cœur',
        'Protège la peau',
        'Hydratant',
      ],
      usage: 'Se mange crue en salade, cuite en sauce ou farcie.',
      imageKeywords: 'tomate rouge',
    ),
    'carotte': FruitInfo(
      name: 'Carotte',
      description: 'Légume-racine orange, croquant et légèrement sucré.',
      nutrition: '41 kcal/100g, très riche en bêta-carotène',
      benefits: [
        'Excellente pour la vue',
        'Bonne pour la peau',
        'Antioxydante',
        'Renforce l\'immunité',
      ],
      usage: 'Se mange crue, cuite, en jus ou en purée.',
      imageKeywords: 'carotte orange',
    ),
    'concombre': FruitInfo(
      name: 'Concombre',
      description: 'Légume allongé vert, très rafraîchissant et croquant.',
      nutrition: '16 kcal/100g, composé à 95% d\'eau',
      benefits: [
        'Très hydratant',
        'Faible en calories',
        'Rafraîchissant',
        'Bon pour la peau',
      ],
      usage: 'Se mange cru en salade, en tzatziki ou en pickles.',
      imageKeywords: 'concombre vert',
    ),
    'poivron': FruitInfo(
      name: 'Poivron',
      description:
          'Légume coloré (rouge, vert, jaune), croquant et légèrement sucré.',
      nutrition: '31 kcal/100g, très riche en vitamine C',
      benefits: [
        'Antioxydant',
        'Bon pour les yeux',
        'Renforce l\'immunité',
        'Faible en calories',
      ],
      usage: 'Se mange cru, grillé, farci ou en ratatouille.',
      imageKeywords: 'poivron coloré',
    ),
  };

  // Fruits pour l'immunité
  static const List<String> _immunityFruits = [
    'Orange',
    'Citron',
    'Kiwi',
    'Goyave',
    'Papaye',
    'Fraise',
    'Mangue',
  ];

  // Fruits pour l'énergie
  static const List<String> _energyFruits = [
    'Banane',
    'Mangue',
    'Raisin',
    'Dattes',
    'Abricot sec',
  ];

  // Fruits pour la digestion
  static const List<String> _digestionFruits = [
    'Papaye',
    'Ananas',
    'Pomme',
    'Poire',
    'Kiwi',
    'Prune',
  ];

  // Fruits faibles en calories
  static const List<String> _lowCalorieFruits = [
    'Pastèque',
    'Fraise',
    'Pamplemousse',
    'Melon',
    'Pêche',
  ];

  /// Définir le dernier fruit scanné (pour le contexte)
  void setLastScannedFruit(String fruit) {
    _lastScannedFruit = _normalizeFruitName(fruit);
  }

  /// Traiter une requête vocale selon les 6 règles
  AssistantResponse processQuery(String query) {
    // Règle 1: Interpréter le texte même avec erreurs
    final normalizedQuery = _normalizeQuery(query);

    // Règle 6: Vérifier si c'est dans le thème
    if (!_isInTheme(normalizedQuery)) {
      return AssistantResponse(
        text:
            "Je suis un assistant spécialisé dans les fruits et la nutrition. Je peux vous aider avec des informations sur les fruits, leurs bienfaits, des conseils nutritionnels ou des recettes. Comment puis-je vous aider ?",
        tts:
            "Je suis spécialisé dans les fruits et la nutrition. Comment puis-je vous aider ?",
      );
    }

    // Règle 3 & 5: Détecter le type de requête
    if (_isImageRequest(normalizedQuery)) {
      return _handleImageRequest(normalizedQuery);
    }

    if (_isDescriptionRequest(normalizedQuery)) {
      return _handleDescriptionRequest(normalizedQuery);
    }

    if (_isBenefitRequest(normalizedQuery)) {
      return _handleBenefitRequest(normalizedQuery);
    }

    if (_isRecipeRequest(normalizedQuery)) {
      return _handleRecipeRequest(normalizedQuery);
    }

    if (_isLastScannedRequest(normalizedQuery)) {
      return _handleLastScannedRequest();
    }

    if (_isListRequest(normalizedQuery)) {
      return _handleListRequest(normalizedQuery);
    }

    // Chercher un fruit mentionné
    final fruit = _extractFruit(normalizedQuery);
    if (fruit != null) {
      return _getFruitInfo(fruit);
    }

    // Réponse par défaut
    return AssistantResponse(
      text:
          "Je peux vous aider avec les fruits ! Demandez-moi par exemple : \"Quels sont les bienfaits de la pomme ?\" ou \"Quels fruits pour l'immunité ?\"",
      tts:
          "Je peux vous aider avec les fruits ! Demandez-moi les bienfaits d'un fruit ou des recommandations.",
    );
  }

  // === Normalisation (Règle 1) ===

  String _normalizeQuery(String query) {
    return query
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\sàâäéèêëïîôùûüç]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String _normalizeFruitName(String name) {
    // Enlever les numéros et normaliser
    return name
        .toLowerCase()
        .replaceAll(RegExp(r'\s*\d+$'), '')
        .replaceAll('_', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  // === Détection du thème (Règle 6) ===

  bool _isInTheme(String query) {
    final themeKeywords = [
      'fruit',
      'légume',
      'vitamine',
      'nutrition',
      'calorie',
      'santé',
      'bienfait',
      'manger',
      'recette',
      'scanner',
      'scanné',
      'identifier',
      'pomme',
      'banane',
      'orange',
      'fraise',
      'kiwi',
      'mangue',
      'ananas',
      'raisin',
      'cerise',
      'citron',
      'poire',
      'pêche',
      'abricot',
      'avocat',
      'pastèque',
      'melon',
      'framboise',
      'myrtille',
      'grenade',
      'papaye',
      'tomate',
      'carotte',
      'concombre',
      'poivron',
      'immunité',
      'énergie',
      'digestion',
      'calories',
      'montrer',
      'ressemble',
      'décrire',
      'expliquer',
      'quel',
      'bon',
      'bonne',
      'conseil',
      'aide',
      'aider',
    ];

    for (final keyword in themeKeywords) {
      if (query.contains(keyword)) return true;
    }

    // Si la requête est courte et semble être une commande générale
    if (query.split(' ').length <= 3) return true;

    return false;
  }

  // === Détection du type de requête (Règle 3 & 5) ===

  bool _isImageRequest(String query) {
    return query.contains('montre') ||
        query.contains('ressemble') ||
        query.contains('voir') ||
        query.contains('image') ||
        query.contains('photo') ||
        query.contains('apparence');
  }

  bool _isDescriptionRequest(String query) {
    return query.contains('décris') ||
        query.contains('décrire') ||
        query.contains('cest quoi') ||
        query.contains('quest ce') ||
        query.contains('parle moi');
  }

  bool _isBenefitRequest(String query) {
    return query.contains('bienfait') ||
        query.contains('bénéfice') ||
        query.contains('bon pour') ||
        query.contains('bonne pour') ||
        query.contains('avantage') ||
        query.contains('vertu') ||
        query.contains('santé');
  }

  bool _isRecipeRequest(String query) {
    return query.contains('recette') ||
        query.contains('cuisiner') ||
        query.contains('préparer') ||
        query.contains('faire avec');
  }

  bool _isLastScannedRequest(String query) {
    return query.contains('scanné') ||
        query.contains('scanner') ||
        query.contains('identifié') ||
        query.contains('viens de') ||
        query.contains('dernier fruit');
  }

  bool _isListRequest(String query) {
    return query.contains('quel') &&
        (query.contains('fruit') || query.contains('légume'));
  }

  // === Handlers pour chaque type de requête ===

  AssistantResponse _handleImageRequest(String query) {
    final fruit = _extractFruit(query);
    if (fruit != null && _fruitDatabase.containsKey(fruit)) {
      final info = _fruitDatabase[fruit]!;
      return AssistantResponse(
        text: "${info.name} : ${info.description}",
        image: info
            .imageKeywords, // L'app peut utiliser ça pour chercher une image
        tts: "${info.name}. ${info.description}",
      );
    }
    return AssistantResponse(
      text:
          "Quel fruit voulez-vous voir ? Dites par exemple : \"Montre-moi une mangue\".",
      tts: "Quel fruit voulez-vous voir ?",
    );
  }

  AssistantResponse _handleDescriptionRequest(String query) {
    final fruit = _extractFruit(query);
    if (fruit != null) {
      return _getFruitInfo(fruit, focusDescription: true);
    }
    return AssistantResponse(
      text: "Quel fruit voulez-vous que je décrive ?",
      tts: "Quel fruit voulez-vous que je décrive ?",
    );
  }

  AssistantResponse _handleBenefitRequest(String query) {
    final fruit = _extractFruit(query);
    if (fruit != null && _fruitDatabase.containsKey(fruit)) {
      final info = _fruitDatabase[fruit]!;
      final benefitsList = info.benefits.map((b) => "• $b").join("\n");
      return AssistantResponse(
        text: "Bienfaits de ${info.name} :\n$benefitsList",
        tts:
            "Les bienfaits de ${info.name} sont : ${info.benefits.join(', ')}.",
      );
    }
    return AssistantResponse(
      text: "De quel fruit voulez-vous connaître les bienfaits ?",
      tts: "De quel fruit voulez-vous connaître les bienfaits ?",
    );
  }

  AssistantResponse _handleRecipeRequest(String query) {
    final fruit = _extractFruit(query);
    if (fruit != null && _fruitDatabase.containsKey(fruit)) {
      final info = _fruitDatabase[fruit]!;
      return AssistantResponse(
        text: "Utilisations de ${info.name} :\n${info.usage}",
        tts: info.usage,
      );
    }
    return AssistantResponse(
      text: "Avec quel fruit voulez-vous une recette ?",
      tts: "Avec quel fruit voulez-vous une recette ?",
    );
  }

  AssistantResponse _handleLastScannedRequest() {
    if (_lastScannedFruit != null &&
        _fruitDatabase.containsKey(_lastScannedFruit)) {
      return _getFruitInfo(_lastScannedFruit!);
    }
    return AssistantResponse(
      text:
          "Aucun fruit n'a été scanné récemment. Utilisez la caméra pour scanner un fruit.",
      tts:
          "Aucun fruit scanné récemment. Utilisez la caméra pour scanner un fruit.",
    );
  }

  AssistantResponse _handleListRequest(String query) {
    if (query.contains('immunité') || query.contains('immunitaire')) {
      return AssistantResponse(
        text:
            "Fruits pour renforcer l'immunité :\n${_immunityFruits.map((f) => '• $f').join('\n')}\n\nCes fruits sont riches en vitamine C.",
        tts:
            "Pour l'immunité, je recommande : ${_immunityFruits.join(', ')}. Ils sont riches en vitamine C.",
      );
    }
    if (query.contains('énergie') || query.contains('énergétique')) {
      return AssistantResponse(
        text:
            "Fruits pour l'énergie :\n${_energyFruits.map((f) => '• $f').join('\n')}\n\nIdéaux avant le sport ou en cas de fatigue.",
        tts:
            "Pour l'énergie : ${_energyFruits.join(', ')}. Parfaits avant le sport.",
      );
    }
    if (query.contains('digestion') || query.contains('digestif')) {
      return AssistantResponse(
        text:
            "Fruits pour la digestion :\n${_digestionFruits.map((f) => '• $f').join('\n')}\n\nIls contiennent des enzymes digestives naturelles.",
        tts:
            "Pour la digestion : ${_digestionFruits.join(', ')}. Ils aident à bien digérer.",
      );
    }
    if (query.contains('régime') ||
        query.contains('maigrir') ||
        query.contains('calorie')) {
      return AssistantResponse(
        text:
            "Fruits faibles en calories :\n${_lowCalorieFruits.map((f) => '• $f').join('\n')}\n\nParfaits pour un régime léger.",
        tts:
            "Fruits légers : ${_lowCalorieFruits.join(', ')}. Peu caloriques et rafraîchissants.",
      );
    }
    return AssistantResponse(
      text:
          "Je peux vous conseiller des fruits pour : l'immunité, l'énergie, la digestion ou un régime. Que souhaitez-vous ?",
      tts:
          "Je peux conseiller des fruits pour l'immunité, l'énergie, la digestion ou un régime. Que souhaitez-vous ?",
    );
  }

  // === Extraction et info fruit ===

  String? _extractFruit(String query) {
    for (final fruit in _fruitDatabase.keys) {
      if (query.contains(fruit)) {
        return fruit;
      }
    }

    // Correspondances alternatives
    final aliases = {
      'apple': 'pomme',
      'banana': 'banane',
      'orange': 'orange',
      'strawberry': 'fraise',
      'grape': 'raisin',
      'cherry': 'cerise',
      'lemon': 'citron',
      'pear': 'poire',
      'peach': 'pêche',
      'mango': 'mangue',
      'pineapple': 'ananas',
      'watermelon': 'pastèque',
      'kiwi': 'kiwi',
      'avocado': 'avocat',
      'tomato': 'tomate',
      'carrot': 'carotte',
    };

    for (final entry in aliases.entries) {
      if (query.contains(entry.key)) {
        return entry.value;
      }
    }

    return null;
  }

  AssistantResponse _getFruitInfo(
    String fruitKey, {
    bool focusDescription = false,
  }) {
    final info = _fruitDatabase[fruitKey];
    if (info == null) {
      return AssistantResponse(
        text:
            "Je n'ai pas d'information sur ce fruit. Essayez avec un fruit courant comme pomme, banane ou orange.",
        tts: "Je n'ai pas d'information sur ce fruit.",
      );
    }

    // Règle 2: Réponse claire et adaptée
    final textBuffer = StringBuffer();
    textBuffer.writeln("🍎 ${info.name}");
    textBuffer.writeln();
    textBuffer.writeln("📝 ${info.description}");
    textBuffer.writeln();
    textBuffer.writeln("📊 Nutrition : ${info.nutrition}");
    textBuffer.writeln();
    textBuffer.writeln("✨ Bienfaits :");
    for (final benefit in info.benefits) {
      textBuffer.writeln("  • $benefit");
    }
    textBuffer.writeln();
    textBuffer.writeln("🍴 ${info.usage}");

    // TTS plus court
    final tts = focusDescription
        ? "${info.name}. ${info.description}"
        : "${info.name}. ${info.description} ${info.nutrition}. Principaux bienfaits : ${info.benefits.take(2).join(' et ')}.";

    return AssistantResponse(text: textBuffer.toString(), tts: tts);
  }
}

/// Informations sur un fruit
class FruitInfo {
  final String name;
  final String description;
  final String nutrition;
  final List<String> benefits;
  final String usage;
  final String imageKeywords;

  const FruitInfo({
    required this.name,
    required this.description,
    required this.nutrition,
    required this.benefits,
    required this.usage,
    required this.imageKeywords,
  });
}
