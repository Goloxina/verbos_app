// lib/features/courses/course_player.dart
//
// Pantalla principal para ver una lección.
// Muestra los bloques de forma modular con navegación entre ellos.
// Responsive: en móvil es scroll vertical, en tablet/PC tiene navegación lateral.

import 'package:flutter/material.dart';
import 'models/lesson.dart';
import 'models/block.dart';
import 'blocks/block_renderer.dart';

class CoursePlayer extends StatelessWidget {
  final Lesson lesson;

  const CoursePlayer({super.key, required this.lesson});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title),
        elevation: 0,
        actions: [
          // Barra de progreso
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Text(
              '${lesson.blockCount} bloques',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
      body: isWide
          ? _WideLayout(lesson: lesson)
          : _MobileLayout(lesson: lesson),
    );
  }
}

// ============================================================
// Layout para móvil: lista vertical simple
// ============================================================

class _MobileLayout extends StatelessWidget {
  final Lesson lesson;

  const _MobileLayout({required this.lesson});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // Cabecera de la lección
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lesson.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (lesson.description != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    lesson.description!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                // Barra de progreso
                LinearProgressIndicator(
                  value: 0, // Placeholder: sin tracking de progreso
                  minHeight: 4,
                  borderRadius: BorderRadius.circular(2),
                ),
              ],
            ),
          ),
        ),
        // Lista de bloques
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final block = lesson.blocks[index];
              return BlockRenderer(block: block);
            },
            childCount: lesson.blocks.length,
          ),
        ),
      ],
    );
  }
}

// ============================================================
// Layout para tablet/PC: navegación lateral + contenido
// ============================================================

class _WideLayout extends StatelessWidget {
  final Lesson lesson;

  const _WideLayout({required this.lesson});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Navegación lateral (tabla de contenidos)
        Container(
          width: 280,
          decoration: BoxDecoration(
            border: Border(
              right: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (lesson.description != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        lesson.description!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Divider(),
              // Lista de bloques como navegación
              Expanded(
                child: ListView(
                  children: lesson.blocks.asMap().entries.map((entry) {
                    final index = entry.key;
                    final block = entry.value;
                    return ListTile(
                      dense: true,
                      leading: Icon(_blockIcon(block.type)),
                      title: Text(
                        _blockTitle(block),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      onTap: () {
                        // Scroll al bloque (placeholder: scroll a la posición)
                        // En una implementación completa, usaríamos un PageController
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        // Contenido principal
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final block = lesson.blocks[index];
                    return BlockRenderer(block: block);
                  },
                  childCount: lesson.blocks.length,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Icono según tipo de bloque
  IconData _blockIcon(BlockType type) {
    return switch (type) {
      BlockType.grammar => Icons.menu_book,
      BlockType.video => Icons.play_circle_outline,
      BlockType.vocabulary => Icons.translate,
      BlockType.multipleChoice => Icons.edit_note,
      BlockType.write => Icons.edit,
      BlockType.match => Icons.link,
      BlockType.listen => Icons.headphones,
      BlockType.order => Icons.sort,
      BlockType.text => Icons.text_fields,
    };
  }

  /// Título corto para la navegación
  String _blockTitle(Block block) {
    return switch (block) {
      GrammarBlock(title: final title) => title,
      VideoBlock(title: final title) => title,
      VocabularyBlock(title: final title) => title,
      TextBlock(title: final title) => title,
      _ => 'Ejercicio',
    };
  }
}
