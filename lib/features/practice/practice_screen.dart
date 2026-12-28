import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/tense.dart';
import '../../core/models/verb.dart';
import '../../core/models/question.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/tense_chips.dart';
import '../../core/widgets/score_bar.dart';
import '../../core/data/demo_conjugations.dart'; // getConj()

/// Hash rápido del conjunto de tiempos para detectar cambios
int _tensesHash(Set<Tense> s) => s.fold<int>(0, (acc, t) => acc ^ (1 << t.index));

class PracticeScreen extends StatefulWidget {
  final bool onlyKnown;
  const PracticeScreen({super.key, this.onlyKnown = false});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final rnd = Random();

  Question? currentQ;
  int score = 0;
  int total = 0;

  // feedback visual
  bool justAnswered = false;
  bool lastWasCorrect = false;
  String? lastSelected;

  @override
  void initState() {
    super.initState();
    // 2C: Asegura mínimo 1 tiempo activo al entrar
    context.read<AppState>().ensureSomeTense();
    currentQ = _nextQ();
  }

  /// Construye combinaciones válidas (verbo, tiempo, persona) sólo
  /// con tiempos activos y formas que existan en el dataset.
  List<_Candidate> _buildCandidates(AppState app) {
    final verbsPool = app.filteredVerbs(onlyKnown: widget.onlyKnown);
    // Ya garantizamos que siempre hay al menos 1 tiempo con ensureSomeTense()
    if (verbsPool.isEmpty) return const [];

    final out = <_Candidate>[];
    for (final v in verbsPool) {
      for (final t in app.selectedTenses) {
        for (int p = 1; p <= 6; p++) {
          final f = getConj(v.infinitive, t, p);
          if (f != null) {
            out.add(_Candidate(v, t, p, f));
          }
        }
      }
    }
    return out;
  }

  /// Elige una pregunta nueva equilibrando por TIEMPOS:
  /// 1) Agrupa candidatos por tiempo
  /// 2) Elige primero un tiempo al azar entre los que tienen al menos 1 forma
  /// 3) Luego un candidato de ese tiempo
  Question? _nextQ() {
    final app = context.read<AppState>();
    final candidates = _buildCandidates(app);

    if (candidates.isEmpty) {
      // No hay formas para los tiempos activos → avisa y no cambies la pregunta
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final messenger = ScaffoldMessenger.maybeOf(context);
        if (messenger == null) return;
        messenger.clearSnackBars();
        messenger.showSnackBar(
          const SnackBar(
            content: Text('No hay formas disponibles para los tiempos activos. Activa algún tiempo con datos.'),
            duration: Duration(seconds: 2),
          ),
        );
      });
      return currentQ;
    }

    // Agrupar por tiempo para equilibrar
    final byTense = <Tense, List<_Candidate>>{};
    for (final c in candidates) {
      byTense.putIfAbsent(c.tense, () => []).add(c);
    }

    final availableTenses = byTense.keys.toList();
    final chosenTense = availableTenses[rnd.nextInt(availableTenses.length)];
    final list = byTense[chosenTense]!;
    final pick = list[rnd.nextInt(list.length)];

    // Opciones: 1 correcta + distractores del mismo verbo (misma u otras personas/tiempos)
    final sameVerb = candidates.where((c) => c.verb.infinitive == pick.verb.infinitive).toList()
      ..shuffle(rnd);

    final opts = <String>{pick.form};
    for (final c in sameVerb) {
      if (opts.length >= 4) break;
      opts.add(c.form);
    }
    // Rellena si el dataset demo es pequeño
    if (opts.length < 4) {
      for (final c in candidates) {
        if (opts.length >= 4) break;
        opts.add(c.form);
      }
    }

    final options = opts.toList()..shuffle(rnd);
    final snap = _tensesHash(app.selectedTenses);

    return Question(
      verb: pick.verb,
      tense: pick.tense,
      person: pick.person,
      correct: pick.form,
      options: options,
      tensesSnapshot: snap,
    );
  }

  void answer(String choice) {
    if (currentQ == null || justAnswered) return;

    final ok = (choice == currentQ!.correct);

    setState(() {
      total++;
      if (ok) score++;
      // feedback
      justAnswered = true;
      lastWasCorrect = ok;
      lastSelected = choice;
    });

    // flash verde/rojo y pasar a la siguiente
    Future.delayed(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      setState(() {
        justAnswered = false;
        lastSelected = null;
        currentQ = _nextQ();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final q = currentQ;
    final changed = q != null && q.tensesSnapshot != _tensesHash(app.selectedTenses);

    return Scaffold(
      appBar: AppBar(title: Text(widget.onlyKnown ? 'Practicar (conocidos)' : 'Practicar')),
      body: q == null
      // 2A: Mensaje con acción para salir del bloqueo sin reiniciar
          ? Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const TenseChips(),
            const SizedBox(height: 24),
            const Text(
              'No hay suficientes datos para practicar.\n'
                  'Marca verbos como conocidos o activa tiempos con formas.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                // 2B: Restablecer tiempos a un estado seguro (Presente)
                context.read<AppState>().resetTensesToDefault();
                setState(() {
                  currentQ = _nextQ();
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Restablecer tiempos'),
            ),
          ],
        ),
      )
          : AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        color: justAnswered
            ? (lastWasCorrect
            ? Colors.green.withValues(alpha: 0.10)
            : Colors.red.withValues(alpha: 0.10))
            : Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const TenseChips(),
              const SizedBox(height: 12),
              ScoreBar(score: score, total: total),
              const SizedBox(height: 8),
              if (changed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Has cambiado los tiempos. Se aplicarán tras esta pregunta.',
                    style: TextStyle(color: Theme.of(context).colorScheme.primary),
                  ),
                ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _QuestionView(
                    q: q,
                    onChoose: answer,
                    showCorrection: justAnswered,
                    selected: lastSelected,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ======= VISTA DE PREGUNTA Y OPCIONES =======

class _QuestionView extends StatelessWidget {
  final Question q;
  final void Function(String) onChoose;
  final bool showCorrection;
  final String? selected;

  const _QuestionView({
    required this.q,
    required this.onChoose,
    required this.showCorrection,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    const persons = ['yo', 'tú', 'él/ella', 'nosotros', 'vosotros', 'ellos'];
    final personLabel = persons[q.person - 1];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Conjuga “${q.verb.infinitive}” → $personLabel — ${tenseLabel(q.tense)}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        ...q.options.map((opt) {
          // Colores de corrección tras responder
          Color? bg;
          Widget? overlay;

          if (showCorrection) {
            if (opt == q.correct) {
              bg = Colors.green.withValues(alpha: 0.25);
              overlay = const Icon(Icons.check_circle, size: 28, color: Colors.green);
            } else if (selected == opt && opt != q.correct) {
              bg = Colors.red.withValues(alpha: 0.25);
              overlay = const Icon(Icons.close, size: 28, color: Colors.red);
            }
          }

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: InkWell(
              onTap: () => onChoose(opt),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                curve: Curves.easeOut,
                decoration: BoxDecoration(
                  color: bg ?? Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                child: Stack(
                  alignment: Alignment.centerRight,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(opt, style: Theme.of(context).textTheme.titleMedium),
                    ),
                    if (overlay != null) overlay,
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

/// ======= MODELO INTERNO PARA ELECCIÓN =======
class _Candidate {
  final Verb verb;
  final Tense tense;
  final int person;
  final String form;
  _Candidate(this.verb, this.tense, this.person, this.form);
}
