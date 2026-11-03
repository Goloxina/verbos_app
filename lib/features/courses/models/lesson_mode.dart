// lib/features/courses/models/lesson_mode.dart
//
// Los 3 modos disponibles para cada lección gramatical.

import 'package:flutter/material.dart';

/// Modos de una lección gramatical.
enum LessonMode {
  inductive,   // Introducción inductiva (obligatoria la primera vez)
  theory,      // Resumen gramatical formal
  exercises,   // Ejercicios con niveles de dificultad
}

extension LessonModeX on LessonMode {
  String get label => switch (this) {
        LessonMode.inductive => 'Introducción inductiva',
        LessonMode.theory => 'Resumen gramatical',
        LessonMode.exercises => 'Ejercicios',
      };

  String get description => switch (this) {
        LessonMode.inductive => 'Descubre la regla con ejercicios guiados',
        LessonMode.theory => 'Explicación formal y condensada',
        LessonMode.exercises => 'Practica con ejercicios de distintos niveles',
      };

  IconData get icon => switch (this) {
        LessonMode.inductive => Icons.lightbulb_outline,
        LessonMode.theory => Icons.menu_book,
        LessonMode.exercises => Icons.fitness_center,
      };
}
