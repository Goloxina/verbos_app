// lib/features/courses/models/exercise_difficulty.dart
//
// Niveles de dificultad para los ejercicios.
// Cada nivel da más puntos y los ejercicios son más complejos.

import 'package:flutter/material.dart';

/// Niveles de dificultad de ejercicios.
enum ExerciseDifficulty {
  easy,       // Fácil — menos puntos
  medium,     // Medio — más puntos
  hard,       // Difícil — aún más puntos
  hell,       // Infierno — los más difíciles, incluso fallan ejercicios de C1
}

extension ExerciseDifficultyX on ExerciseDifficulty {
  String get label => switch (this) {
        ExerciseDifficulty.easy => 'Fácil',
        ExerciseDifficulty.medium => 'Medio',
        ExerciseDifficulty.hard => 'Difícil',
        ExerciseDifficulty.hell => 'Infierno',
      };

  String get description => switch (this) {
        ExerciseDifficulty.easy => 'Ejercicios básicos para empezar',
        ExerciseDifficulty.medium => 'Ejercicios intermedios',
        ExerciseDifficulty.hard => 'Ejercicios avanzados',
        ExerciseDifficulty.hell => 'Los más difíciles, para expertos',
      };

  /// Puntos que da cada ejercicio en este nivel.
  int get points => switch (this) {
        ExerciseDifficulty.easy => 10,
        ExerciseDifficulty.medium => 20,
        ExerciseDifficulty.hard => 30,
        ExerciseDifficulty.hell => 50,
      };

  IconData get icon => switch (this) {
        ExerciseDifficulty.easy => Icons.emoji_events,
        ExerciseDifficulty.medium => Icons.star,
        ExerciseDifficulty.hard => Icons.workspace_premium,
        ExerciseDifficulty.hell => Icons.local_fire_department,
      };

  /// Color asociado al nivel.
  String get color => switch (this) {
        ExerciseDifficulty.easy => 'green',
        ExerciseDifficulty.medium => 'blue',
        ExerciseDifficulty.hard => 'orange',
        ExerciseDifficulty.hell => 'red',
      };
}
