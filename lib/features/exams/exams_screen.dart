import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';

class ExamsScreen extends StatefulWidget {
  const ExamsScreen({super.key});

  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Exámenes DELE / SIELE'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.workspace_premium), text: 'DELE'),
            Tab(icon: Icon(Icons.school), text: 'SIELE'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _ExamList(examType: ExamType.dele),
          _ExamList(examType: ExamType.siele),
        ],
      ),
    );
  }
}

class _ExamList extends StatelessWidget {
  final ExamType examType;

  const _ExamList({required this.examType});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final theme = Theme.of(context);
    final filtered = app.examModels
        .where((m) => m.examType == examType)
        .toList()
      ..sort((a, b) => a.level.index.compareTo(b.level.index));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: filtered.map((model) {
        final color = _cefrColor(model.level, theme);
        final isUnlocked = model.isUnlocked;
        final canUnlock = app.canUnlockExam(model);
        final lastScore = app.getExamScore(model.id);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isUnlocked
                ? () => _startExam(context, model)
                : () => _showUnlockDialog(context, model),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Indicador lateral de nivel
                  Container(
                    width: 4,
                    height: 60,
                    decoration: BoxDecoration(
                      color: isUnlocked ? color : theme.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Icono
                  Icon(
                    isUnlocked ? Icons.check_circle : Icons.lock_outline,
                    color: isUnlocked ? color : theme.colorScheme.outlineVariant,
                    size: 32,
                  ),
                  const SizedBox(width: 16),
                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          model.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: isUnlocked ? null : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          model.description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isUnlocked ? null : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            _CefrBadge(level: model.level, isUnlocked: isUnlocked, theme: theme),
                            const SizedBox(width: 8),
                            if (!isUnlocked)
                              Text(
                                '🔒 ${model.unlockCost} ejercicios',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: canUnlock ? Colors.green : theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            if (isUnlocked && lastScore != null) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Último: $lastScore%',
                                  style: theme.textTheme.labelSmall,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Flecha
                  if (isUnlocked)
                    Icon(
                      Icons.chevron_right,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  void _startExam(BuildContext context, ExamModel model) {
    // TODO: navegar a la pantalla de simulacro de examen
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Iniciando simulacro: ${model.title}'),
        action: SnackBarAction(
          label: 'Cerrar',
          onPressed: () {},
        ),
      ),
    );
  }

  void _showUnlockDialog(BuildContext context, ExamModel model) {
    final app = context.read<AppState>();
    final canUnlock = app.canUnlockExam(model);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(model.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(model.description),
            const SizedBox(height: 12),
            Text(
              'Necesitas completar ${model.unlockCost} ejercicios para desbloquear.',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Ejercicios completados: ${app.practicedVerbCount}',
              style: TextStyle(
                color: canUnlock ? Colors.green : null,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar'),
          ),
          FilledButton(
            onPressed: canUnlock
                ? () {
                    app.unlockExamModel(model.id);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('🎉 ¡${model.title} desbloqueado!'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                : null,
            child: const Text('Desbloquear'),
          ),
        ],
      ),
    );
  }

  Color _cefrColor(CefrLevel level, ThemeData theme) {
    switch (level) {
      case CefrLevel.a1: return const Color(0xFF81C784);
      case CefrLevel.a2: return const Color(0xFF4CAF50);
      case CefrLevel.b1: return const Color(0xFFFFEE58);
      case CefrLevel.b2: return const Color(0xFFFFA726);
      case CefrLevel.c1: return const Color(0xFFE57373);
      case CefrLevel.c2: return const Color(0xFFEF5350);
    }
  }
}

class _CefrBadge extends StatelessWidget {
  final CefrLevel level;
  final bool isUnlocked;
  final ThemeData theme;

  const _CefrBadge({
    required this.level,
    required this.isUnlocked,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final color = _cefrColor(level);
    final label = level.name.toUpperCase();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isUnlocked ? color.withOpacity(0.2) : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isUnlocked ? color : theme.colorScheme.outlineVariant,
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: isUnlocked ? color : theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Color _cefrColor(CefrLevel level) {
    switch (level) {
      case CefrLevel.a1: return const Color(0xFF81C784);
      case CefrLevel.a2: return const Color(0xFF4CAF50);
      case CefrLevel.b1: return const Color(0xFFFFEE58);
      case CefrLevel.b2: return const Color(0xFFFFA726);
      case CefrLevel.c1: return const Color(0xFFE57373);
      case CefrLevel.c2: return const Color(0xFFEF5350);
    }
  }
}
