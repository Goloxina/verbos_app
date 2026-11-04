import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';

class UnlockablesScreen extends StatelessWidget {
  const UnlockablesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Desbloqueables')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- Sección: Niveles CEFR ---
          _SectionHeader(
            title: 'Niveles CEFR',
            subtitle: 'Desbloquea nuevos niveles gramaticales y de vocabulario',
          ),
          const SizedBox(height: 8),
          ...CefrLevel.values.map((level) {
            final isUnlocked = app.isLevelUnlocked(level);
            final isNext = level == app.nextLevelToUnlock;
            return _LevelCard(
              level: level,
              isUnlocked: isUnlocked,
              isNext: isNext,
              theme: theme,
            );
          }),
          if (app.nextLevelToUnlock == null) ...[
            const SizedBox(height: 16),
            Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.celebration_outlined, color: Colors.amber),
                    const SizedBox(width: 8),
                    Text(
                      '¡Todos los niveles CEFR desbloqueados!',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 24),
          const Divider(height: 1),
          const SizedBox(height: 16),

          // --- Sección: Logros ---
          _SectionHeader(
            title: 'Logros',
            subtitle: 'Completa ejercicios para ganar insignias',
          ),
          const SizedBox(height: 8),
          _Achievement(
            icon: Icons.rocket_launch,
            title: 'Primer ejercicio',
            description: 'Completa tu primer ejercicio',
            unlocked: app.practicedVerbCount >= 1,
          ),
          _Achievement(
            icon: Icons.local_fire_department,
            title: 'Racha de 7 días',
            description: 'Practica 7 días seguidos',
            unlocked: app.practiceDays >= 7,
          ),
          _Achievement(
            icon: Icons.emoji_events,
            title: '100 ejercicios',
            description: 'Completa 100 ejercicios',
            unlocked: app.practicedVerbCount >= 100,
          ),
          _Achievement(
            icon: Icons.workspace_premium,
            title: 'Examen aprobado',
            description: 'Aprueba un examen DELE/SIELE',
            unlocked: false,
          ),
          _Achievement(
            icon: Icons.auto_awesome,
            title: 'Dominio total',
            description: 'Desbloquea todos los niveles CEFR',
            unlocked: app.nextLevelToUnlock == null,
          ),

          const SizedBox(height: 24),
          const Divider(height: 1),
          const SizedBox(height: 16),

          // --- Sección: Progreso ---
          _SectionHeader(
            title: 'Tu progreso',
            subtitle: '',
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _ProgressRow(
                    label: 'Ejercicios completados',
                    value: app.practicedVerbCount.toString(),
                    icon: Icons.check_circle_outline,
                  ),
                  const Divider(height: 1),
                  _ProgressRow(
                    label: 'Días consecutivos',
                    value: app.practiceDays.toString(),
                    icon: Icons.calendar_today,
                  ),
                  const Divider(height: 1),
                  _ProgressRow(
                    label: 'Verbos conocidos',
                    value: app.knownVerbs.length.toString(),
                    icon: Icons.star_outline,
                  ),
                  const Divider(height: 1),
                  _ProgressRow(
                    label: 'Exámenes desbloqueados',
                    value: '${app.examModels.where((m) => m.isUnlocked).length}/${app.examModels.length}',
                    icon: Icons.workspace_premium,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  const _SectionHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        if (subtitle.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

class _LevelCard extends StatelessWidget {
  final CefrLevel level;
  final bool isUnlocked;
  final bool isNext;
  final ThemeData theme;

  const _LevelCard({
    required this.level,
    required this.isUnlocked,
    required this.isNext,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final color = _cefrColor(level);
    final label = level.name.toUpperCase();
    final nextLevel = app.nextLevelToUnlock;
    final canUnlock = nextLevel == level;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 48,
              decoration: BoxDecoration(
                color: isUnlocked ? color : theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 16),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isUnlocked ? color.withOpacity(0.2) : theme.colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  label,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: isUnlocked ? color : theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nivel $label',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: isUnlocked ? null : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (isNext && !isUnlocked)
                    Text(
                      'Siguiente nivel — ${app.unlockCostForNextExam} ejercicios para desbloquear',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: canUnlock ? Colors.green : theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  if (isUnlocked)
                    Text(
                      'Desbloqueado',
                      style: theme.textTheme.labelSmall?.copyWith(color: color),
                    ),
                ],
              ),
            ),
            if (isNext && canUnlock)
              FilledButton.tonal(
                onPressed: () {
                  app.unlockLevel(level);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('🎉 ¡Nivel ${label} desbloqueado!'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                child: const Text('Desbloquear'),
              ),
            if (isUnlocked)
              const Icon(Icons.check_circle, color: Colors.green),
          ],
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

class _Achievement extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool unlocked;

  const _Achievement({
    required this.icon,
    required this.title,
    required this.description,
    required this.unlocked,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          icon,
          color: unlocked ? Colors.amber : theme.colorScheme.onSurfaceVariant,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: unlocked ? null : theme.colorScheme.onSurfaceVariant,
          ),
        ),
        subtitle: Text(description),
        trailing: unlocked
            ? const Icon(Icons.celebration_outlined, color: Colors.amber)
            : const Icon(Icons.lock_outline, color: Colors.grey),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _ProgressRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
