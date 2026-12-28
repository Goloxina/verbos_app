import 'package:flutter/material.dart';
import '../../models/exercise.dart';
import '../../models/exercise_group.dart';
import '../../models/exercise_type.dart';
import '../../models/exercise_difficulty.dart';

/// Widget de lista de ejercicios con reordenación.
///
/// Muestra ejercicios con controles para mover, editar, duplicar y eliminar.
class ExerciseListWidget extends StatelessWidget {
  final ExerciseGroup group;
  final List<Exercise> exercises;
  final VoidCallback onAddExercise;
  final ValueChanged<String> onEditExercise;
  final ValueChanged<String> onDuplicateExercise;
  final ValueChanged<String> onRemoveExercise;
  final ValueChanged<String> onMoveExercise;

  const ExerciseListWidget({
    super.key,
    required this.group,
    required this.exercises,
    required this.onAddExercise,
    required this.onEditExercise,
    required this.onDuplicateExercise,
    required this.onRemoveExercise,
    required this.onMoveExercise,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (exercises.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(
                Icons.fitness_center_outlined,
                size: 48,
                color: theme.colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.5,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Sin ejercicios',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Pulsa [+] para añadir un ejercicio',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: exercises.map((exercise) {
        final index = exercises.indexOf(exercise);
        return _ExerciseItem(
          exercise: exercise,
          index: index,
          canMoveUp: index > 0,
          canMoveDown: index < exercises.length - 1,
          onMoveUp: () => onMoveExercise(exercise.id),
          onMoveDown: () => onMoveExercise(exercise.id),
          onEdit: () => onEditExercise(exercise.id),
          onDuplicate: () => onDuplicateExercise(exercise.id),
          onRemove: () => onRemoveExercise(exercise.id),
          theme: theme,
        );
      }).toList(),
    );
  }
}

class _ExerciseItem extends StatelessWidget {
  final Exercise exercise;
  final int index;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onEdit;
  final VoidCallback onDuplicate;
  final VoidCallback onRemove;
  final ThemeData theme;

  const _ExerciseItem({
    required this.exercise,
    required this.index,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onEdit,
    required this.onDuplicate,
    required this.onRemove,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: exercise.enabled
                ? theme.colorScheme.primaryContainer
                : theme.colorScheme.surfaceContainerHighest,
            shape: BoxShape.circle,
          ),
          child: Icon(
            exercise.type.icon,
            size: 18,
            color: exercise.enabled
                ? theme.colorScheme.onPrimaryContainer
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
        title: Text(
          exercise.title ?? exercise.type.label,
          style: TextStyle(
            fontWeight: exercise.enabled ? FontWeight.w600 : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              exercise.instructions.isNotEmpty
                  ? exercise.instructions
                  : exercise.type.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Text(
                  exercise.difficulty.label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: _difficultyColor(exercise.difficulty),
                  ),
                ),
                if (!exercise.enabled) ...[
                  const SizedBox(width: 8),
                  Text(
                    'Deshabilitado',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_upward, size: 18),
              onPressed: canMoveUp ? onMoveUp : null,
              tooltip: 'Mover arriba',
            ),
            IconButton(
              icon: const Icon(Icons.arrow_downward, size: 18),
              onPressed: canMoveDown ? onMoveDown : null,
              tooltip: 'Mover abajo',
            ),
            IconButton(
              icon: const Icon(Icons.edit, size: 18),
              onPressed: onEdit,
              tooltip: 'Editar',
            ),
            IconButton(
              icon: const Icon(Icons.copy, size: 18),
              onPressed: onDuplicate,
              tooltip: 'Duplicar',
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 18),
              onPressed: onRemove,
              tooltip: 'Eliminar',
            ),
          ],
        ),
      ),
    );
  }

  Color _difficultyColor(ExerciseDifficulty difficulty) {
    switch (difficulty) {
      case ExerciseDifficulty.easy:
        return Colors.green;
      case ExerciseDifficulty.medium:
        return Colors.blue;
      case ExerciseDifficulty.hard:
        return Colors.orange;
      case ExerciseDifficulty.hell:
        return Colors.red;
    }
  }
}
