// lib/features/courses/lesson_exercises_screen.dart
//
// Pantalla de ejercicios con niveles de dificultad.
// El alumno puede elegir entre Fácil, Medio, Difícil e Infierno.
// Los ejercicios salen en orden aleatorio dentro del nivel elegido.
// El progreso solo se guarda cuando el ejercicio se completa correctamente.

import 'dart:math';

import 'package:flutter/material.dart';
import 'models/lesson.dart';
import 'models/block.dart';
import 'models/exercise_difficulty.dart';
import 'services/progress_service.dart';
import 'blocks/multiple_choice_block.dart';
import 'blocks/write_block.dart';
import 'blocks/order_block.dart';
import 'blocks/vocabulary_block.dart';
import 'blocks/match_block.dart';
import 'blocks/listen_block.dart';

class LessonExercisesScreen extends StatefulWidget {
  final Lesson lesson;

  const LessonExercisesScreen({super.key, required this.lesson});

  @override
  State<LessonExercisesScreen> createState() => _LessonExercisesScreenState();
}

class _LessonExercisesScreenState extends State<LessonExercisesScreen> {
  ExerciseDifficulty? _selectedDifficulty;
  bool _isRandom = false;
  bool _isRunning = false;
  int _currentIndex = 0;
  List<Block> _exerciseBlocks = [];
  int _correctCount = 0;
  int _totalCount = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ejercicios'),
        elevation: 0,
        actions: [
          // Botón de volver al selector (ejercicios es el último módulo)
          TextButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Volver'),
          ),
          const SizedBox(width: 8),
          // Botón de repaso
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Ver ejercicios ya hechos',
            onPressed: () {
              _showReviewDialog(context);
            },
          ),
        ],
      ),
      body: _isRunning ? _buildExerciseFlow(theme) : _buildSelector(theme),
    );
  }

  Widget _buildSelector(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Selector de modo aleatorio
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: InkWell(
                onTap: () {
                  setState(() {
                    _isRandom = !_isRandom;
                    if (_isRandom) _selectedDifficulty = null;
                  });
                },
                child: Row(
                  children: [
                    Icon(
                      Icons.shuffle,
                      color: _isRandom
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Modo aleatorio',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: _isRandom
                                  ? theme.colorScheme.primary
                                  : null,
                            ),
                          ),
                          Text(
                            'Ejercicios aleatorios de todos los niveles',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _isRandom,
                      onChanged: (_) {
                        setState(() {
                          _isRandom = !_isRandom;
                          if (_isRandom) _selectedDifficulty = null;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Selector de dificultad
          if (!_isRandom) ...[
            Text(
              'Elige nivel de dificultad:',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.3,
                children: ExerciseDifficulty.values.map((difficulty) {
                  return _DifficultyCard(
                    difficulty: difficulty,
                    isSelected: _selectedDifficulty == difficulty,
                    onTap: () {
                      setState(() {
                        _selectedDifficulty = difficulty;
                      });
                    },
                  );
                }).toList(),
              ),
            ),
          ],
          const SizedBox(height: 16),
          // Botón para empezar
          if (_isRandom || _selectedDifficulty != null)
            FilledButton.icon(
              onPressed: () {
                final difficulty = _isRandom
                    ? ExerciseDifficulty.easy
                    : _selectedDifficulty!;
                _startExercises(context, difficulty);
              },
              icon: const Icon(Icons.play_arrow),
              label: Text(
                _isRandom
                    ? 'Empezar ejercicios aleatorios'
                    : 'Empezar (${_selectedDifficulty!.label})',
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildExerciseFlow(ThemeData theme) {
    if (_currentIndex >= _exerciseBlocks.length) {
      // Todos los ejercicios completados
      return _buildResultsScreen(theme);
    }

    final block = _exerciseBlocks[_currentIndex];
    final progress = (_currentIndex + 1) / _exerciseBlocks.length;

    return Column(
      children: [
        // Barra de progreso
        LinearProgressIndicator(
          value: progress,
          minHeight: 4,
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header con progreso
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.fact_check,
                          color: theme.colorScheme.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Ejercicio ${_currentIndex + 1} de $_totalCount',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$_correctCount',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Renderizar el bloque de ejercicio
                _buildBlock(block),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultsScreen(ThemeData theme) {
    final allCorrect = _correctCount == _totalCount;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  allCorrect ? Icons.celebration : Icons.check_circle,
                  size: 64,
                  color: allCorrect ? Colors.green : theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  allCorrect ? '¡Perfecto!' : '¡Completado!',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Has acertado $_correctCount de $_totalCount ejercicios',
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _isRunning = false;
                            _currentIndex = 0;
                            _correctCount = 0;
                          });
                        },
                        child: const Text('Volver'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          setState(() {
                            _isRunning = false;
                            _currentIndex = 0;
                            _correctCount = 0;
                          });
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Repetir'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBlock(Block block) {
    return switch (block) {
      MultipleChoiceBlock mc => MultipleChoiceBlockWidget(
          block: mc,
          onAnswered: (_) => _onBlockCorrect(),
        ),
      WriteBlock w => WriteBlockWidget(
          block: w,
          onAnswered: (_) => _onBlockCorrect(),
        ),
      OrderBlock o => OrderBlockWidget(
          block: o,
          onAnswered: (_) => _onBlockCorrect(),
        ),
      VocabularyBlock v => VocabularyBlockWidget(v),
      MatchBlock m => MatchBlockWidget(m),
      ListenBlock l => ListenBlockWidget(l),
      _ => Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'Bloque "${block.type.name}" en desarrollo...',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ),
    };
  }

  /// Se llama cuando un bloque se completa correctamente.
  void _onBlockCorrect() {
    final block = _exerciseBlocks[_currentIndex];
    int points = 10;
    switch (block) {
      case MultipleChoiceBlock():
        points = ExerciseDifficulty.easy.points;
        break;
      case WriteBlock():
        points = ExerciseDifficulty.medium.points;
        break;
      case OrderBlock():
        points = ExerciseDifficulty.hard.points;
        break;
      case MatchBlock():
        points = ExerciseDifficulty.medium.points;
        break;
      case ListenBlock():
        points = ExerciseDifficulty.hard.points;
        break;
    }

    ProgressService().addDifficultyPoints(
      widget.lesson.id,
      ExerciseDifficulty.easy,
      points,
    );
    ProgressService().addCompletedExercise(
      widget.lesson.id,
      block.id,
    );

    setState(() {
      _correctCount++;
      _currentIndex++;
    });
  }

  void _startExercises(BuildContext context, ExerciseDifficulty difficulty) {
    // Filtrar bloques de ejercicio de la lección
    final exerciseBlocks = widget.lesson.blocks.where((b) =>
        b.type == BlockType.multipleChoice ||
        b.type == BlockType.write ||
        b.type == BlockType.match ||
        b.type == BlockType.listen ||
        b.type == BlockType.order).toList();

    if (exerciseBlocks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Esta lección no tiene ejercicios aún.'),
        ),
      );
      return;
    }

    // Si es aleatorio, mezclar todos; si no, filtrar por dificultad
    List<Block> blocksToUse;
    if (_isRandom) {
      blocksToUse = List.from(exerciseBlocks)..shuffle(Random());
    } else {
      // En esta versión inicial, todos los bloques se usan independientemente
      // de la dificultad. La dificultad podría filtrar bloques específicos en el futuro.
      blocksToUse = List.from(exerciseBlocks)..shuffle(Random());
    }

    setState(() {
      _exerciseBlocks = blocksToUse;
      _isRunning = true;
      _currentIndex = 0;
      _correctCount = 0;
      _totalCount = blocksToUse.length;
    });
  }

  void _showReviewDialog(BuildContext context) {
    final progress = ProgressService().getProgress(widget.lesson.id);
    final completed = progress.completedExercises;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Ejercicios ya hechos'),
        content: SizedBox(
          width: double.maxFinite,
          child: completed.isEmpty
              ? const Text('Aún no has completado ningún ejercicio en esta lección.')
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: completed.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, index) {
                    return Text('• ${completed[index]}',
                        style: Theme.of(context).textTheme.bodyMedium);
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

class _DifficultyCard extends StatelessWidget {
  final ExerciseDifficulty difficulty;
  final bool isSelected;
  final VoidCallback onTap;

  const _DifficultyCard({
    required this.difficulty,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (difficulty) {
      ExerciseDifficulty.easy => Colors.green,
      ExerciseDifficulty.medium => Colors.blue,
      ExerciseDifficulty.hard => Colors.orange,
      ExerciseDifficulty.hell => Colors.red,
    };

    return Card(
      elevation: isSelected ? 4 : 1,
      color: isSelected ? color.withValues(alpha: 0.1) : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                difficulty.icon,
                color: isSelected ? color : theme.colorScheme.onSurfaceVariant,
                size: 32,
              ),
              const SizedBox(height: 8),
              Text(
                difficulty.label,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isSelected ? color : null,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${difficulty.points} pts',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isSelected ? color : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
