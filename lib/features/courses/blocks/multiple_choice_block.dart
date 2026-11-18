// lib/features/courses/blocks/multiple_choice_block.dart
// Migrado: usa TranslationService

import 'package:flutter/material.dart';
import '../models/block.dart';
import '../services/translation_service.dart';
import '../providers/lesson_language_provider.dart';

class MultipleChoiceBlockWidget extends StatefulWidget {
  final MultipleChoiceBlock block;
  final Function(bool isCorrect)? onAnswered;
  const MultipleChoiceBlockWidget(this.block, {this.onAnswered, super.key});

  @override
  State<MultipleChoiceBlockWidget> createState() => _MultipleChoiceBlockWidgetState();
}

class _MultipleChoiceBlockWidgetState extends State<MultipleChoiceBlockWidget> {
  int? selectedIndex;

  void _checkAnswer(int index) {
    if (selectedIndex != null) return;
    final isCorrect = index == widget.block.correctIndex;
    setState(() => selectedIndex = index);
    widget.onAnswered?.call(isCorrect);
  }

  String t(String key, String def) {
    final provider = LessonLanguageProvider.of(context);
    final langCode = provider?.displayLanguageCode ?? 'es';
    final lessonId = provider?.lessonId ?? 'block';
    return TranslationService().translate(lessonId, key, def, languageCode: langCode);
  }

  @override
  Widget build(BuildContext context) {
    // Suscribirse al provider para reconstruir cuando cambie el idioma
    LessonLanguageProvider.of(context);
    final theme = Theme.of(context);
    final block = widget.block;
    final isCorrect = selectedIndex == block.correctIndex;
    final answered = selectedIndex != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(answered ? (isCorrect ? Icons.check_circle : Icons.cancel) : Icons.edit_note,
                    color: answered ? (isCorrect ? Colors.green : Colors.red) : theme.colorScheme.primary, size: 24),
                const SizedBox(width: 8),
                Text(t('exercise-label', 'Ejercicio'), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: theme.colorScheme.outlineVariant),
            const SizedBox(height: 16),
            Text(block.question, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            ...block.options.asMap().entries.map((entry) {
              final index = entry.key;
              final option = entry.value;
              final isSelected = index == selectedIndex;
              final isCorrectOption = index == block.correctIndex;
              Color? bgColor;
              Color? borderColor;
              IconData? statusIcon;
              if (answered) {
                if (isCorrectOption) { bgColor = Colors.green.withValues(alpha: 0.15); borderColor = Colors.green; statusIcon = Icons.check_circle; }
                else if (isSelected && !isCorrectOption) { bgColor = Colors.red.withValues(alpha: 0.15); borderColor = Colors.red; statusIcon = Icons.cancel; }
                else { bgColor = theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3); }
              } else { bgColor = theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5); }
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: answered ? null : () => _checkAnswer(index),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: bgColor, border: Border.all(color: borderColor ?? theme.colorScheme.outlineVariant, width: 2), borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        Container(width: 28, height: 28, decoration: BoxDecoration(color: borderColor ?? theme.colorScheme.primary.withValues(alpha: 0.1), shape: BoxShape.circle),
                          child: Center(child: Text(String.fromCharCode(65 + index), style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold, color: borderColor ?? theme.colorScheme.primary)))),
                        const SizedBox(width: 12),
                        Expanded(child: Text(option, style: theme.textTheme.bodyLarge?.copyWith(decoration: answered && isSelected && !isCorrectOption ? TextDecoration.lineThrough : null))),
                        if (answered) Icon(statusIcon, color: isCorrectOption ? Colors.green : Colors.red, size: 22),
                      ],
                    ),
                  ),
                ),
              );
            }),
            if (answered && block.explanation != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: isCorrect ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(isCorrect ? Icons.check_circle : Icons.info, color: isCorrect ? Colors.green : Colors.orange, size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text(block.explanation!, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface))),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}