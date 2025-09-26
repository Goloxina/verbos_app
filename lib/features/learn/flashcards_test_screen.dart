import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/verb.dart';
import '../../core/state/app_state.dart';
import '../../core/models/direction.dart';
import '../../core/constants/durations.dart';
import '../../core/constants/paddings.dart';
import '../../core/constants/multi_answers.dart';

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
  final rnd = Random();

  late List<Verb> _packItems;           // verbos del bloque (15)
  late List<int> _order;                // orden aleatorio
  int _i = 0;                           // índice dentro del orden
  final Set<int> _wrong = {};           // índices fallados (sobre _order)

  bool _answered = false;
  int? _selected;
  static const int _optionCount = 6;

  // Para corrección multi-respuesta
  List<String> _options = const [];
  Set<String> _validAnswers = const {};

  @override
  void initState() {
    super.initState();
    final app = context.read<AppState>();

    var pool = app
        .filteredVerbs()
        .where((v) => !widget.irregularOnly || v.irregular)
        .toList();

    // fallback por si la lista es muy corta
    if (pool.isEmpty) pool = app.filteredVerbs();

    // agrupamos en tandas de 15 por índice
    pool.sort((a, b) => a.infinitive.compareTo(b.infinitive));
    final start = (widget.groupIndex * 15).clamp(0, pool.length);
    final end = (start + 15).clamp(0, pool.length);
    _packItems = pool.sublist(start, end == start ? pool.length : end);
    if (_packItems.length > 15) {
      _packItems = _packItems.take(15).toList();
    }

    _order = List.generate(_packItems.length, (k) => k)..shuffle(rnd);
    _prepareQuestion();
  }

  /// Conjunto de respuestas válidas según la dirección y el verbo actual.
  /// - esToEn: prompt español → opciones inglesas (translation + equivalencias)
  /// - enToEs: prompt inglés → opciones españolas (infinitive + equivalencias)
  Set<String> _validFor(Verb v) {
    if (widget.direction.isEnToEs) {
      // Prompt EN → opciones ES
      final base = <String>{v.infinitive};
      // Multi-respuestas mapeadas por clave inglesa:
      final key = (v.translation ?? '').trim().toLowerCase();
      final extra = key.isEmpty ? const <String>[] : (kMultiEnToEs[key] ?? const <String>[]);
      return {
        ...base.map((e) => e.trim()),
        ...extra.map((e) => e.trim()),
      }..removeWhere((e) => e.isEmpty);
    } else {
      // Prompt ES → opciones EN
      final principal = (v.translation ?? '').trim();
      final base = <String>{ if (principal.isNotEmpty) principal };
      final key = v.infinitive.trim().toLowerCase();
      final extra = kMultiEsToEn[key] ?? const <String>[];
      return {
        ...base.map((e) => e.trim()),
        ...extra.map((e) => e.trim()),
      }..removeWhere((e) => e.isEmpty);
    }
  }

  /// Banco de respuestas para distractores acorde a la dirección
  List<String> _answersPool(List<Verb> all) {
    if (widget.direction.isEnToEs) {
      // opciones españolas
      return all.map((v) => v.infinitive).toSet().toList();
    } else {
      // opciones inglesas
      final base = <String>{
        ...all.map((v) => (v.translation ?? '').trim()).where((e) => e.isNotEmpty),
      };
      // también añade las equivalencias multi para enriquecer el pool
      for (final vals in kMultiEsToEn.values) {
        base.addAll(vals.map((e) => e.trim()));
      }
      return base.toList();
    }
  }

  void _prepareQuestion() {
    _answered = false;
    _selected = null;

    final verb = _packItems[_order[_i]];
    _validAnswers = _validFor(verb);

    // Construir opciones: incluye TODAS las válidas, y rellena con distractores
    final opts = <String>{..._validAnswers};
    final pool = _answersPool(_packItems);

    int guard = 0;
    while (opts.length < _optionCount && pool.isNotEmpty && guard++ < 800) {
      final any = pool[rnd.nextInt(pool.length)];
      if (!_validAnswers.contains(any)) opts.add(any);
    }

    // Si aún falta (dataset demo muy pequeño), rellena con lo que haya
    while (opts.length < _optionCount) {
      opts.add('—');
    }

    _options = opts.toList()..shuffle(rnd);
    setState(() {});
  }

  String _prompt(Verb v) {
    switch (widget.direction) {
      case Direction.esToEn:
        return v.infinitive;
      case Direction.enToEs:
        return (v.translation ?? v.infinitive);
      default:
      // si más adelante añadimos esToDef / defToEs
        return v.infinitive;
    }
  }

  void _choose(int idx) {
    if (_answered) return;
    final choice = _options[idx];
    final isCorrect = _validAnswers.contains(choice);

    setState(() {
      _answered = true;
      _selected = idx;
      if (!isCorrect) _wrong.add(_order[_i]);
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
          TextButton(onPressed: () => Navigator.pop(c, 'exit'),   child: const Text('Salir')),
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
      _order = List.generate(_packItems.length, (k) => k)..shuffle(rnd);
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
                itemBuilder: (context, idx) {
                  final txt = _options[idx];
                  final state = !_answered
                      ? OptionState.neutral
                      : (_validAnswers.contains(txt)
                      ? OptionState.correct
                      : (_selected == idx ? OptionState.wrong : OptionState.neutral));
                  return _OptionCard(
                    text: txt,
                    state: state,
                    onTap: () => _choose(idx),
                  );
                },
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
        bg = Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.25);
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
