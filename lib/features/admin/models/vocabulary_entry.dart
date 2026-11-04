// ===== TIPOS GRAMATICALES =====

enum PartOfSpeech {
  noun,
  verb,
  adjective,
  adverb,
  preposition,
  conjunction,
  pronoun,
  interjection,
  phrase,
}

extension PartOfSpeechX on PartOfSpeech {
  String get label {
    switch (this) {
      case PartOfSpeech.noun:
        return 'Sustantivo';
      case PartOfSpeech.verb:
        return 'Verbo';
      case PartOfSpeech.adjective:
        return 'Adjetivo';
      case PartOfSpeech.adverb:
        return 'Adverbio';
      case PartOfSpeech.preposition:
        return 'Preposición';
      case PartOfSpeech.conjunction:
        return 'Conjunción';
      case PartOfSpeech.pronoun:
        return 'Pronombre';
      case PartOfSpeech.interjection:
        return 'Interjección';
      case PartOfSpeech.phrase:
        return 'Locución';
    }
  }
}

// ===== GÉNERO =====

enum Gender {
  masculine,
  feminine,
  neutral,
  common,
  twoGender,
  noGender,
}

extension GenderX on Gender {
  String get label {
    switch (this) {
      case Gender.masculine:
        return 'Masculino';
      case Gender.feminine:
        return 'Femenino';
      case Gender.neutral:
        return 'Neutro';
      case Gender.common:
        return 'Común';
      case Gender.twoGender:
        return 'Dos géneros';
      case Gender.noGender:
        return 'Sin género';
    }
  }
}

// ===== NIVEL CEFR =====

enum CefrLevel {
  a1,
  a2,
  b1,
  b2,
  c1,
  c2,
}

extension CefrLevelX on CefrLevel {
  String get label => name.toUpperCase();

  String get colorLabel {
    switch (this) {
      case CefrLevel.a1:
        return 'A1';
      case CefrLevel.a2:
        return 'A2';
      case CefrLevel.b1:
        return 'B1';
      case CefrLevel.b2:
        return 'B2';
      case CefrLevel.c1:
        return 'C1';
      case CefrLevel.c2:
        return 'C2';
    }
  }
}

// ===== REGISTRO =====

enum WordRegister {
  formal,
  neutral,
  informal,
  colloquial,
  slang,
  literary,
  technical,
}

extension WordRegisterX on WordRegister {
  String get label {
    switch (this) {
      case WordRegister.formal:
        return 'Formal';
      case WordRegister.neutral:
        return 'Neutral';
      case WordRegister.informal:
        return 'Informal';
      case WordRegister.colloquial:
        return 'Coloquial';
      case WordRegister.slang:
        return 'Vulgarismo';
      case WordRegister.literary:
        return 'Literario';
      case WordRegister.technical:
        return 'Técnico';
    }
  }
}

// ===== TRADUCCIÓN =====

class Translation {
  String languageCode; // 'en', 'fr', 'de', 'it', etc.
  String text;
  bool isPrimary;

  Translation({
    required this.languageCode,
    required this.text,
    this.isPrimary = false,
  });

  Translation copyWith({
    String? languageCode,
    String? text,
    bool? isPrimary,
  }) {
    return Translation(
      languageCode: languageCode ?? this.languageCode,
      text: text ?? this.text,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'languageCode': languageCode,
      'text': text,
      'isPrimary': isPrimary,
    };
  }

  factory Translation.fromJson(Map<String, dynamic> json) {
    return Translation(
      languageCode: json['languageCode'] as String,
      text: json['text'] as String,
      isPrimary: json['isPrimary'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Translation &&
          runtimeType == other.runtimeType &&
          languageCode == other.languageCode &&
          text == other.text;

  @override
  int get hashCode => languageCode.hashCode ^ text.hashCode;
}

// ===== SIGNIFICADO =====

class Meaning {
  int order;
  String definition;
  List<String> synonyms;
  List<String> antonyms;

  Meaning({
    this.order = 0,
    required this.definition,
    List<String>? synonyms,
    List<String>? antonyms,
  })  : synonyms = synonyms ?? [],
        antonyms = antonyms ?? [];

  Meaning copyWith({
    int? order,
    String? definition,
    List<String>? synonyms,
    List<String>? antonyms,
  }) {
    return Meaning(
      order: order ?? this.order,
      definition: definition ?? this.definition,
      synonyms: synonyms ?? this.synonyms,
      antonyms: antonyms ?? this.antonyms,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'order': order,
      'definition': definition,
      'synonyms': synonyms,
      'antonyms': antonyms,
    };
  }

  factory Meaning.fromJson(Map<String, dynamic> json) {
    return Meaning(
      order: json['order'] as int? ?? 0,
      definition: json['definition'] as String,
      synonyms: (json['synonyms'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      antonyms: (json['antonyms'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Meaning &&
          runtimeType == other.runtimeType &&
          order == other.order &&
          definition == other.definition;

  @override
  int get hashCode => order.hashCode ^ definition.hashCode;
}

// ===== EJEMPLO =====

class Example {
  String sentence;
  String? translation;
  String? context;

  Example({
    required this.sentence,
    this.translation,
    this.context,
  });

  Example copyWith({
    String? sentence,
    String? translation,
    String? context,
  }) {
    return Example(
      sentence: sentence ?? this.sentence,
      translation: translation ?? this.translation,
      context: context ?? this.context,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sentence': sentence,
      'translation': translation,
      'context': context,
    };
  }

  factory Example.fromJson(Map<String, dynamic> json) {
    return Example(
      sentence: json['sentence'] as String,
      translation: json['translation'] as String?,
      context: json['context'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Example &&
          runtimeType == other.runtimeType &&
          sentence == other.sentence;

  @override
  int get hashCode => sentence.hashCode;
}

// ===== ENTRADA DE VOCABULARIO =====

class VocabularyEntry {
  final String id;
  String word;
  List<Translation> translations;
  List<Meaning> meanings;
  List<Example> examples;
  PartOfSpeech partOfSpeech;
  Gender? gender;
  WordRegister? register;
  List<String> tags;
  CefrLevel level;
  String categoryId;
  String? notes;
  DateTime createdAt;
  DateTime updatedAt;
  bool isApproved;

  VocabularyEntry({
    required this.id,
    required this.word,
    List<Translation>? translations,
    List<Meaning>? meanings,
    List<Example>? examples,
    this.partOfSpeech = PartOfSpeech.noun,
    this.gender,
    this.register,
    List<String>? tags,
    this.level = CefrLevel.a1,
    this.categoryId = '',
    this.notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isApproved = false,
  })  : translations = translations ?? [],
        meanings = meanings ?? [],
        examples = examples ?? [],
        tags = tags ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  VocabularyEntry copyWith({
    String? word,
    List<Translation>? translations,
    List<Meaning>? meanings,
    List<Example>? examples,
    PartOfSpeech? partOfSpeech,
    Gender? gender,
    WordRegister? register,
    List<String>? tags,
    CefrLevel? level,
    String? categoryId,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isApproved,
  }) {
    return VocabularyEntry(
      id: id,
      word: word ?? this.word,
      translations: translations ?? this.translations,
      meanings: meanings ?? this.meanings,
      examples: examples ?? this.examples,
      partOfSpeech: partOfSpeech ?? this.partOfSpeech,
      gender: gender ?? this.gender,
      register: register ?? this.register,
      tags: tags ?? this.tags,
      level: level ?? this.level,
      categoryId: categoryId ?? this.categoryId,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isApproved: isApproved ?? this.isApproved,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'word': word,
      'translations': translations.map((t) => t.toJson()).toList(),
      'meanings': meanings.map((m) => m.toJson()).toList(),
      'examples': examples.map((e) => e.toJson()).toList(),
      'partOfSpeech': partOfSpeech.name,
      'gender': gender?.name,
      'register': register?.name,
      'tags': tags,
      'level': level.name,
      'categoryId': categoryId,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isApproved': isApproved,
    };
  }

  factory VocabularyEntry.fromJson(Map<String, dynamic> json) {
    return VocabularyEntry(
      id: json['id'] as String,
      word: json['word'] as String,
      translations: (json['translations'] as List<dynamic>?)
              ?.map((e) => Translation.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      meanings: (json['meanings'] as List<dynamic>?)
              ?.map((e) => Meaning.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      examples: (json['examples'] as List<dynamic>?)
              ?.map((e) => Example.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      partOfSpeech: PartOfSpeech.values.firstWhere(
        (e) => e.name == json['partOfSpeech'],
        orElse: () => PartOfSpeech.noun,
      ),
      gender: json['gender'] != null
          ? Gender.values.firstWhere(
              (e) => e.name == json['gender'],
              orElse: () => Gender.noGender,
            )
          : null,
      register: json['register'] != null
          ? WordRegister.values.firstWhere(
              (e) => e.name == json['register'],
              orElse: () => WordRegister.neutral,
            )
          : null,
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          [],
      level: CefrLevel.values.firstWhere(
        (e) => e.name == json['level'],
        orElse: () => CefrLevel.a1,
      ),
      categoryId: json['categoryId'] as String? ?? '',
      notes: json['notes'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
      isApproved: json['isApproved'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VocabularyEntry && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'VocabularyEntry(id: $id, word: $word)';
}
