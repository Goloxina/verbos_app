// ===== CATEGORÍA GRAMATICAL =====

class VocabularyCategory {
  final String id;
  String name;
  String description;
  String? icon; // nombre del icono de Flutter (ej: 'Icons.book')
  int sortOrder;
  bool isActive;

  VocabularyCategory({
    required this.id,
    required this.name,
    required this.description,
    this.icon,
    this.sortOrder = 0,
    this.isActive = true,
  });

  VocabularyCategory copyWith({
    String? name,
    String? description,
    String? icon,
    int? sortOrder,
    bool? isActive,
  }) {
    return VocabularyCategory(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'sortOrder': sortOrder,
      'isActive': isActive,
    };
  }

  factory VocabularyCategory.fromJson(Map<String, dynamic> json) {
    return VocabularyCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String?,
      sortOrder: json['sortOrder'] as int? ?? 0,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VocabularyCategory && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

// ===== CATEGORÍAS PREDEFINIDAS =====

List<VocabularyCategory> defaultCategories() {
  return [
    VocabularyCategory(
      id: 'cat-nouns',
      name: 'Sustantivos',
      description: 'Nombres de personas, animales, cosas, lugares, ideas',
      icon: 'Icons.category',
      sortOrder: 1,
    ),
    VocabularyCategory(
      id: 'cat-verbs',
      name: 'Verbos',
      description: 'Acciones, estados, procesos',
      icon: 'Icons.speed',
      sortOrder: 2,
    ),
    VocabularyCategory(
      id: 'cat-adjectives',
      name: 'Adjetivos',
      description: 'Cualidades, propiedades, estados',
      icon: 'Icons.format_paint',
      sortOrder: 3,
    ),
    VocabularyCategory(
      id: 'cat-adverbs',
      name: 'Adverbios',
      description: 'Modo, tiempo, lugar, cantidad, afirmación, negación',
      icon: 'Icons.edit',
      sortOrder: 4,
    ),
    VocabularyCategory(
      id: 'cat-prepositions',
      name: 'Preposiciones',
      description: 'De, a, en, con, sin, por, para, sobre, entre...',
      icon: 'Icons.link',
      sortOrder: 5,
    ),
    VocabularyCategory(
      id: 'cat-conjunctions',
      name: 'Conjunciones',
      description: 'Y, o, ni, pero, mas, sino, que, cuando...',
      icon: 'Icons.call_split',
      sortOrder: 6,
    ),
    VocabularyCategory(
      id: 'cat-pronouns',
      name: 'Pronombres',
      description: 'Personal, posesivo, demostrativo, indefinido...',
      icon: 'Icons.person',
      sortOrder: 7,
    ),
    VocabularyCategory(
      id: 'cat-phrases',
      name: 'Locuciones',
      description: 'Locuciones adverbiales, prepositivas, conjuntivas...',
      icon: 'Icons.format_quote',
      sortOrder: 8,
    ),
    VocabularyCategory(
      id: 'cat-interjections',
      name: 'Interjecciones',
      description: '¡Hola!, ¡Ay!, ¡Ola!, etc.',
      icon: 'Icons.campaign',
      sortOrder: 9,
    ),
    VocabularyCategory(
      id: 'cat-articles',
      name: 'Artículos',
      description: 'Definidos e indefinidos',
      icon: 'Icons.tag',
      sortOrder: 10,
    ),
  ];
}
