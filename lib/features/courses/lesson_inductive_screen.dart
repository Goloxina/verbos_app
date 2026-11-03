// lib/features/courses/lesson_inductive_screen.dart
//
// Pantalla de introducción inductiva.
// El alumno descubre la regla gramatical con ejercicios guiados.
// Tras 5 segundos aparece un botón para saltar la introducción.
// Al completar/saltar, se desbloquean los demás modos y aparece un botón
// para ir al siguiente módulo.

import 'dart:async';

import 'package:flutter/material.dart';
import 'models/lesson.dart';
import 'models/lesson_mode.dart';
import 'services/progress_service.dart';
import 'lesson_theory_screen.dart';
import 'lesson_exercises_screen.dart';

class LessonInductiveScreen extends StatefulWidget {
  final Lesson lesson;

  const LessonInductiveScreen({super.key, required this.lesson});

  @override
  State<LessonInductiveScreen> createState() => _LessonInductiveScreenState();
}

class _LessonInductiveScreenState extends State<LessonInductiveScreen> {
  bool _completed = false;
  bool _skipped = false;
  bool _showSkipButton = false;
  int _countdown = 5;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Iniciar cuenta regresiva para mostrar botón de saltar
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _countdown--;
        if (_countdown <= 0) {
          _showSkipButton = true;
          timer.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _completeAndUnlock() {
    setState(() {
      _completed = true;
    });

    // Desbloquear los demás modos
    ProgressService().completeMode(widget.lesson.id, LessonMode.inductive);
  }

  void _skipAndUnlock() {
    setState(() {
      _skipped = true;
    });

    // Desbloquear los demás modos
    ProgressService().completeMode(widget.lesson.id, LessonMode.inductive);
  }

  /// Navega al siguiente módulo disponible dentro de la lección.
  void _goToNextMode(BuildContext ctx) {
    final progress = ProgressService().getProgress(widget.lesson.id);
    final modeProgress = progress.modes;

    // Priorizar teoría si no está completada
    if (modeProgress[LessonMode.theory]?.completed == false) {
      Navigator.of(ctx).pushReplacement(
        MaterialPageRoute(
          builder: (_) => LessonTheoryScreen(lesson: widget.lesson),
        ),
      );
    } else if (modeProgress[LessonMode.exercises]?.completed == false) {
      Navigator.of(ctx).pushReplacement(
        MaterialPageRoute(
          builder: (_) => LessonExercisesScreen(lesson: widget.lesson),
        ),
      );
    } else {
      // Todos los módulos completados, volver al selector
      Navigator.of(ctx).pop();
    }
  }

  /// ¿Hay algún módulo desbloqueado y no completado para navegar?
  bool _hasNextMode() {
    final progress = ProgressService().getProgress(widget.lesson.id);
    final modeProgress = progress.modes;
    return modeProgress[LessonMode.theory]?.unlocked == true ||
        modeProgress[LessonMode.exercises]?.unlocked == true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        // Si el usuario sale sin completar ni saltar, guardar como saltado
        if (!_completed && !_skipped) {
          _skipAndUnlock();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Introducción inductiva'),
          elevation: 0,
          actions: [
            // Botón "Siguiente módulo" (aparece tras completar/saltar)
            if ((_completed || _skipped) && _hasNextMode())
              TextButton.icon(
                onPressed: () => _goToNextMode(context),
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Siguiente módulo'),
              ),
            const SizedBox(width: 8),
            // Botón de saltar (aparece tras 5 segundos, solo si no completado)
            if (_showSkipButton && !_completed && !_skipped)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: TextButton(
                  onPressed: _skipAndUnlock,
                  child: Text(
                    'Saltar ($_countdown)',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Explicación inductiva
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.lightbulb_outline,
                            color: theme.colorScheme.primary,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Descubre la regla',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Observa los ejemplos e intenta descubrir cuándo se usa cada artículo en español.',
                        style: theme.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 16),
                      // Ejemplos interactivos
                      _buildExample(
                        '___ casa es grande.',
                        'La casa es grande.',
                        'casa = femenino → usamos "la"',
                      ),
                      const SizedBox(height: 12),
                      _buildExample(
                        '___ perro es simpático.',
                        'El perro es simpático.',
                        'perro = masculino → usamos "el"',
                      ),
                      const SizedBox(height: 12),
                      _buildExample(
                        '___ gatos duermen mucho.',
                        'Los gatos duermen mucho.',
                        'gatos = masculino plural → usamos "los"',
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              // Botón para completar
              if (!_completed && !_skipped)
                FilledButton.icon(
                  onPressed: _completeAndUnlock,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('He descubierto la regla'),
                )
              else if (_skipped)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.arrow_forward, size: 48, color: Colors.orange),
                      const SizedBox(height: 12),
                      Text(
                        '¡Introducción saltada! +50 pts',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Puedes volver a ver la introducción más tarde si quieres.',
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.celebration, size: 48, color: Colors.green),
                      const SizedBox(height: 12),
                      Text(
                        '¡Completado! +100 pts',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ahora puedes acceder al resumen gramatical y a los ejercicios.',
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExample(
    String exercise,
    String answer,
    String explanation,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            exercise,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            answer,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            explanation,
            style: theme.textTheme.bodySmall?.copyWith(
              fontStyle: FontStyle.italic,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
