import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';
import '../../core/models/direction.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Solo irregulares'),
            value: app.irregularOnly,
            onChanged: (v) => context.read<AppState>().setIrregularOnly(v),
          ),
          ListTile(
            title: const Text('Dirección de estudio'),
            subtitle: Text(app.studyDirection == Direction.esToEn ? 'Español → Inglés' : 'Inglés → Español'),
            trailing: const Icon(Icons.sync_alt),
            onTap: () => context.read<AppState>().setDirection(
              app.studyDirection == Direction.esToEn ? Direction.enToEs : Direction.esToEn,
            ),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Permitir 16+'),
            value: app.allow16,
            onChanged: (v) {
              // TODO: validar por progreso o PIN
              context.read<AppState>().allow16 = v;
              context.read<AppState>().notifyListeners();
            },
          ),
          SwitchListTile(
            title: const Text('Permitir 18+'),
            value: app.allow18,
            onChanged: (v) {
              // TODO: validar por progreso o PIN
              context.read<AppState>().allow18 = v;
              context.read<AppState>().notifyListeners();
            },
          ),
        ],
      ),
    );
  }
}
