import 'exercise_type.dart';
import 'exercise_difficulty.dart';
import 'media_asset.dart';

/// Modelo de ejercicio interactivo.
///
/// Cada tipo de ejercicio tiene sus propios datos en [data].
/// Los campos generales (instrucciones, orden, dificultad) son comunes.
class Exercise {
  final String id;
  final ExerciseType type;
  int order;
  String? title;
  String instructions;
  bool enabled;
  ExerciseDifficulty difficulty;
  Map<String, dynamic> data; // Datos específicos según modelo
  MediaAsset? resource; // Recurso multimedia opcional
  String? explanation; // Explicación de la solución
  Map<String, Map<String, dynamic>> translations;

  Exercise({
    required this.id,
    required this.type,
    this.order = 0,
    this.title,
    this.instructions = '',
    this.enabled = true,
    this.difficulty = ExerciseDifficulty.easy,
    Map<String, dynamic>? data,
    this.resource,
    this.explanation,
    Map<String, Map<String, dynamic>>? translations,
  }) : data = data ?? {},
       translations = translations ?? {};

  Exercise copyWith({
    String? id,
    ExerciseType? type,
    int? order,
    String? title,
    String? instructions,
    bool? enabled,
    ExerciseDifficulty? difficulty,
    Map<String, dynamic>? data,
    MediaAsset? resource,
    String? explanation,
    Map<String, Map<String, dynamic>>? translations,
  }) {
    return Exercise(
      id: id ?? this.id,
      type: type ?? this.type,
      order: order ?? this.order,
      title: title ?? this.title,
      instructions: instructions ?? this.instructions,
      enabled: enabled ?? this.enabled,
      difficulty: difficulty ?? this.difficulty,
      data: data ?? this.data,
      resource: resource ?? this.resource,
      explanation: explanation ?? this.explanation,
      translations: translations ?? this.translations,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'order': order,
      'title': title,
      'instructions': instructions,
      'enabled': enabled,
      'difficulty': difficulty.name,
      'data': data,
      'resource': resource?.toJson(),
      'explanation': explanation,
      'translations': translations,
    };
  }

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'] as String,
      type: ExerciseType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ExerciseType.singleChoice,
      ),
      order: json['order'] as int? ?? 0,
      title: json['title'] as String?,
      instructions: json['instructions'] as String? ?? '',
      enabled: json['enabled'] as bool? ?? true,
      difficulty: ExerciseDifficulty.values.firstWhere(
        (e) => e.name == json['difficulty'],
        orElse: () => ExerciseDifficulty.easy,
      ),
      data: (json['data'] as Map<String, dynamic>?) ?? {},
      resource: json['resource'] != null
          ? MediaAsset.fromJson(json['resource'] as Map<String, dynamic>)
          : null,
      explanation: json['explanation'] as String?,
      translations: _parseTranslations(json['translations']),
    );
  }

  static Map<String, Map<String, dynamic>> _parseTranslations(dynamic value) {
    if (value is! Map) return {};
    return value.map(
      (language, translation) => MapEntry(
        language.toString(),
        translation is Map
            ? Map<String, dynamic>.from(translation)
            : <String, dynamic>{},
      ),
    );
  }

  Map<String, dynamic> translationFor(String languageCode) {
    return translations[languageCode] ?? {};
  }

  String titleFor(String languageCode) {
    return translationFor(languageCode)['title'] as String? ?? title ?? '';
  }

  String instructionsFor(String languageCode) {
    return translationFor(languageCode)['instructions'] as String? ??
        instructions;
  }

  String explanationFor(String languageCode) {
    return translationFor(languageCode)['explanation'] as String? ??
        explanation ??
        '';
  }

  Map<String, dynamic> dataFor(String languageCode) {
    final translatedData = translationFor(languageCode)['data'];
    if (translatedData is! Map) return data;
    return {...data, ...Map<String, dynamic>.from(translatedData)};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Exercise && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Exercise(id: $id, type: $type)';
}
