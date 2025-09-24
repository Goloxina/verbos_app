import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';
import '../../core/models/verb.dart';
import 'flashcards_test_screen.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final List<Verb> list = app.filteredVerbs();
    return Scaffold(
      appBar: AppBar(title: const Text('Aprender nuevos verbos')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: FilledButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: const Text('Tarjetas (15 verbos)'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FlashcardsTestScreen(groupIndex: 0),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              itemCount: list.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final v = list[i];
                final known = app.knownVerbs.contains(v.infinitive);
                return ListTile(
                  title: Text(v.infinitive),
                  subtitle: Text(v.irregular ? 'Irregular' : 'Regular'),
                  trailing: IconButton(
                    tooltip: known ? 'Quitar de conocidos' : 'Marcar como conocido',
                    onPressed: () => app.toggleKnown(v.infinitive),
                    icon: Icon(known ? Icons.check_circle : Icons.add_circle_outline),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
