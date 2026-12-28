import 'package:flutter/material.dart';

/// Chips de filtro reutilizables.
///
/// Muestra una fila de chips seleccionables para filtrar datos.
class FilterChipsWidget extends StatelessWidget {
  final List<FilterChipData> chips;
  final Set<String> selectedValues;
  final ValueChanged<String> onSelected;
  final ValueChanged<Set<String>>? onMultiSelected;
  final Color? selectedColor;

  const FilterChipsWidget({
    super.key,
    required this.chips,
    required this.selectedValues,
    required this.onSelected,
    this.onMultiSelected,
    this.selectedColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selectedColor ?? theme.colorScheme.primary;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: chips.map((chip) {
          final isSelected = selectedValues.contains(chip.value);
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(chip.label),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  onSelected(chip.value);
                }
              },
              selectedColor: color.withValues(alpha: 0.15),
              checkmarkColor: color,
              labelStyle: TextStyle(
                color: isSelected ? color : null,
                fontWeight: isSelected ? FontWeight.bold : null,
              ),
              side: BorderSide(
                color: isSelected ? color : theme.colorScheme.outline,
                width: isSelected ? 2 : 1,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Datos para un chip de filtro.
class FilterChipData {
  final String value;
  final String label;

  const FilterChipData({
    required this.value,
    required this.label,
  });
}
