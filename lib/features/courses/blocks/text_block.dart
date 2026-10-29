// lib/features/courses/blocks/text_block.dart
//
// Bloque de texto libre: contenido informativo sin interacción.
// Se usa para introducciones, explicaciones generales, etc.

import 'package:flutter/material.dart';
import '../models/block.dart';

class TextBlockWidget extends StatelessWidget {
  final TextBlock block;

  const TextBlockWidget(this.block, {super.key});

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
            // Título del bloque
            Text(
              block.title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            // Separador visual
            Divider(color: theme.colorScheme.outlineVariant),
            const SizedBox(height: 12),
            // Contenido de texto
            Text(
              block.content,
              style: theme.textTheme.bodyLarge?.copyWith(
                height: 1.6, // Mejor legibilidad
              ),
            ),
          ],
        ),
      ),
    );
  }
}
