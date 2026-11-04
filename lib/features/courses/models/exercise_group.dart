/// Grupo opcional de ejercicios dentro de una unidad.
///
/// Permite organizar ejercicios en secciones como:
/// "Ejercicios de reconocimiento", "Ejercicios de aplicación", etc.
class ExerciseGroup {
  final String id;
  String title;
  String? description;
  List<String> exerciseIds; // IDs de los ejercicios del grupo

  ExerciseGroup({
    required this.id,
    required this.title,
    this.description = '',
    List<String>? exerciseIds,
  }) : exerciseIds = exerciseIds ?? [];

  ExerciseGroup copyWith({
    String? id,
    String? title,
    String? description,
    List<String>? exerciseIds,
  }) {
    return ExerciseGroup(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      exerciseIds: exerciseIds ?? this.exerciseIds,
    );
  }

  int get exerciseCount => exerciseIds.length;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'exerciseIds': exerciseIds,
    };
  }

  factory ExerciseGroup.fromJson(Map<String, dynamic> json) {
    return ExerciseGroup(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      exerciseIds: (json['exerciseIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  void addExercise(String exerciseId) {
    if (!exerciseIds.contains(exerciseId)) {
      exerciseIds.add(exerciseId);
    }
  }

  void removeExercise(String exerciseId) {
    exerciseIds.remove(exerciseId);
  }

  bool hasExercise(String exerciseId) => exerciseIds.contains(exerciseId);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExerciseGroup && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
