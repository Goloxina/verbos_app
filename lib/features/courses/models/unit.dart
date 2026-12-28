import 'unit_status.dart';
import 'content_block.dart';
import 'exercise_group.dart';
import 'exercise.dart';
import '../../../core/state/app_state.dart';

/// Modelo de unidad didáctica.
///
/// Una unidad tiene tres partes: explicación inductiva, resumen gramatical
/// y ejercicios. Puede tener vocabulario y temas gramaticales asociados.
class Unit {
  final String id;
  String name;
  Map<String, String> nameTranslations;
  String? description;
  int order;
  UnitStatus status;
  String courseId; // ID del curso al que pertenece
  bool isFreemium;

  // Las tres partes principales
  List<ContentBlock> inductiveBlocks;
  List<ContentBlock> theoryBlocks;
  List<ExerciseGroup> exerciseGroups;
  List<Exercise> exercises;

  // Relaciones con vocabulario y gramática
  List<String> vocabularyIds;
  List<String> grammarTopicIds;

  // Metadatos
  CefrLevel level;
  DateTime createdAt;
  DateTime updatedAt;

  Unit({
    required this.id,
    required this.name,
    Map<String, String>? nameTranslations,
    this.description,
    this.order = 0,
    this.status = UnitStatus.draft,
    required this.courseId,
    this.isFreemium = false,
    List<ContentBlock>? inductiveBlocks,
    List<ContentBlock>? theoryBlocks,
    List<ExerciseGroup>? exerciseGroups,
    List<Exercise>? exercises,
    List<String>? vocabularyIds,
    List<String>? grammarTopicIds,
    CefrLevel? level,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : nameTranslations = nameTranslations ?? {},
       inductiveBlocks = inductiveBlocks ?? [],
       theoryBlocks = theoryBlocks ?? [],
       exerciseGroups = exerciseGroups ?? [],
       exercises = exercises ?? [],
       vocabularyIds = vocabularyIds ?? [],
       grammarTopicIds = grammarTopicIds ?? [],
       level = level ?? CefrLevel.a1,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  Unit copyWith({
    String? name,
    Map<String, String>? nameTranslations,
    String? description,
    int? order,
    UnitStatus? status,
    String? courseId,
    bool? isFreemium,
    List<ContentBlock>? inductiveBlocks,
    List<ContentBlock>? theoryBlocks,
    List<ExerciseGroup>? exerciseGroups,
    List<Exercise>? exercises,
    List<String>? vocabularyIds,
    List<String>? grammarTopicIds,
    CefrLevel? level,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Unit(
      id: id,
      name: name ?? this.name,
      nameTranslations: nameTranslations ?? this.nameTranslations,
      description: description ?? this.description,
      order: order ?? this.order,
      status: status ?? this.status,
      courseId: courseId ?? this.courseId,
      isFreemium: isFreemium ?? this.isFreemium,
      inductiveBlocks: inductiveBlocks ?? this.inductiveBlocks,
      theoryBlocks: theoryBlocks ?? this.theoryBlocks,
      exerciseGroups: exerciseGroups ?? this.exerciseGroups,
      exercises: exercises ?? this.exercises,
      vocabularyIds: vocabularyIds ?? this.vocabularyIds,
      grammarTopicIds: grammarTopicIds ?? this.grammarTopicIds,
      level: level ?? this.level,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  /// Total de bloques de contenido (inductiva + teoría)
  int get contentBlockCount => inductiveBlocks.length + theoryBlocks.length;

  /// Total de ejercicios en todos los grupos
  int get exerciseCount =>
      exerciseGroups.fold<int>(0, (sum, g) => sum + g.exerciseIds.length);

  String nameFor(String languageCode) {
    return nameTranslations[languageCode] ?? name;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nameTranslations': nameTranslations,
      'description': description,
      'order': order,
      'status': status.name,
      'courseId': courseId,
      'isFreemium': isFreemium,
      'inductiveBlocks': inductiveBlocks.map((b) => b.toJson()).toList(),
      'theoryBlocks': theoryBlocks.map((b) => b.toJson()).toList(),
      'exerciseGroups': exerciseGroups.map((g) => g.toJson()).toList(),
      'exercises': exercises.map((e) => e.toJson()).toList(),
      'vocabularyIds': vocabularyIds,
      'grammarTopicIds': grammarTopicIds,
      'level': level.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Unit.fromJson(Map<String, dynamic> json) {
    return Unit(
      id: json['id'] as String,
      name: json['name'] as String,
      nameTranslations: _parseNameTranslations(json['nameTranslations']),
      description: json['description'] as String?,
      order: json['order'] as int? ?? 0,
      status: UnitStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => UnitStatus.draft,
      ),
      courseId: json['courseId'] as String? ?? '',
      isFreemium: json['isFreemium'] as bool? ?? false,
      inductiveBlocks:
          (json['inductiveBlocks'] as List<dynamic>?)
              ?.map((b) => ContentBlock.fromJson(b as Map<String, dynamic>))
              .toList() ??
          [],
      theoryBlocks:
          (json['theoryBlocks'] as List<dynamic>?)
              ?.map((b) => ContentBlock.fromJson(b as Map<String, dynamic>))
              .toList() ??
          [],
      exerciseGroups:
          (json['exerciseGroups'] as List<dynamic>?)
              ?.map((g) => ExerciseGroup.fromJson(g as Map<String, dynamic>))
              .toList() ??
          [],
      exercises:
          (json['exercises'] as List<dynamic>?)
              ?.map((e) => Exercise.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      vocabularyIds:
          (json['vocabularyIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      grammarTopicIds:
          (json['grammarTopicIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      level: CefrLevel.values.firstWhere(
        (e) => e.name == json['level'],
        orElse: () => CefrLevel.a1,
      ),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }

  static Map<String, String> _parseNameTranslations(dynamic value) {
    if (value is! Map) return {};
    return value.map(
      (language, name) => MapEntry(language.toString(), name.toString()),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Unit && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Unit(id: $id, name: $name)';
}
