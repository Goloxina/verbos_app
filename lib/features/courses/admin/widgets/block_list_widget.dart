import 'package:flutter/material.dart';
import '../../services/course_service.dart';
import '../../models/content_block.dart';
import '../../models/content_type.dart';

/// Widget de lista de bloques de contenido con reordenación.
///
/// Muestra bloques con controles para mover, editar y eliminar.
class BlockListWidget extends StatelessWidget {
  final List<ContentBlock> blocks;
  final bool isInductive;
  final VoidCallback onAddBlock;
  final VoidCallback onEditBlock;
  final ValueChanged<int> onMoveBlock;
  final ValueChanged<String> onRemoveBlock;

  const BlockListWidget({
    super.key,
    required this.blocks,
    required this.isInductive,
    required this.onAddBlock,
    required this.onEditBlock,
    required this.onMoveBlock,
    required this.onRemoveBlock,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (blocks.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(
                Icons.add_circle_outline,
                size: 48,
                color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5),
              ),
              const SizedBox(height: 12),
              Text(
                'Sin bloques aún',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Pulsa [+] para añadir un bloque',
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
      children: blocks.asMap().entries.map((entry) {
        final index = entry.key;
        final block = entry.value;
        return _BlockItem(
          block: block,
          index: index,
          canMoveUp: index > 0,
          canMoveDown: index < blocks.length - 1,
          onMoveUp: () => onMoveBlock(index - 1),
          onMoveDown: () => onMoveBlock(index + 1),
          onEdit: onEditBlock,
          onRemove: () => onRemoveBlock(block.id),
          theme: theme,
        );
      }).toList(),
    );
  }
}

class _BlockItem extends StatelessWidget {
  final ContentBlock block;
  final int index;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onEdit;
  final VoidCallback onRemove;
  final ThemeData theme;

  const _BlockItem({
    required this.block,
    required this.index,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onEdit,
    required this.onRemove,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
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
          style: TextStyle(
            fontWeight: block.enabled ? FontWeight.w600 : null,
            decoration: block.enabled ? null : TextDecoration.lineThrough,
          ),
        ),
        subtitle: Text(
          block.type.label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: block.enabled ? null : theme.colorScheme.onSurfaceVariant,
          ),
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
              icon: const Icon(Icons.delete_outline, size: 18),
              onPressed: onRemove,
              tooltip: 'Eliminar',
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (block.title != null) ...[
                  Text(
                    'Título: ${block.title}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  'Datos: ${block.data.length} campos',
                  style: theme.textTheme.bodySmall,
                ),
                if (block.media != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '📎 Recurso multimedia',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
