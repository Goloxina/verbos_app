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
          // --- Sección: Logros ---
          _SectionHeader(
            title: 'Logros',
            subtitle: 'Insignias por completar objetivos',
          ),
          const SizedBox(height: 8),
          ...app.achievements.map((achievement) {
            final unlocked = app.isAchievementUnlocked(achievement.id);
            return _AchievementCard(
              icon: achievement.icon,
              title: achievement.title,
              description: achievement.description,
              unlocked: unlocked,
              theme: theme,
            );
          }),

          const SizedBox(height: 24),
          const Divider(height: 1),
          const SizedBox(height: 16),

          // --- Sección: Videos ---
          _SectionHeader(
            title: 'Videos',
            subtitle: 'Contenido audiovisual para practicar',
          ),
          const SizedBox(height: 8),
          ...app.unlockableVideos.map((video) {
            final isUnlocked = app.isVideoUnlocked(video.id);
            final canUnlock = app.canUnlockVideo(video);
            return _UnlockableCard(
              icon: video.icon,
              color: video.color,
              title: video.title,
              description: video.description,
              isUnlocked: isUnlocked,
              unlockCost: video.unlockCost,
              canUnlock: canUnlock,
              onUnlock: () => app.unlockVideo(video.id),
              theme: theme,
            );
          }),

          const SizedBox(height: 24),
          const Divider(height: 1),
          const SizedBox(height: 16),

          // --- Sección: Recetas ---
          _SectionHeader(
            title: 'Recetas',
            subtitle: 'Aprende vocabulario con recetas españolas',
          ),
          const SizedBox(height: 8),
          ...app.unlockableRecipes.map((recipe) {
            final isUnlocked = app.isRecipeUnlocked(recipe.id);
            final canUnlock = app.canUnlockRecipe(recipe);
            return _UnlockableCard(
              icon: recipe.icon,
              color: recipe.color,
              title: recipe.title,
              description: recipe.description,
              isUnlocked: isUnlocked,
              unlockCost: recipe.unlockCost,
              canUnlock: canUnlock,
              onUnlock: () => app.unlockRecipe(recipe.id),
              theme: theme,
            );
          }),

          const SizedBox(height: 24),
          const Divider(height: 1),
          const SizedBox(height: 16),

          // --- Sección: Poesías ---
          _SectionHeader(
            title: 'Poesías',
            subtitle: 'Textos literarios para mejorar la comprensión',
          ),
          const SizedBox(height: 8),
          ...app.unlockablePoems.map((poem) {
            final isUnlocked = app.isPoemUnlocked(poem.id);
            final canUnlock = app.canUnlockPoem(poem);
            return _UnlockableCard(
              icon: poem.icon,
              color: poem.color,
              title: poem.title,
              description: poem.description,
              isUnlocked: isUnlocked,
              unlockCost: poem.unlockCost,
              canUnlock: canUnlock,
              onUnlock: () => app.unlockPoem(poem.id),
              theme: theme,
            );
          }),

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
                    label: 'Videos desbloqueados',
                    value: '${app.unlockableVideos.where((v) => app.isVideoUnlocked(v.id)).length}/${app.unlockableVideos.length}',
                    icon: Icons.videocam,
                  ),
                  const Divider(height: 1),
                  _ProgressRow(
                    label: 'Recetas desbloqueadas',
                    value: '${app.unlockableRecipes.where((r) => app.isRecipeUnlocked(r.id)).length}/${app.unlockableRecipes.length}',
                    icon: Icons.restaurant,
                  ),
                  const Divider(height: 1),
                  _ProgressRow(
                    label: 'Poesías desbloqueadas',
                    value: '${app.unlockablePoems.where((p) => app.isPoemUnlocked(p.id)).length}/${app.unlockablePoems.length}',
                    icon: Icons.format_quote,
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

class _AchievementCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool unlocked;
  final ThemeData theme;

  const _AchievementCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.unlocked,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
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

class _UnlockableCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final bool isUnlocked;
  final int unlockCost;
  final bool canUnlock;
  final VoidCallback onUnlock;
  final ThemeData theme;

  const _UnlockableCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.isUnlocked,
    required this.unlockCost,
    required this.canUnlock,
    required this.onUnlock,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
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
                color: isUnlocked ? color.withValues(alpha: 0.2) : theme.colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 28,
                color: isUnlocked ? color : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: isUnlocked ? null : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isUnlocked ? null : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (!isUnlocked)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '🔒 $unlockCost ejercicios para desbloquear',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: canUnlock ? Colors.green : theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (isUnlocked)
              const Icon(Icons.check_circle, color: Colors.green)
            else if (canUnlock)
              FilledButton.tonal(
                onPressed: onUnlock,
                child: const Text('Desbloquear'),
              ),
          ],
        ),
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
