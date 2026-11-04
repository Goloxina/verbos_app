// ===== LISTA DE VOCABULARIO =====

class VocabularyList {
  final String id;
  String name;
  String description;
  List<String> entryIds; // IDs de las entradas incluidas
  DateTime createdAt;
  DateTime updatedAt;

  VocabularyList({
    required this.id,
    required this.name,
    this.description = '',
    List<String>? entryIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : entryIds = entryIds ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  VocabularyList copyWith({
    String? name,
    String? description,
    List<String>? entryIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VocabularyList(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      entryIds: entryIds ?? this.entryIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  void addEntry(String entryId) {
    if (!entryIds.contains(entryId)) {
      entryIds.add(entryId);
    }
  }

  void removeEntry(String entryId) {
    entryIds.remove(entryId);
  }

  bool hasEntry(String entryId) => entryIds.contains(entryId);

  int get entryCount => entryIds.length;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'entryIds': entryIds,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory VocabularyList.fromJson(Map<String, dynamic> json) {
    return VocabularyList(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      entryIds: (json['entryIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VocabularyList && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
