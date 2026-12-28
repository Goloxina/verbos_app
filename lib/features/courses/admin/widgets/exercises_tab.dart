import 'package:flutter/material.dart';
import '../../models/exercise.dart';
import '../../models/exercise_group.dart';
import '../../models/exercise_type.dart';

/// Tab de ejercicios.
class ExercisesTab extends StatelessWidget {
  final List<ExerciseGroup> groups;
  final List<Exercise> exercises;
  final VoidCallback onAddGroup;
  final ValueChanged<String> onAddExercise;
  final void Function(String groupId, String exerciseId) onEditExercise;
  final void Function(String groupId, String exerciseId) onRemoveExercise;
  final ValueChanged<String> onRemoveGroup;

  const ExercisesTab({
    super.key,
    required this.groups,
    required this.exercises,
    required this.onAddGroup,
    required this.onAddExercise,
    required this.onEditExercise,
    required this.onRemoveExercise,
    required this.onRemoveGroup,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text(
                'Ejercicios',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${groups.length} grupo${groups.length != 1 ? 's' : ''}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: groups.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.fitness_center_outlined,
                        size: 64,
                        color: theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Sin grupos de ejercicios',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: groups.length,
                  itemBuilder: (context, groupIndex) {
                    final group = groups[groupIndex];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ExpansionTile(
                        title: Text(
                          group.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${group.exerciseCount} ejercicio${group.exerciseCount != 1 ? 's' : ''}',
                          style: theme.textTheme.labelSmall,
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          onPressed: () => onRemoveGroup(group.id),
                          tooltip: 'Eliminar grupo',
                        ),
                        children: [
                          if (group.exerciseIds.isEmpty)
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Center(
                                child: Text(
                                  'Sin ejercicios en este grupo',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            )
                          else
                            ...group.exerciseIds.map((exerciseId) {
                              final exercise = _findExercise(exerciseId);
                              return ListTile(
                                leading: const Icon(
                                  Icons.fitness_center,
                                  size: 20,
                                ),
                                title: Text(
                                  exercise?.title ??
                                      exercise?.instructions ??
                                      'Ejercicio sin título',
                                ),
                                subtitle: Text(
                                  exercise?.type.label ?? 'Ejercicio pendiente',
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, size: 18),
                                      onPressed: () =>
                                          onEditExercise(group.id, exerciseId),
                                      tooltip: 'Editar',
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        size: 18,
                                      ),
                                      onPressed: () => onRemoveExercise(
                                        group.id,
                                        exerciseId,
                                      ),
                                      tooltip: 'Eliminar',
                                    ),
                                  ],
                                ),
                              );
                            }),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            child: FilledButton.icon(
                              onPressed: () => onAddExercise(group.id),
                              icon: const Icon(Icons.add),
                              label: const Text('Añadir ejercicio'),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: onAddGroup,
            icon: const Icon(Icons.add),
            label: const Text('Añadir grupo de ejercicios'),
          ),
        ),
      ],
    );
  }

  Exercise? _findExercise(String exerciseId) {
    for (final exercise in exercises) {
      if (exercise.id == exerciseId) return exercise;
    }
    return null;
  }
}
