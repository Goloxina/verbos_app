import 'package:flutter/material.dart';
import '../../models/exercise_type.dart';

/// Selector de tipo de ejercicio con búsqueda.
class ExerciseTypeSelector extends StatelessWidget {
  final ExerciseType? selectedType;
  final ValueChanged<ExerciseType> onSelected;

  const ExerciseTypeSelector({
    super.key,
    this.selectedType,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ExpansionTile(
      leading: Icon(Icons.quiz, color: theme.colorScheme.primary),
      title: Text(
        selectedType != null
            ? 'Tipo: ${selectedType!.label}'
            : 'Tipo de ejercicio',
        style: theme.textTheme.titleSmall,
      ),
      children: ExerciseType.values.map((type) {
        final isSelected = selectedType == type;
        return RadioListTile<ExerciseType>(
          dense: true,
          value: type,
          groupValue: selectedType,
          onChanged: (v) {
            if (v != null) onSelected(v);
          },
          title: Text(type.label),
          secondary: Icon(type.icon, size: 20, color: theme.colorScheme.primary),
          selected: isSelected,
          selectedTileColor: theme.colorScheme.primary.withValues(alpha: 0.1),
        );
      }).toList(),
    );
  }
}
