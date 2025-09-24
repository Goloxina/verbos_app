import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';
import '../../core/models/direction.dart';
import '../../core/models/verb.dart';
import '../../core/utils/chunks.dart';
import '../../core/data/demo_verbs.dart';
import '../../core/widgets/option_card.dart';

class FlashcardsTestScreen extends StatefulWidget {
  final int groupIndex; // 0,1,2…
  const FlashcardsTestScreen({super.key, this.groupIndex = 0});

  @override
  State<FlashcardsTestScreen> createState() => _FlashcardsTestScreenState();
}

class _FlashcardsTestScreenState extends State<FlashcardsTestScreen> {
  final rnd = Random();
  late List<Verb> pack;     // 15 del grupo
  late List<int> order;     // orden aleatorio
  int i = 0;                // índice dentro del pack
  final Set<int> wrong = {}; // índices fallados (sobre order)
  bool answered = false;
  int? selected;            // opción elegida 0..5
  int correctIdx = 0;       // posición correcta 0..5
  static const optionCount = 6;
  late List<String> _currentOptions;

  @override
  void initState() {
    super.initState();
    final app = context.read<AppState>();
    final pool = app.filteredVerbs();
    final groups = chunkVerbs(pool, size: 15);
    final gi = widget.groupIndex.clamp(0, (groups.isEmpty ? 1 : groups.length) - 1);
    pack = groups.isEmpty ? pool.take(15).toList() : groups[gi];
    order = List.generate(pack.length, (k) => k)..shuffle(rnd);
    _prepareQuestion();
  }

  void _prepareQuestion() {
    answered = false;
    selected = null;

    final app = context.read<AppState>();
    final v = pack[order[i]];
    // Dirección afecta cuál es "la respuesta"
    final correct = app.studyDirection == Direction.esToEn
        ? (enTranslations[v.infinitive] ?? v.infinitive)
        : v.infinitive;

    final universe = app.studyDirection == Direction.esToEn
        ? enTranslations.values.toList()
        : pack.map((e) => e.infinitive).toList();

    final opts = <String>{correct};
    int guard = 0;
    while (opts.length < optionCount && guard++ < 500) {
      final any = universe[rnd.nextInt(universe.length)];
      opts.add(any);
    }

    final list = opts.toList()..shuffle(rnd);
    correctIdx = list.indexOf(correct);
    _currentOptions = list;
    setState(() {});
  }

  void _choose(int idx) {
    if (answered) return;
    setState(() {
      answered = true;
      selected = idx;
      if (idx != correctIdx) wrong.add(order[i]);
    });
  }

  void _endDialog() async {
    final choice = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Tanda terminada'),
        content: Text(
          wrong.isEmpty
              ? '¡Perfecto! ¿Qué quieres hacer?'
              : 'Tienes ${wrong.length} fallos.\n¿Repetir sólo fallados, todo el bloque o salir?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, 'exit'), child: const Text('Salir')),
          if (wrong.isNotEmpty)
            TextButton(onPressed: () => Navigator.pop(c, 'wrong'), child: const Text('Sólo fallados')),
          TextButton(onPressed: () => Navigator.pop(c, 'all'), child: const Text('Todo')),
        ],
      ),
    );

    if (!mounted) return;
    if (choice == 'exit' || choice == null) {
      Navigator.pop(context);
      return;
    }

    setState(() {
      if (choice == 'wrong' && wrong.isNotEmpty) {
        final newPack = wrong.map((idx) => pack[idx]).toList();
        pack = newPack;
      }
      wrong.clear();
      order = List.generate(pack.length, (k) => k)..shuffle(rnd);
      i = 0;
      _prepareQuestion();
    });
  }

  void _next() {
    if (i < order.length - 1) {
      setState(() {
        i++;
        _prepareQuestion();
      });
      return;
    }
    _endDialog();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final v = pack[order[i]];
    final head = app.studyDirection == Direction.esToEn
        ? 'Verbo ${i + 1}/${order.length}:  ${v.infinitive}'
        : 'Traducción ${i + 1}/${order.length}:  ${(enTranslations[v.infinitive] ?? v.infinitive)}';

    return Scaffold(
      appBar: AppBar(title: const Text('Aprender (tarjetas)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(head, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                itemCount: _currentOptions.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.4,
                ),
                itemBuilder: (context, idx) => OptionCard(
                  text: _currentOptions[idx],
                  state: answered
                      ? (idx == correctIdx
                          ? OptionState.correct
                          : (selected == idx ? OptionState.wrong : OptionState.neutral))
                      : OptionState.neutral,
                  onTap: () => _choose(idx),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: answered ? _next : null,
                    child: Text(i < order.length - 1 ? 'Siguiente' : 'Terminar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
