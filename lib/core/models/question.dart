import 'verb.dart';
import 'tense.dart';

class Question {
  final Verb verb;
  final Tense tense;
  final int person; // 1..6
  final String correct;
  final List<String> options;
  final int tensesSnapshot; // "foto" de los tiempos activos al generar

  const Question({
    required this.verb,
    required this.tense,
    required this.person,
    required this.correct,
    required this.options,
    required this.tensesSnapshot,
  });
}
