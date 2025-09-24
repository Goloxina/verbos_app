import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/verb.dart';
import '../../core/state/app_state.dart';
import '../../core/services/cards_service.dart';
import '../../core/constants/durations.dart';
import '../../core/constants/paddings.dart';
import '../../core/models/direction.dart';

enum OptionState { neutral, correct, wrong }

class LearnCardsTestScreen extends StatefulWidget {
  final int groupIndex;
  final bool irregularOnly;
  final Direction direction;

  const LearnCardsTestScreen({
    super.key,
    this.groupIndex = 0,
    this.irregularOnly = false,
    this.direction = Direction.esToEn,
  });

  @override
  State<LearnCardsTestScreen> createState() => _LearnCardsTestScreenState();
}

class _LearnCardsTestScreenState extends State<LearnCardsTestScreen> {
  final CardsService service = const CardsService();
  late List<Verb> _packItems;   // verbos del bloque
  late List<int> _order;        // orden aleatorio de índices
  int _i = 0;                   // índice actual dentro del orden
  final Set<int> _wrong = {};   // índices fallados (sobre _order)

  bool _answered = false;
  int? _selected;
  int _correctIdx = 0;

  List<String> _options = const [];

  @override
  void initState() {
    super.initState();
    final app = context.read<AppState>();

    var pool = app
        .filteredVerbs()
        .where((v) => !widget.irregularOnly || v.irregular)
        .toList();

    final pack = service.buildPack(pool: pool, groupIndex: widget.groupIndex, size: 15);
    _packItems = pack.items;

    _order = List.generate(_packItems.length, (k) => k)..shuffle();
    _prepareQuestion();
  }

  void _prepareQuestion() {
    _answered = false;
    _selected = null;

    final verb = _packItems[_order[_i]];
    final res = service.buildOptions(
      verb: verb,
      direction: widget.direction,
      optionCount: 6,
    );
    _options = res.options;
    _correctIdx = res.correctIndex;
    setState(() {});
  }

  String _prompt(Verb v) => switch (widget.direction) {
    Direction.esToEn => v.infinitive,
    Direction.enToEs => v.translation ?? v.infinitive,
  };


  void _choose(int idx) {
    if (_answered) return;
    setState(() {
      _answered = true;
      _selected = idx;
      if (idx != _correctIdx) _wrong.add(_order[_i]);
    });

    Future.delayed(kAnimMed, () {
      if (!mounted) return;
      if (_i < _order.length - 1) {
        setState(() {
          _i++;
          _prepareQuestion();
        });
      } else {
        _endDialog();
      }
    });
  }

  Future<void> _endDialog() async {
    final choice = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Tanda terminada'),
        content: Text(
          _wrong.isEmpty
              ? '¡Perfecto! ¿Qué quieres hacer ahora?'
              : 'Has fallado ${_wrong.length}. ¿Qué quieres hacer ahora?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, 'exit'), child: const Text('Salir')),
          if (_wrong.isNotEmpty)
            TextButton(onPressed: () => Navigator.pop(c, 'wrong'), child: const Text('Sólo fallados')),
          TextButton(onPressed: () => Navigator.pop(c, 'repeat'), child: const Text('Repetir')),
        ],
      ),
    );

    if (!mounted || choice == null || choice == 'exit') {
      Navigator.pop(context);
      return;
    }

    setState(() {
      if (choice == 'wrong') {
        if (_wrong.isEmpty) {
          Navigator.pop(context);
          return;
        }
        final newPack = _wrong.map((idx) => _packItems[idx]).toList();
        _packItems = newPack;
      }
      _wrong.clear();
      _order = List.generate(_packItems.length, (k) => k)..shuffle();
      _i = 0;
      _prepareQuestion();
    });
  }

  @override
  Widget build(BuildContext context) {
    final v = _packItems[_order[_i]];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aprender (tarjetas)'),
        actions: [
          PopupMenuButton<Direction>(
            icon: const Icon(Icons.language),
            initialValue: widget.direction,
            onSelected: (d) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => LearnCardsTestScreen(
                    groupIndex: widget.groupIndex,
                    irregularOnly: widget.irregularOnly,
                    direction: d,
                  ),
                ),
              );
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: Direction.esToEn, child: Text('Español → Inglés')),
              PopupMenuItem(value: Direction.enToEs, child: Text('Inglés → Español')),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: kPadScreen,
        child: Column(
          children: [
            Text('Verbo ${_i + 1}/${_order.length}:  ${_prompt(v)}',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                itemCount: _options.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.4,
                ),
                itemBuilder: (context, idx) => _OptionCard(
                  text: _options[idx],
                  state: _answered
                      ? (idx == _correctIdx
                      ? OptionState.correct
                      : (_selected == idx ? OptionState.wrong : OptionState.neutral))
                      : OptionState.neutral,
                  onTap: () => _choose(idx),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  final String text;
  final OptionState state;
  final VoidCallback onTap;
  const _OptionCard({required this.text, required this.state, required this.onTap});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Widget? overlay;
    switch (state) {
      case OptionState.correct:
        bg = Colors.green.withValues(alpha: 0.25);
        overlay = const Icon(Icons.check_circle, size: 36, color: Colors.green);
        break;
      case OptionState.wrong:
        bg = Colors.red.withValues(alpha: 0.25);
        overlay = const Icon(Icons.close, size: 36, color: Colors.red);
        break;
      case OptionState.neutral:
        bg = Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withValues(alpha: 0.25);
        overlay = null;
    }
    return AnimatedContainer(
      duration: kAnimFast,
      curve: kAnimCurve,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(kRadiusL),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(kRadiusL),
        onTap: onTap,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: kPadCell,
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (overlay != null)
              AnimatedOpacity(
                duration: kAnimFast,
                opacity: 1,
                child: overlay,
              ),
          ],
        ),
      ),
    );
  }
}
