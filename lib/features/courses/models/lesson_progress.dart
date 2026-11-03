// lib/features/courses/models/lesson_progress.dart
//
// Modelo de progreso por lección.
// Guarda qué modos se han completado, puntuación y ejercicios realizados.

import 'dart:convert';
import 'lesson_mode.dart';
import 'exercise_difficulty.dart';

/// Estado de un modo específico dentro de una lección.
class ModeProgress {
  final bool completed; // ¿Se ha completado este modo?
  final bool unlocked; // ¿Está desbloqueado (accesible)?
  final int score; // Puntuación acumulada en este modo
  final DateTime? lastPlayed; // Última vez que se jugó

  const ModeProgress({
    required this.completed,
    required this.unlocked,
    this.score = 0,
    this.lastPlayed,
  });

  /// Modo bloqueado (no accesible).
  factory ModeProgress.locked() => const ModeProgress(
        completed: false,
        unlocked: false,
        score: 0,
        lastPlayed: null,
      );

  /// Modo desbloqueado (accesible pero no completado).
  factory ModeProgress.unlocked() => const ModeProgress(
        completed: false,
        unlocked: true,
        score: 0,
        lastPlayed: null,
      );

  Map<String, dynamic> toJson() {
    return {
      'completed': completed,
      'unlocked': unlocked,
      'score': score,
      'lastPlayed': lastPlayed?.millisecondsSinceEpoch,
    };
  }

  factory ModeProgress.fromJson(Map<String, dynamic> json) {
    // Manejar datos antiguos sin campo 'unlocked'
    final unlocked = json['unlocked'] as bool? ?? json['completed'] as bool;
    return ModeProgress(
      completed: json['completed'] as bool,
      unlocked: unlocked,
      score: json['score'] as int? ?? 0,
      lastPlayed: json['lastPlayed'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['lastPlayed'] as int)
          : null,
    );
  }
}

/// Progreso completo de una lección.
class LessonProgress {
  final String lessonId;
  final Map<LessonMode, ModeProgress> modes;
  final Map<ExerciseDifficulty, int> difficultyScores; // puntos por dificultad
  final List<String> completedExercises; // IDs de ejercicios completados

  LessonProgress({
    required this.lessonId,
    required this.modes,
    this.difficultyScores = const {},
    this.completedExercises = const [],
  });

  /// Crea un progreso nuevo con todos los modos bloqueados.
  factory LessonProgress.newProgress(String lessonId) {
    return LessonProgress(
      lessonId: lessonId,
      modes: {
        LessonMode.inductive: ModeProgress.locked(),
        LessonMode.theory: ModeProgress.locked(),
        LessonMode.exercises: ModeProgress.locked(),
      },
    );
  }

  /// ¿Está desbloqueado un modo?
  bool isModeUnlocked(LessonMode mode) {
    return modes[mode]?.unlocked ?? false;
  }

  /// ¿Se ha completado la introducción inductiva?
  bool get isInductiveCompleted =>
      modes[LessonMode.inductive]?.completed ?? false;

  /// Desbloquea la introducción inductiva.
  void completeInductive() {
    modes[LessonMode.inductive] = ModeProgress(
      completed: true,
      unlocked: true,
      lastPlayed: DateTime.now(),
    );
  }

  /// Desbloquea teoría y ejercicios cuando se completa inductiva.
  void unlockRemainingModes() {
    modes[LessonMode.theory] = ModeProgress.unlocked();
    modes[LessonMode.exercises] = ModeProgress.unlocked();
  }

  /// Marca un modo como completado y desbloquea los restantes.
  void completeMode(LessonMode mode) {
    modes[mode] = ModeProgress(
      completed: true,
      unlocked: true,
      lastPlayed: DateTime.now(),
    );
    // Si completa inductiva, desbloquea los demás
    if (mode == LessonMode.inductive) {
      unlockRemainingModes();
    }
  }

  /// Añade puntos a un nivel de dificultad.
  void addDifficultyPoints(ExerciseDifficulty difficulty, int points) {
    final current = difficultyScores[difficulty] ?? 0;
    difficultyScores[difficulty] = current + points;
  }

  /// Añade un ejercicio completado.
  void addCompletedExercise(String exerciseId) {
    if (!completedExercises.contains(exerciseId)) {
      completedExercises.add(exerciseId);
    }
  }

  /// Puntuación total acumulada.
  int get totalScore {
    return modes.values.fold(0, (sum, mode) => sum + mode.score) +
        difficultyScores.values.fold(0, (sum, score) => sum + score);
  }

  Map<String, dynamic> toJson() {
    return {
      'lessonId': lessonId,
      'modes': modes.map(
        (key, value) => MapEntry(key.name, value.toJson()),
      ),
      'difficultyScores': difficultyScores.map(
        (key, value) => MapEntry(key.name, value),
      ),
      'completedExercises': completedExercises,
    };
  }

  factory LessonProgress.fromJson(Map<String, dynamic> json) {
    final modesJson = json['modes'] as Map<String, dynamic>;
    final modes = <LessonMode, ModeProgress>{};

    for (final entry in modesJson.entries) {
      final mode = LessonMode.values.byName(entry.key);
      modes[mode] = ModeProgress.fromJson(entry.value as Map<String, dynamic>);
    }

    final diffJson = json['difficultyScores'] as Map<String, dynamic>? ?? {};
    final difficultyScores = <ExerciseDifficulty, int>{};
    for (final entry in diffJson.entries) {
      final difficulty = ExerciseDifficulty.values.byName(entry.key);
      difficultyScores[difficulty] = entry.value as int;
    }

    return LessonProgress(
      lessonId: json['lessonId'] as String,
      modes: modes,
      difficultyScores: difficultyScores,
      completedExercises:
          List<String>.from(json['completedExercises'] as List<dynamic>? ?? []),
    );
  }

  /// Convierte a JSON string.
  String toJsonString() => jsonEncode(toJson());

  /// Crea desde JSON string.
  factory LessonProgress.fromJsonString(String jsonString) {
    return LessonProgress.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
  }
}
