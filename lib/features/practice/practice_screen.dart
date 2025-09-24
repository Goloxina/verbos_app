import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/models/question.dart';
import '../../core/models/tense.dart';
import '../../core/state/app_state.dart';
import '../../core/utils/chunks.dart';
import '../../core/widgets/tense_chips.dart';
import '../../core/widgets/score_bar.dart';
import '../../core/services/conjugation_service.dart';

class PracticeScreen extends StatefulWidget {
  final bool onlyKnown;
  const PracticeScreen({super.key, this.onlyKnown = false});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final rnd = Random();
  late final ConjugationService service = ConjugationService(rnd);

  Question? currentQ;
  int score = 0;
  int total = 0;

  @override
  void initState() {
    super.initState();
    _regen();
  }

  void _regen() {
    final app = context.read<AppState>();
    currentQ = service.nextQuestion(app, onlyKnown: widget.onlyKnown);
    setState(() {});
  }

  void answer(String choice) {
    if (currentQ == null) return;
    setState(() {
      total++;
      // Si hay colisión de forma idéntica entre tiempos distintos,
      // aquí comparamos la cadena exacta: si coincide, es correcto.
      if (choice == currentQ!.correct) score++;
      // Aplicamos cambios de tiempos al pasar a la siguiente
      _regen();
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = currentQ;
    final app = context.watch<AppState>();
    final changed = q != null && q.tensesSnapshot != tensesHash(app.selectedTenses);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.onlyKnown ? 'Practicar (conocidos)' : 'Practicar'),
      ),
      body: q == null
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('No hay suficientes datos para practicar.\nMarca verbos como conocidos o cambia filtros.'),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const TenseChips(),
                  const SizedBox(height: 12),
                  ScoreBar(score: score, total: total),
                  const SizedBox(height: 12),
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
                      child: _QuestionView(q: q, onChoose: answer),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  final Question q;
  final void Function(String) onChoose;
  const _QuestionView({required this.q, required this.onChoose});

  @override
  Widget build(BuildContext context) {
    const persons = ['yo', 'tú', 'él/ella', 'nosotros', 'vosotros', 'ellos'];
    final personLabel = persons[q.person - 1];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Conjuga “${q.verb.infinitive}” → $personLabel — ${tenseLabel(q.tense)}',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        ...q.options.map((opt) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: FilledButton.tonal(
                onPressed: () => onChoose(opt),
                child: Text(opt),
              ),
            )),
      ],
    );
  }
}
