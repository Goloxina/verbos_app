// lib/features/courses/blocks/block_renderer.dart
//
// Switch principal que decide qué widget renderizar según el tipo de bloque.
// Cada tipo de bloque tiene su propio archivo en esta carpeta.

import 'package:flutter/material.dart';
import '../models/block.dart';
import 'grammar_block.dart';
import 'text_block.dart';
import 'video_block.dart';
import 'vocabulary_block.dart';
import 'multiple_choice_block.dart';
import 'write_block.dart';
import 'match_block.dart';
import 'listen_block.dart';
import 'order_block.dart';

/// Widget que renderiza cualquier tipo de bloque.
class BlockRenderer extends StatelessWidget {
  final Block block;

  const BlockRenderer({super.key, required this.block});

  @override
  Widget build(BuildContext context) {
    // Cada tipo de bloque tiene su propio widget.
    // Si añades un nuevo tipo, añádelo aquí y en el switch.
    return switch (block) {
      GrammarBlock() => GrammarBlockWidget(block as GrammarBlock),
      TextBlock() => TextBlockWidget(block as TextBlock),
      VideoBlock() => VideoBlockWidget(block as VideoBlock),
      VocabularyBlock() => VocabularyBlockWidget(block as VocabularyBlock),
      MultipleChoiceBlock() => MultipleChoiceBlockWidget(block: block as MultipleChoiceBlock),
      WriteBlock() => WriteBlockWidget(block: block as WriteBlock),
      MatchBlock() => MatchBlockWidget(block as MatchBlock),
      ListenBlock() => ListenBlockWidget(block as ListenBlock),
      OrderBlock() => OrderBlockWidget(block: block as OrderBlock),
      _ => const SizedBox.shrink(),
    };
  }
}
