import 'dart:math';
import '../models/verb.dart';
import '../models/tense.dart';
import '../models/question.dart';
import '../state/app_state.dart';
import '../data/demo_conjugations.dart';
import '../utils/chunks.dart';

class ConjugationService {
  final Random rnd;
  ConjugationService(this.rnd);

  Question? nextQuestion(AppState app, {required bool onlyKnown}) {
    final pool = app.filteredVerbs(onlyKnown: onlyKnown);
    if (pool.isEmpty) return null;
    if (app.selectedTenses.isEmpty) return null;

    final snap = tensesHash(app.selectedTenses);
    final tenses = app.selectedTenses.toList();
    final verb = pool[rnd.nextInt(pool.length)];
    final tense = tenses[rnd.nextInt(tenses.length)];
    final person = rnd.nextInt(6) + 1;

    final correct = getConj(verb.infinitive, tense, person);
    if (correct == null) return nextQuestion(app, onlyKnown: onlyKnown);

    // Distractores del MISMO verbo (otras personas/tiempos).
    final sameVerbForms = <String>{};
    for (final tt in tenses) {
      for (var p = 1; p <= 6; p++) {
        final f = getConj(verb.infinitive, tt, p);
        if (f != null && f != correct) sameVerbForms.add(f);
      }
    }

    // Si hay colisiones (misma forma en tiempos distintos), no penalizamos:
    // aceptaremos equivalencias en la verificación (lo maneja la UI con comparación directa).
    final options = <String>{correct};
    final list = sameVerbForms.toList()..shuffle(rnd);
    for (final f in list) {
      if (options.length == 4) break;
      options.add(f);
    }
    // Respaldo si faltan (demo)
    int guard = 0;
    while (options.length < 4 && guard++ < 100) {
      final p2 = rnd.nextInt(6) + 1;
      final f = getConj(verb.infinitive, Tense.presente, p2);
      if (f != null && f != correct) options.add(f);
    }

    final opts = options.toList()..shuffle(rnd);

    return Question(
      verb: verb,
      tense: tense,
      person: person,
      correct: correct,
      options: opts,
      tensesSnapshot: snap,
    );
  }
}
