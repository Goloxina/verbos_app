// lib/features/courses/services/progress_service.dart
//
// Servicio para gestionar el progreso del alumno.
// Los datos se persisten en shared_preferences.
// Notifica a los listeners cuando cambia el progreso.

import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/lesson_progress.dart';
import '../models/lesson_mode.dart';
import '../models/exercise_difficulty.dart';
import '../../../core/services/storage_service.dart';

const String _progressStorageKey = 'verbos_progress';

/// Servicio singleton para gestionar el progreso del alumno.
/// Los datos se guardan en almacenamiento local persistente.
/// Notifica a los listeners cuando el progreso cambia.
class ProgressService extends ChangeNotifier {
  static final ProgressService _instance = ProgressService._internal();
  factory ProgressService() => _instance;
  ProgressService._internal();

  /// Mapa de progreso por lección: lessonId → LessonProgress
  final Map<String, LessonProgress> _progress = {};

  bool _isLoaded = false;

  /// Carga el progreso guardado desde almacenamiento local.
  Future<void> loadProgress() async {
    if (_isLoaded) return;

    final jsonString = await StorageService().readSetting<String>(_progressStorageKey);
    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        final data = jsonDecode(jsonString) as Map<String, dynamic>;
        final lessons = data['lessons'] as List<dynamic>? ?? [];
        for (final lessonJson in lessons) {
          final lesson = LessonProgress.fromJsonString(
            jsonEncode(lessonJson),
          );
          _progress[lesson.lessonId] = lesson;
        }
      } catch (e) {
        // ignore: avoid_print
        debugPrint('Error loading progress: $e');
      }
    }
    _isLoaded = true;
  }

  /// Guarda el progreso actual en almacenamiento local.
  Future<void> saveProgress() async {
    final data = <String, dynamic>{
      'lessons': _progress.values.map((p) => p.toJson()).toList(),
    };
    await StorageService().saveSetting(_progressStorageKey, jsonEncode(data));
    notifyListeners();
  }

  /// Obtiene el progreso de una lección.
  /// Si no existe, crea uno nuevo.
  LessonProgress getProgress(String lessonId) {
    if (!_progress.containsKey(lessonId)) {
      _progress[lessonId] = LessonProgress.newProgress(lessonId);
    }
    return _progress[lessonId]!;
  }

  /// Marca un modo como completado y desbloquea los restantes.
  void completeMode(String lessonId, LessonMode mode) {
    final progress = getProgress(lessonId);
    progress.completeMode(mode);
    saveProgress();
  }

  /// Añade puntos a un nivel de dificultad.
  void addDifficultyPoints(String lessonId, ExerciseDifficulty difficulty, int points) {
    final progress = getProgress(lessonId);
    progress.addDifficultyPoints(difficulty, points);
    saveProgress();
  }

  /// Añade un ejercicio completado.
  void addCompletedExercise(String lessonId, String exerciseId) {
    final progress = getProgress(lessonId);
    progress.addCompletedExercise(exerciseId);
    saveProgress();
  }

  /// Obtiene todos los progresos.
  Map<String, LessonProgress> getAllProgress() => Map.unmodifiable(_progress);

  /// Reinicia el progreso de una lección.
  void resetProgress(String lessonId) {
    _progress.remove(lessonId);
    saveProgress();
  }

  /// Reinicia todo el progreso.
  void resetAll() {
    _progress.clear();
    saveProgress();
  }
}
