// lib/features/courses/blocks/match_block.dart
// Migrado: usa TranslationService

import 'package:flutter/material.dart';
import '../models/block.dart';
import '../services/translation_service.dart';
import '../providers/lesson_language_provider.dart';

class MatchBlockWidget extends StatefulWidget {
  final MatchBlock block;
  const MatchBlockWidget(this.block, {super.key});

  @override
  State<MatchBlockWidget> createState() => _MatchBlockWidgetState();
}

class _MatchBlockWidgetState extends State<MatchBlockWidget> {
  String? _selectedLeft;
  final Map<String, String?> _matches = {};
  bool _hasCompleted = false;
  late List<String> _rightItems;

  @override
  void initState() {
    super.initState();
    _rightItems = widget.block.pairs.map((p) => p.right).toList()..shuffle();
  }

  void _onLeftTap(String left) {
    if (_hasCompleted) return;
    setState(() => _selectedLeft = _selectedLeft == left ? null : left);
  }

  void _onRightTap(String right) {
    if (_selectedLeft == null || _hasCompleted) return;
    setState(() { _matches[_selectedLeft!] = right; _selectedLeft = null; });
    _checkCompletion();
  }

  void _checkCompletion() {
    if (_matches.length < widget.block.pairs.length) return;
    bool allCorrect = true;
    for (final pair in widget.block.pairs) {
      if (_matches[pair.left] != pair.right) { allCorrect = false; break; }
    }
    if (allCorrect) setState(() => _hasCompleted = true);
  }

  void _reset() {
    setState(() { _selectedLeft = null; _matches.clear(); _hasCompleted = false; _rightItems = widget.block.pairs.map((p) => p.right).toList()..shuffle(); });
  }

  String t(String key, String def) {
    final provider = LessonLanguageProvider.of(context);
    final langCode = provider?.displayLanguageCode ?? 'es';
    final lessonId = provider?.lessonId ?? 'match';
    return TranslationService().translate(lessonId, key, def, languageCode: langCode);
  }

  @override
  Widget build(BuildContext context) {
    // Suscribirse al provider para reconstruir cuando cambie el idioma
    LessonLanguageProvider.of(context);
    final theme = Theme.of(context);
    final block = widget.block;
    final progress = _matches.length;
    final total = block.pairs.length;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Row(children: [
                Icon(Icons.link, color: theme.colorScheme.primary, size: 24),
                const SizedBox(width: 8),
                Text(block.title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
              ]),
              Text('$progress/$total', style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
            ]),
            const SizedBox(height: 16),
            Divider(color: theme.colorScheme.outlineVariant),
            const SizedBox(height: 16),
            LinearProgressIndicator(value: progress / total, minHeight: 6, borderRadius: BorderRadius.circular(3), valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary)),
            const SizedBox(height: 20),
            if (!_hasCompleted)
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: block.pairs.map((pair) {
                        final isSelected = _selectedLeft == pair.left;
                        final isMatched = _matches.containsKey(pair.left);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            onTap: () => _onLeftTap(pair.left),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: isSelected ? theme.colorScheme.primary.withValues(alpha: 0.2) : isMatched ? Colors.green.withValues(alpha: 0.1) : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                                border: Border.all(color: isSelected ? theme.colorScheme.primary : isMatched ? Colors.green : theme.colorScheme.outlineVariant, width: 2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(pair.left, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600, color: isMatched ? Colors.green : null), textAlign: TextAlign.center),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      children: _rightItems.map((right) {
                        final isMatched = _matches.values.contains(right);
                        final canTap = _selectedLeft != null && !isMatched;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            onTap: canTap ? () => _onRightTap(right) : null,
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: isMatched ? Colors.green.withValues(alpha: 0.1) : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                                border: Border.all(color: isMatched ? Colors.green : theme.colorScheme.outlineVariant, width: 2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(right, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600, color: isMatched ? Colors.green : null, fontSize: canTap ? null : 14), textAlign: TextAlign.center),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            if (_hasCompleted)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.green)),
                child: Column(
                  children: [
                    const Icon(Icons.celebration, size: 48, color: Colors.green),
                    const SizedBox(height: 8),
                    Text(t('match-complete', '\u00a1Perfecto! Has emparejado todo correctamente.'), style: theme.textTheme.titleMedium?.copyWith(color: Colors.green, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton.icon(onPressed: _reset, icon: const Icon(Icons.refresh), label: Text(t('match-replay', 'Jugar de nuevo'))),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}