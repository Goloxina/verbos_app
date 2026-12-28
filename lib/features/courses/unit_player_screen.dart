// lib/features/courses/unit_player_screen.dart
// Migrado: usa TranslationService en lugar de if-else

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/auth/state/auth_state.dart';
import 'models/unit.dart';
import 'models/content_block.dart';
import 'models/content_type.dart';
import 'models/lesson_language.dart';
import 'services/translation_service.dart';
import 'widgets/lesson_language_toggle.dart';
import 'widgets/translatable_block_text.dart';

import 'firebase_exercises_screen.dart';
import 'providers/lesson_language_provider.dart';

class UnitPlayerScreen extends StatefulWidget {
  final Unit unit;
  const UnitPlayerScreen({super.key, required this.unit});

  @override
  State<UnitPlayerScreen> createState() => _UnitPlayerScreenState();
}

class _UnitPlayerScreenState extends State<UnitPlayerScreen> {
  LanguageCode _displayLanguage = LanguageCode.es;

  void setDisplayLanguage(LanguageCode language) {
    setState(() => _displayLanguage = language);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _recordStarted());
  }

  Future<void> _recordStarted() async {
    try {
      await context.read<AuthState>().markUnitStarted(
        courseId: widget.unit.courseId,
        unitId: widget.unit.id,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar el historial: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LessonLanguageProvider(
      lessonId: 'unit-${widget.unit.id}',
      displayLanguage: _displayLanguage,
      onLanguageChanged: setDisplayLanguage,
      child: _UnitPlayerContent(unit: widget.unit),
    );
  }
}

class _UnitPlayerContent extends StatefulWidget {
  final Unit unit;
  const _UnitPlayerContent({required this.unit});

  @override
  State<_UnitPlayerContent> createState() => _UnitPlayerContentState();
}

class _UnitPlayerContentState extends State<_UnitPlayerContent> {
  @override
  Widget build(BuildContext context) {
    // Suscribirse al provider para reconstruir cuando cambie el idioma
    final provider = LessonLanguageProvider.of(context);
    final langCode = provider?.displayLanguageCode ?? 'es';
    final theme = Theme.of(context);
    final unit = widget.unit;
    final unitName = unit.nameFor(langCode);
    final auth = context.watch<AuthState>();
    final isCompleted =
        auth.courseHistory.entryFor(unit.courseId)?.isUnitCompleted(unit.id) ??
        false;

    return Scaffold(
      appBar: AppBar(
        title: Text(unitName),
        elevation: 0,
        actions: [
          const LessonLanguageToggle(),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Ejercicios ya hechos',
            onPressed: () => _showReviewDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (unit.inductiveBlocks.isNotEmpty) ...[
              _buildSectionHeader(
                context,
                theme,
                TranslationService().translate(
                  'unit-${widget.unit.id}',
                  'inductive',
                  'Introducción inductiva',
                  languageCode: langCode,
                ),
                Icons.lightbulb_outline,
                theme.colorScheme.tertiary,
              ),
              const SizedBox(height: 12),
              ...unit.inductiveBlocks.map(
                (block) => _renderInductiveBlock(context, block, theme),
              ),
              const SizedBox(height: 24),
            ],
            if (unit.theoryBlocks.isNotEmpty) ...[
              _buildSectionHeader(
                context,
                theme,
                TranslationService().translate(
                  'unit-${widget.unit.id}',
                  'theory',
                  'Teoría',
                  languageCode: langCode,
                ),
                Icons.menu_book,
                theme.colorScheme.primary,
              ),
              const SizedBox(height: 12),
              ...unit.theoryBlocks.map(
                (block) => _renderTheoryBlock(context, block, theme),
              ),
              const SizedBox(height: 24),
            ],
            if (unit.exerciseGroups.isNotEmpty) ...[
              _buildSectionHeader(
                context,
                theme,
                TranslationService().translate(
                  'unit-${widget.unit.id}',
                  'exercises',
                  'Ejercicios',
                  languageCode: langCode,
                ),
                Icons.quiz,
                theme.colorScheme.secondary,
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FilledButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FirebaseExercisesScreen(
                              unit: unit,
                              languageCode: langCode,
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.play_arrow),
                        label: Text(
                          TranslationService().translate(
                            'unit-${widget.unit.id}',
                            'start-exercises',
                            'Comenzar ejercicios',
                            languageCode: langCode,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...unit.exerciseGroups.map(
                        (group) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                group.title,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (group.description?.isNotEmpty ?? false) ...[
                                const SizedBox(height: 4),
                                Text(
                                  group.description!,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                              const SizedBox(height: 4),
                              Text(
                                TranslationService()
                                    .translate(
                                      'unit-${widget.unit.id}',
                                      'exercise-count-label',
                                      '%d ejercicios',
                                      languageCode: langCode,
                                    )
                                    .replaceAll(
                                      '%d',
                                      group.exerciseCount.toString(),
                                    ),
                                style: theme.textTheme.labelSmall,
                              ),
                              const Divider(height: 24),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed: isCompleted ? null : () => _markCompleted(context),
                  icon: Icon(isCompleted ? Icons.check_circle : Icons.task_alt),
                  label: Text(
                    isCompleted
                        ? 'Unidad completada'
                        : 'Marcar unidad como completada',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _markCompleted(BuildContext context) async {
    try {
      await context.read<AuthState>().markUnitCompleted(
        courseId: widget.unit.courseId,
        unitId: widget.unit.id,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unidad completada')));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar el progreso: $error')),
      );
    }
  }

  Widget _buildSectionHeader(
    BuildContext context,
    ThemeData theme,
    String title,
    IconData icon,
    Color color,
  ) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _renderInductiveBlock(
    BuildContext ctx,
    ContentBlock block,
    ThemeData theme,
  ) {
    final defaultText =
        block.data['text'] as String? ?? block.data['content'] as String? ?? '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(
            alpha: 0.3,
          ),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  block.type.icon,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                TranslatableBlockText(
                  block: block,
                  style: 'title',
                  titleStyle: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (defaultText.isNotEmpty) ...[
              const SizedBox(height: 8),
              TranslatableBlockText(
                block: block,
                style: 'body',
                bodyStyle: theme.textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _renderTheoryBlock(
    BuildContext ctx,
    ContentBlock block,
    ThemeData theme,
  ) {
    final defaultText =
        block.data['text'] as String? ?? block.data['content'] as String? ?? '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(block.type.icon, size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              TranslatableBlockText(
                block: block,
                style: 'title',
                titleStyle: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (defaultText.isNotEmpty) ...[
            const SizedBox(height: 8),
            TranslatableBlockText(
              block: block,
              style: 'body',
              bodyStyle: theme.textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }

  void _showReviewDialog(BuildContext context) {
    final provider = LessonLanguageProvider.of(context);
    final currentLang = provider?.displayLanguageCode ?? 'es';
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          TranslationService().translate(
            'unit-${widget.unit.id}',
            'review-title',
            'Ejercicios ya hechos',
            languageCode: currentLang,
          ),
        ),
        content: Text(
          TranslationService().translate(
            'unit-${widget.unit.id}',
            'review-content',
            'Esta funcionalidad estará disponible próximamente.',
            languageCode: currentLang,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              TranslationService().translate(
                'unit-${widget.unit.id}',
                'close',
                'Cerrar',
                languageCode: currentLang,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
