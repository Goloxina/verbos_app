import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        children: [
          // ===== APARIENCIA =====
          const _SectionTitle('Apariencia'),
          ListTile(
            title: const Text('Modo'),
            subtitle: const Text('Automático del sistema, claro u oscuro'),
            trailing: DropdownButton<ThemeMode>(
              value: app.themeMode,
              onChanged: (m) => context.read<AppState>().setThemeMode(m!),
              items: const [
                DropdownMenuItem(value: ThemeMode.system, child: Text('Automático')),
                DropdownMenuItem(value: ThemeMode.light,  child: Text('Claro')),
                DropdownMenuItem(value: ThemeMode.dark,   child: Text('Oscuro')),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _ThemeChip(label: 'Neutro', color: const Color(0xFF8E8E8E),
                  selected: app.appTheme == AppTheme.neutral,
                  onTap: () => context.read<AppState>().setAppTheme(AppTheme.neutral),
                ),
                _ThemeChip(label: 'Azul', color: const Color(0xFF4E7AFF),
                  selected: app.appTheme == AppTheme.ocean,
                  onTap: () => context.read<AppState>().setAppTheme(AppTheme.ocean),
                ),
                _ThemeChip(label: 'Verde', color: const Color(0xFF33A86A),
                  selected: app.appTheme == AppTheme.mint,
                  onTap: () => context.read<AppState>().setAppTheme(AppTheme.mint),
                ),
                _ThemeChip(label: 'Rojo', color: const Color(0xFFE14B4B),
                  selected: app.appTheme == AppTheme.berry,
                  onTap: () => context.read<AppState>().setAppTheme(AppTheme.berry),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // ===== MODO DE APRENDIZAJE =====
          const _SectionTitle('Modo de aprendizaje'),
          ListTile(
            leading: const Icon(Icons.menu_book),
            title: const Text('Modo de estudio'),
            subtitle: Text(
              app.learningMode == LearningMode.guided
                  ? 'Ruta guiada con progresión gramatical'
                  : 'Aprende a tu ritmo, sin restricciones',
            ),
            trailing: Container(
              decoration: BoxDecoration(
                color: app.learningMode == LearningMode.guided
                    ? theme.colorScheme.primaryContainer
                    : theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Text(
                app.learningMode == LearningMode.guided ? 'Guiado' : 'Libre',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: app.learningMode == LearningMode.guided
                      ? theme.colorScheme.onPrimaryContainer
                      : theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            onTap: () {
              final newMode = app.learningMode == LearningMode.guided
                  ? LearningMode.free
                  : LearningMode.guided;
              app.setLearningMode(newMode);
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (app.learningMode == LearningMode.guided)
                  Text(
                    'El modo guiado te indica qué temas gramaticales y vocabulario aprender en orden progresivo (A1 → C2).',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                else
                  Text(
                    'El modo libre te permite aprender cualquier tema sin un orden predefinido.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),

          const Divider(height: 1),

          // ===== NOMENCLATURA GRAMATICAL =====
          const _SectionTitle('Nomenclatura gramatical'),
          ListTile(
            leading: const Icon(Icons.label_outline),
            title: const Text('Nombre del tiempo pasado'),
            subtitle: Text(app.pretName),
            trailing: Icon(
              app.pretNaming == PretNaming.perfectoSimple
                  ? Icons.check_circle
                  : Icons.circle_outlined,
              color: app.pretNaming == PretNaming.perfectoSimple
                  ? theme.colorScheme.primary
                  : null,
            ),
            onTap: () {
              final newName = app.pretNaming == PretNaming.perfectoSimple
                  ? PretNaming.indefinido
                  : PretNaming.perfectoSimple;
              app.setPretNaming(newName);
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              'RAE recomienda "pretérito perfecto simple". Muchos libros de texto usan "pretérito indefinido". Esta opción adapta toda la app al nombre que prefieras.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _ThemeChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final selColor = Theme.of(context).colorScheme.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? selColor : Colors.black12,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 14, height: 14, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Text(label),
            if (selected) ...[
              const SizedBox(width: 6),
              Icon(Icons.check, size: 16, color: selColor),
            ],
          ],
        ),
      ),
    );
  }
}
