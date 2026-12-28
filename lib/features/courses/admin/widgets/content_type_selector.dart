import 'package:flutter/material.dart';
import '../../models/content_type.dart';

/// Selector de tipo de bloque de contenido con búsqueda.
class ContentTypeSelector extends StatelessWidget {
  final ContentType? selectedType;
  final ValueChanged<ContentType> onSelected;

  const ContentTypeSelector({
    super.key,
    this.selectedType,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ExpansionTile(
      leading: Icon(Icons.auto_stories, color: theme.colorScheme.primary),
      title: Text(
        selectedType != null
            ? 'Tipo: ${selectedType!.label}'
            : 'Tipo de bloque',
        style: theme.textTheme.titleSmall,
      ),
      children: ContentType.values.map((type) {
        final isSelected = selectedType == type;
        return RadioListTile<ContentType>(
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
