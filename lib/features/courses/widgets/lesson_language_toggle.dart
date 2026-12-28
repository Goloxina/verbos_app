import 'package:flutter/material.dart';

import '../models/lesson_language.dart';
import '../providers/lesson_language_provider.dart';

class LessonLanguageToggle extends StatelessWidget {
  const LessonLanguageToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = LessonLanguageProvider.of(context);
    if (provider == null) return const SizedBox.shrink();

    return PopupMenuButton<LanguageCode>(
      tooltip: 'Idioma de ayuda',
      onSelected: provider.onLanguageChanged,
      itemBuilder: (_) => LanguageCode.values
          .map(
            (language) => PopupMenuItem(
              value: language,
              child: Row(
                children: [
                  if (language == provider.displayLanguage)
                    const Icon(Icons.check, size: 18)
                  else
                    const SizedBox(width: 18),
                  const SizedBox(width: 8),
                  Text(language.label),
                ],
              ),
            ),
          )
          .toList(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language),
            const SizedBox(width: 4),
            Text(provider.displayLanguage.code.toUpperCase()),
          ],
        ),
      ),
    );
  }
}
