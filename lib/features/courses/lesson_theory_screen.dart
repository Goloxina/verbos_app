// lib/features/courses/lesson_theory_screen.dart
//
// Pantalla de resumen gramatical formal.
// Explicación condensada de la regla gramatical.

import 'package:flutter/material.dart';
import 'models/lesson.dart';
import 'models/lesson_mode.dart';
import 'services/progress_service.dart';
import 'lesson_exercises_screen.dart';

class LessonTheoryScreen extends StatelessWidget {
  final Lesson lesson;

  const LessonTheoryScreen({super.key, required this.lesson});

  /// Navega al siguiente módulo disponible dentro de la lección.
  void _goToNextMode(BuildContext ctx) {
    final progress = ProgressService().getProgress(lesson.id);
    final modeProgress = progress.modes;

    // Ir a ejercicios si no está completado
    if (modeProgress[LessonMode.exercises]?.completed == false) {
      Navigator.of(ctx).pushReplacement(
        MaterialPageRoute(
          builder: (_) => LessonExercisesScreen(lesson: lesson),
        ),
      );
    } else {
      // Todos completados, volver al selector
      Navigator.of(ctx).pop();
    }
  }

  /// ¿Hay ejercicios disponibles para navegar?
  bool _hasNextMode() {
    final progress = ProgressService().getProgress(lesson.id);
    return progress.modes[LessonMode.exercises]?.unlocked == true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resumen gramatical'),
        elevation: 0,
        actions: [
          // Botón "Siguiente módulo" (aparece si hay ejercicios desbloqueados)
          if (_hasNextMode())
            TextButton.icon(
              onPressed: () => _goToNextMode(context),
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Siguiente módulo'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.menu_book,
                          color: theme.colorScheme.primary,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Teoría',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Aquí iría la explicación gramatical formal
                    Text(
                      'Los artículos definidos en español:',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildTheoryRow(context, 'Masculino singular', 'el'),
                    _buildTheoryRow(context, 'Femenino singular', 'la'),
                    _buildTheoryRow(context, 'Masculino plural', 'los'),
                    _buildTheoryRow(context, 'Femenino plural', 'las'),
                    const SizedBox(height: 16),
                    Text(
                      'Los artículos indefinidos:',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildTheoryRow(context, 'Masculino singular', 'un'),
                    _buildTheoryRow(context, 'Femenino singular', 'una'),
                    _buildTheoryRow(context, 'Masculino plural', 'unos'),
                    _buildTheoryRow(context, 'Femenino plural', 'unas'),
                    const SizedBox(height: 16),
                    Text(
                      'Regla general: El artículo concuerda en género y número con el sustantivo.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTheoryRow(BuildContext context, String label, String article) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              article,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
