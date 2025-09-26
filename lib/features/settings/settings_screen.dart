import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        children: [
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
          const Divider(height: 1),

          ListTile(
            title: const Text('Paleta de color'),
            subtitle: const Text('Neutro, azul, verde, rojo'),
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
          const SizedBox(height: 16),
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
