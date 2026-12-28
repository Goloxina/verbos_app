import 'package:flutter/material.dart';

/// Badge de estado para cursos y unidades.
///
/// Muestra el estado (borrador, publicado, archivado) con color.
class StatusBadge extends StatelessWidget {
  final String status;
  final bool isPublished;

  const StatusBadge({
    super.key,
    required this.status,
    this.isPublished = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Color color;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'published':
      case 'publicado':
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      case 'draft':
      case 'borrador':
        color = Colors.orange;
        icon = Icons.edit_outlined;
        break;
      case 'archived':
      case 'archivado':
        color = Colors.blue;
        icon = Icons.archive;
        break;
      default:
        color = theme.colorScheme.onSurfaceVariant;
        icon = Icons.help_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            isPublished ? 'Publicado' : status[0].toUpperCase() + status.substring(1),
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
