// lib/features/courses/blocks/grammar_block.dart
//
// Bloque de explicación gramatical.
// Muestra título, explicación con formato y ejemplos de uso.

import 'package:flutter/material.dart';
import '../models/block.dart';

class GrammarBlockWidget extends StatelessWidget {
  final GrammarBlock block;

  const GrammarBlockWidget(this.block, {super.key});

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
                  Icons.menu_book,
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
            // Separador
            Divider(color: theme.colorScheme.outlineVariant),
            const SizedBox(height: 16),
            // Explicación (parsea **negrita** básica)
            _parseRichText(block.explanation, theme),
            // Ejemplos (si hay)
            if (block.examples.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                'Ejemplos:',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ...block.examples.map((example) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.format_quote,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        example,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
            ],
          ],
        ),
      ),
    );
  }

  /// Parsea texto básico con **negrita** usando RichText.
  Widget _parseRichText(String text, ThemeData theme) {
    // Dividimos el texto por ** para separar negrita de normal
    final parts = text.split(r'**');
    final spans = <TextSpan>[];

    for (var i = 0; i < parts.length; i++) {
      if (i % 2 == 1) {
        // Es negrita (entre ** **)
        spans.add(TextSpan(
          text: parts[i],
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ));
      } else {
        // Texto normal
        spans.add(TextSpan(
          text: parts[i],
          style: theme.textTheme.bodyLarge,
        ));
      }
    }

    return RichText(
      text: TextSpan(
        style: theme.textTheme.bodyLarge,
        children: spans,
      ),
      textAlign: TextAlign.start,
      softWrap: true,
    );
  }
}
