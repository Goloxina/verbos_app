// lib/features/courses/lesson_mode_selector.dart
//
// Pantalla que muestra los 3 modos de una lección:
// 1. Introducción inductiva (siempre disponible, obligatorio la primera vez)
// 2. Resumen gramatical (se desbloquea al completar inductiva)
// 3. Ejercicios (se desbloquea al completar inductiva)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/lesson.dart';
import 'models/lesson_mode.dart';
import 'services/progress_service.dart';
import 'lesson_inductive_screen.dart';
import 'lesson_theory_screen.dart';
import 'lesson_exercises_screen.dart';

class LessonModeSelector extends StatelessWidget {
  final Lesson lesson;

  const LessonModeSelector({super.key, required this.lesson});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title),
        elevation: 0,
        actions: [
          // Botón para resetear progreso
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Resetear progreso',
            onPressed: () {
              ProgressService().resetProgress(lesson.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Progreso reseteado')),
                );
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Descripción de la lección
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (lesson.description != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      lesson.description!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  // Puntuación total (con Consumer para reconstruir al cambiar)
                  Consumer<ProgressService>(
                    builder: (ctx, service, _) {
                      final progress = service.getProgress(lesson.id);
                      return Row(
                        children: [
                          Icon(
                            Icons.star,
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Puntuación total: ${progress.totalScore} pts',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Modo 1: Introducción inductiva
          _ModeCard(
            lessonId: lesson.id,
            mode: LessonMode.inductive,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LessonInductiveScreen(lesson: lesson),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          // Modo 2: Resumen gramatical
          _ModeCard(
            lessonId: lesson.id,
            mode: LessonMode.theory,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LessonTheoryScreen(lesson: lesson),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          // Modo 3: Ejercicios
          _ModeCard(
            lessonId: lesson.id,
            mode: LessonMode.exercises,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LessonExercisesScreen(lesson: lesson),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final String lessonId;
  final LessonMode mode;
  final VoidCallback onTap;

  const _ModeCard({
    required this.lessonId,
    required this.mode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<ProgressService>(
      builder: (ctx, service, _) {
        final progress = service.getProgress(lessonId);
        final modeProgress = progress.modes[mode]!;

        // El modo inductivo siempre está desbloqueado (es el primero)
        final alwaysUnlocked = mode == LessonMode.inductive;
        final unlocked = alwaysUnlocked || modeProgress.unlocked;

        return Card(
          child: InkWell(
            onTap: unlocked ? onTap : null,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Icono
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: unlocked
                          ? theme.colorScheme.primary.withValues(alpha: 0.1)
                          : theme.colorScheme.surfaceContainerHighest,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      unlocked ? mode.icon : Icons.lock,
                      color: unlocked
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mode.label,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: unlocked ? null : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          mode.description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (modeProgress.completed) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                size: 14,
                                color: Colors.green,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Completado',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: Colors.green,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Estado
                  if (!unlocked)
                    Text(
                      'Bloqueado',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  else if (modeProgress.completed)
                    Icon(
                      Icons.check_circle,
                      color: Colors.green,
                    )
                  else
                    Icon(
                      Icons.chevron_right,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
