// lib/features/courses/blocks/vocabulary_block.dart
//
// Bloque de vocabulario.
// Muestra una lista de palabras con su traducción y opcionalmente
// el género (m/f) y un ejemplo de uso.

import 'package:flutter/material.dart';
import '../models/block.dart';

class VocabularyBlockWidget extends StatelessWidget {
  final VocabularyBlock block;

  const VocabularyBlockWidget(this.block, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icono y título
            Row(
              children: [
                Icon(
                  Icons.translate,
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  block.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: theme.colorScheme.outlineVariant),
            const SizedBox(height: 16),
            // Lista de palabras
            ...block.items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Género (si existe)
                  if (item.gender != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: item.gender == 'm'
                            ? Colors.blue.withOpacity(0.15)
                            : Colors.purple.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.gender == 'm' ? 'm' : 'f',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: item.gender == 'm'
                              ? Colors.blue
                              : Colors.purple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  if (item.gender != null) const SizedBox(width: 12),
                  // Palabra y traducción
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.word,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          item.translation,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        // Ejemplo (si existe)
                        if (item.example != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            '"${item.example}"',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontStyle: FontStyle.italic,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }
}
