import 'package:flutter/material.dart';
import '../../models/content_block.dart';
import '../../models/content_type.dart';

/// Tab genérico para bloques de contenido (inductiva o teoría).
class ContentTab extends StatelessWidget {
  final List<ContentBlock> blocks;
  final bool isInductive;
  final VoidCallback onAdd;
  final ValueChanged<ContentBlock> onEdit;
  final ValueChanged<String> onRemove;
  final ValueChanged<List<ContentBlock>> onReorder;

  const ContentTab({super.key, 
    required this.blocks,
    required this.isInductive,
    required this.onAdd,
    required this.onEdit,
    required this.onRemove,
    required this.onReorder,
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
                isInductive ? 'Explicación inductiva' : 'Resumen gramatical',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${blocks.length} bloque${blocks.length != 1 ? 's' : ''}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: blocks.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isInductive ? Icons.lightbulb_outline : Icons.menu_book,
                        size: 64,
                        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isInductive
                            ? 'Sin bloques inductivos'
                            : 'Sin bloques de teoría',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: blocks.length,
                  onReorder: (oldIndex, newIndex) {
                    final newBlocks = List<ContentBlock>.from(blocks);
                    if (newIndex > oldIndex) newIndex--;
                    final item = newBlocks.removeAt(oldIndex);
                    newBlocks.insert(newIndex, item);
                    onReorder(newBlocks);
                  },
                  itemBuilder: (context, index) {
                    final block = blocks[index];
                    return Card(
                      key: ValueKey(block.id),
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: block.enabled
                                ? theme.colorScheme.primaryContainer
                                : theme.colorScheme.surfaceContainerHighest,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            block.type.icon,
                            size: 18,
                            color: block.enabled
                                ? theme.colorScheme.onPrimaryContainer
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        title: Text(
                          block.title ?? block.type.label,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          block.type.label,
                          style: theme.textTheme.labelSmall,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, size: 20),
                              onPressed: () => onEdit(block),
                              tooltip: 'Editar',
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20),
                              onPressed: () => onRemove(block.id),
                              tooltip: 'Eliminar',
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Añadir bloque'),
          ),
        ),
      ],
    );
  }
}
