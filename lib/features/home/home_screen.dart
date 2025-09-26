import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';
import '../../core/models/direction.dart';
import '../learn/learn_screen.dart';
import '../practice/practice_screen.dart';
import '../settings/settings_screen.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verbos ES'),
        actions: [
          IconButton(
            tooltip: app.irregularOnly ? 'Irregulares: ON' : 'Irregulares: OFF',
            onPressed: () => app.setIrregularOnly(!app.irregularOnly),
            icon: Icon(app.irregularOnly ? Icons.auto_fix_high : Icons.auto_fix_normal),
          ),
          IconButton(
            tooltip: app.studyDirection == Direction.esToEn ? 'ES→EN' : 'EN→ES',
            onPressed: () => app.setDirection(
              app.studyDirection == Direction.esToEn ? Direction.enToEs : Direction.esToEn,
            ),
            icon: const Icon(Icons.sync_alt),
          ),
          IconButton(
            tooltip: 'Configuración',
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: GridView.count(
        crossAxisCount: MediaQuery.of(context).size.width > 700 ? 3 : 1,
        padding: const EdgeInsets.all(16),
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        children: [
          _HomeCard(
            title: 'Aprender nuevos verbos',
            subtitle: 'Añade a tu lista y estudia',
            icon: Icons.menu_book,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LearnScreen())),
          ),
          _HomeCard(
            title: 'Practicar conocidos',
            subtitle: 'Sólo tus verbos marcados',
            icon: Icons.fitness_center,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PracticeScreen(onlyKnown: true))),
          ),
          _HomeCard(
            title: 'Sólo irregulares',
            subtitle: 'Actívalo con la varita de arriba',
            icon: Icons.auto_fix_high,
            onTap: () {
              context.read<AppState>().setIrregularOnly(true);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const PracticeScreen(onlyKnown: false)));
            },
          ),
        ],
      ),
    );
  }
}

class _HomeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  const _HomeCard({required this.title, required this.subtitle, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(icon, size: 42),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 6),
                    Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
